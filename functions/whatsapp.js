'use strict';
/**
 * WhatsApp Cloud API webhook → plain records (phase 3, 2026-12-20).
 *
 * Meta posts {object: 'whatsapp_business_account', entry: [{id: WABA id,
 * changes: [{field, value}]}]}. Fields handled:
 *  - messages            incoming messages (value.messages) + delivery / read
 *                        statuses of what we sent (value.statuses)
 *  - smb_message_echoes  what the salesperson sent from the WhatsApp Business
 *                        app on the phone (coexistence numbers)
 *  - history             past chats shared when a coexistence number connects
 * Anything else is kept only as the raw event.
 *
 * A chat = one business number × one customer: key `${phoneNumberId}_${waId}`.
 */
const { createHmac, timingSafeEqual } = require('node:crypto');

/** True when [signature] ("sha256=<hex>") is the HMAC of [rawBody] with [appSecret]. */
function signatureOk(rawBody, signature, appSecret) {
  if (!rawBody || !appSecret || typeof signature !== 'string' || !signature.startsWith('sha256=')) return false;
  const want = Buffer.from(createHmac('sha256', appSecret).update(rawBody).digest('hex'), 'utf8');
  const got = Buffer.from(signature.slice(7), 'utf8');
  return want.length === got.length && timingSafeEqual(want, got);
}

const digits = (s) => String(s ?? '').replace(/\D/g, '');
const chatKey = (phoneNumberId, waId) => `${phoneNumberId}_${digits(waId)}`;
const ms = (ts) => {
  const n = Number(ts);
  return Number.isFinite(n) && n > 0 ? n * 1000 : null;
};

const MEDIA_TYPES = ['image', 'video', 'audio', 'document', 'sticker'];

/** The part of a Meta message object worth keeping, the same for every source. */
function content(m) {
  const type = String(m.type || 'unknown');
  const out = { type, text: '' };
  if (type === 'text') out.text = m.text?.body || '';
  if (MEDIA_TYPES.includes(type) && m[type]) {
    const x = m[type];
    out.media = {
      id: x.id || null, mime: x.mime_type || null, sha256: x.sha256 || null,
      filename: x.filename || null, voice: x.voice === true,
    };
    out.text = x.caption || '';
  }
  if (type === 'location' && m.location) {
    const l = m.location;
    out.location = { lat: l.latitude ?? null, lng: l.longitude ?? null, name: l.name || '', address: l.address || '' };
    out.text = [l.name, l.address].filter(Boolean).join(' · ');
  }
  if (type === 'reaction' && m.reaction) {
    out.reaction = { messageId: m.reaction.message_id || null, emoji: m.reaction.emoji || '' };
    out.text = m.reaction.emoji || '';
  }
  if (type === 'button') {
    out.text = m.button?.text || '';
    if (m.button?.payload) out.buttonPayload = String(m.button.payload);
  }
  if (type === 'interactive') {
    const i = m.interactive || {};
    out.text = i.button_reply?.title || i.list_reply?.title || '';
  }
  if (type === 'contacts' && Array.isArray(m.contacts)) {
    out.contacts = m.contacts.map((c) => ({
      name: c.name?.formatted_name || '',
      phones: (c.phones || []).map((p) => p.wa_id || p.phone).filter(Boolean),
    }));
    out.text = out.contacts.map((c) => c.name).filter(Boolean).join(', ');
  }
  if (type === 'template') out.text = m.template?.name || '';
  if (m.context?.id) out.replyTo = m.context.id;
  return out;
}

/** Short text for chat lists ("📷 Photo" when there's no caption). */
function previewOf(c) {
  if (c.text) return c.text.slice(0, 200);
  return {
    image: '📷 Photo', video: '🎥 Video', audio: '🎤 Voice message', document: '📄 Document',
    sticker: 'Sticker', location: '📍 Location', contacts: '👤 Contact', reaction: 'Reaction',
  }[c.type] || c.type;
}

/**
 * Turns one webhook body into {numbers, messages, statuses, ignored}.
 *  numbers:  [{phoneNumberId, display, wabaId}]
 *  messages: [{key, phoneNumberId, waId, wamid, dir 'in'|'out', via 'live'|'phone'|'history',
 *             at, profileName, ...content}]
 *  statuses: [{key, phoneNumberId, waId, wamid, status, at, errors, billable, category}]
 *  ignored:  field names nothing was read from
 */
function parseWebhook(body) {
  const out = { numbers: [], messages: [], statuses: [], templates: [], ignored: [] };
  if (!body || body.object !== 'whatsapp_business_account' || !Array.isArray(body.entry)) return out;
  const seenNumbers = new Set();
  for (const entry of body.entry) {
    const wabaId = String(entry?.id || '');
    for (const change of entry?.changes || []) {
      const field = change?.field;
      const v = change?.value || {};
      // Meta approved / rejected / paused one of our templates (no number in it).
      if (field === 'message_template_status_update') {
        out.templates.push({
          wabaId, id: String(v.message_template_id ?? ''), name: String(v.message_template_name || ''),
          lang: String(v.message_template_language || ''), status: String(v.event || ''),
          reason: v.reason && v.reason !== 'NONE' ? String(v.reason) : null,
        });
        continue;
      }
      const phoneNumberId = String(v.metadata?.phone_number_id || '');
      const display = digits(v.metadata?.display_phone_number);
      if (!phoneNumberId) { out.ignored.push(field || '?'); continue; }
      if (!seenNumbers.has(phoneNumberId)) {
        seenNumbers.add(phoneNumberId);
        out.numbers.push({ phoneNumberId, display, wabaId });
      }
      const add = (m, dir, via, waId, extra = {}) => {
        if (!m?.id || !waId) return;
        out.messages.push({
          key: chatKey(phoneNumberId, waId), phoneNumberId, waId: digits(waId), wamid: m.id, dir, via,
          at: ms(m.timestamp), ...content(m), ...extra,
        });
      };
      if (field === 'messages') {
        const names = new Map((v.contacts || []).map((c) => [digits(c.wa_id), c.profile?.name || '']));
        for (const m of v.messages || []) add(m, 'in', 'live', m.from, { profileName: names.get(digits(m.from)) || '' });
        for (const s of v.statuses || []) {
          if (!s?.id || !s.recipient_id) continue;
          out.statuses.push({
            key: chatKey(phoneNumberId, s.recipient_id), phoneNumberId, waId: digits(s.recipient_id), wamid: s.id,
            status: String(s.status || ''), at: ms(s.timestamp),
            errors: (s.errors || []).map((e) => ({ code: e.code ?? null, title: e.title || e.message || '' })),
            billable: s.pricing?.billable ?? null, category: s.pricing?.category || s.conversation?.origin?.type || null,
          });
        }
      } else if (field === 'smb_message_echoes') {
        for (const m of v.message_echoes || []) add(m, 'out', 'phone', m.to);
      } else if (field === 'history') {
        for (const h of v.history || []) {
          for (const t of h?.threads || []) {
            const waId = digits(t.id);
            for (const m of t.messages || []) {
              // Sent by the business number = from equals its display number.
              const dir = display && digits(m.from) === display ? 'out' : 'in';
              add(m, dir, 'history', waId, m.history_context?.status ? { historyStatus: m.history_context.status } : {});
            }
          }
        }
      } else {
        out.ignored.push(field || '?');
      }
    }
  }
  return out;
}

/** Status order: a later "delivered" must not undo "read". */
const STATUS_RANK = { sent: 1, delivered: 2, read: 3, failed: 4 };

// ---------------------------------------------------------------------------
// Media + retention (user decisions 2026-12-20): media is downloaded only for
// messages that arrive from now on (live incoming + phone-app echoes; never the
// onboarding history, never a backfill), and nothing is kept longer than 90
// days after the message.

/** Days a message (and its media file) is kept. */
const KEEP_DAYS = 90;
const DAY_MS = 24 * 60 * 60 * 1000;

/** Biggest file downloaded (WhatsApp documents go up to 100 MB). */
const MEDIA_MAX_BYTES = 100 * 1024 * 1024;

/** Messages older than this (ms) are deleted. */
const keepCutoff = (nowMs, days = KEEP_DAYS) => nowMs - days * DAY_MS;

/**
 * True when a message doc write should start a media download: the message
 * has just got its media (new message or a stub filled in), it came live or
 * from the phone app, and nothing was saved or tried yet.
 */
function wantsMedia(before, after) {
  const m = after?.media;
  if (!m?.id || !['live', 'phone'].includes(after.via)) return false;
  if (m.path || m.error) return false;
  return !before?.media?.id;
}

const baseMime = (mime) => String(mime || '').split(';')[0].trim().toLowerCase();

const EXT = {
  'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp', 'image/gif': 'gif',
  'video/mp4': 'mp4', 'video/3gpp': '3gp', 'video/quicktime': 'mov',
  'audio/ogg': 'ogg', 'audio/opus': 'opus', 'audio/mpeg': 'mp3', 'audio/mp4': 'm4a', 'audio/aac': 'aac', 'audio/amr': 'amr',
  'application/pdf': 'pdf', 'text/plain': 'txt',
  'application/msword': 'doc', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document': 'docx',
  'application/vnd.ms-excel': 'xls', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': 'xlsx',
  'application/vnd.ms-powerpoint': 'ppt', 'application/vnd.openxmlformats-officedocument.presentationml.presentation': 'pptx',
};

/** File extension: the document's own name first, else from the type, else 'bin'. */
function mediaExt(mime, filename) {
  const m = /\.([a-z0-9]{1,8})$/i.exec(String(filename || ''));
  if (m) return m[1].toLowerCase();
  return EXT[baseMime(mime)] || 'bin';
}

/** Storage path of a message's file. */
const mediaPath = (chatId, msgId, ext) => `wa_media/${chatId}/${msgId}.${ext}`;

/** Voice notes (OGG / Opus) also get an M4A copy: Safari and iPhones play that. */
const needsM4a = (mime) => ['audio/ogg', 'audio/opus'].includes(baseMime(mime));

/** Seconds from ffmpeg's "Duration: 00:01:05.32" line; null when it has none. */
function parseDuration(ffmpegOutput) {
  const m = /Duration:\s*(\d+):(\d{2}):(\d{2}(?:\.\d+)?)/.exec(String(ffmpegOutput || ''));
  if (!m) return null;
  const s = Number(m[1]) * 3600 + Number(m[2]) * 60 + Number(m[3]);
  return Number.isFinite(s) && s > 0 ? Math.round(s * 10) / 10 : null;
}

/** Voice notes, audio and video get their length recorded. */
const hasLength = (mime) => /^(audio|video)\//.test(baseMime(mime));

// ---------------------------------------------------------------------------
// Reply / forward / delete from WPC (2026-12-21).

/**
 * How a saved file goes out again through the Cloud API (forwarding), or
 * null when WhatsApp doesn't take that kind: images only JPEG / PNG, video
 * MP4 / 3GPP, stickers WebP; anything else can still go as a document.
 */
function sendAs(type, mime) {
  const m = baseMime(mime);
  if (type === 'sticker') return m === 'image/webp' ? 'sticker' : null;
  if (type === 'image') return ['image/jpeg', 'image/png'].includes(m) ? 'image' : 'document';
  if (type === 'video') return ['video/mp4', 'video/3gpp'].includes(m) ? 'video' : 'document';
  if (type === 'audio') {
    return ['audio/aac', 'audio/amr', 'audio/mpeg', 'audio/mp4', 'audio/ogg', 'audio/opus'].includes(m) ? 'audio' : 'document';
  }
  if (type === 'document') return 'document';
  return null;
}

/** The Graph body of a media message (uploaded media id). */
function mediaBody(to, as, mediaId, { caption = '', filename = '', voice = false, replyTo = null } = {}) {
  const part = { id: mediaId };
  if (caption && ['image', 'video', 'document'].includes(as)) part.caption = caption.slice(0, 1024);
  if (as === 'document') part.filename = filename || 'file';
  if (as === 'audio' && voice) part.voice = true;
  return {
    messaging_product: 'whatsapp', recipient_type: 'individual', to, type: as, [as]: part,
    ...(replyTo ? { context: { message_id: replyTo } } : {}),
  };
}

/**
 * Splits forward targets: chats whose 24-hour window is open get it, the
 * others can't (WhatsApp allows only templates there), the chat it came from
 * and unknown ids are dropped. [chats]: {id: {lastInAtMs}}.
 */
function forwardTargets(fromChatId, toChatIds, chats, nowMs, windowMs = 24 * 3600 * 1000) {
  const out = { send: [], closed: [], unknown: [] };
  for (const id of [...new Set(toChatIds || [])]) {
    if (id === fromChatId) continue;
    const c = chats[id];
    if (!c) out.unknown.push(id);
    else if (nowMs - (c.lastInAtMs || 0) > windowMs) out.closed.push(id);
    else out.send.push(id);
  }
  return out;
}

/** What is left of a message deleted in WPC: who and when, no content. */
function deletedFields(byId, at) {
  return { deleted: true, deletedBy: byId, deletedAt: at, text: '' };
}

/**
 * New incoming live messages to count as unread. [isNew] per message; with
 * [repliedAt] (our newest new reply) only those after it count.
 */
function unreadAfter(list, isNew, repliedAt) {
  let n = 0;
  list.forEach((m, i) => {
    if (!isNew[i] || m.dir !== 'in' || m.via !== 'live' || m.type === 'reaction') return;
    if (repliedAt != null && (m.at || 0) <= repliedAt) return;
    n++;
  });
  return n;
}

/**
 * When the newest thing we did in this chat happened, or null: a reply from
 * the phone or WPC, or a reaction (2026-12-22) — nobody answers or reacts
 * without having the chat open, so everything before it was read. Meta sends
 * no event for reading alone.
 */
function readProofAt(list, isNew) {
  let at = null;
  list.forEach((m, i) => {
    if (isNew[i] && m.dir === 'out' && m.via !== 'history') at = Math.max(at ?? 0, m.at || 0);
  });
  return at;
}

module.exports = {
  unreadAfter, readProofAt,
  sendAs, mediaBody, forwardTargets, deletedFields,
  parseDuration, hasLength,
  signatureOk, parseWebhook, previewOf, chatKey, digits, STATUS_RANK,
  KEEP_DAYS, MEDIA_MAX_BYTES, keepCutoff, wantsMedia, mediaExt, mediaPath, needsM4a, baseMime,
};
