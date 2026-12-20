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
  if (type === 'button') out.text = m.button?.text || '';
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
  const out = { numbers: [], messages: [], statuses: [], ignored: [] };
  if (!body || body.object !== 'whatsapp_business_account' || !Array.isArray(body.entry)) return out;
  const seenNumbers = new Set();
  for (const entry of body.entry) {
    const wabaId = String(entry?.id || '');
    for (const change of entry?.changes || []) {
      const field = change?.field;
      const v = change?.value || {};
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

module.exports = { signatureOk, parseWebhook, previewOf, chatKey, digits, STATUS_RANK };
