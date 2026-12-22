'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { createHmac } = require('node:crypto');
const { signatureOk, parseWebhook, previewOf } = require('./whatsapp');

const meta = { display_phone_number: '15556332498', phone_number_id: '1538882242637240' };
const wrap = (field, value) => ({
  object: 'whatsapp_business_account',
  entry: [{ id: '2783483648755697', changes: [{ field, value: { messaging_product: 'whatsapp', metadata: meta, ...value } }] }],
});

test('signature: right secret only', () => {
  const raw = Buffer.from('{"a":1}');
  const sig = 'sha256=' + createHmac('sha256', 'secret').update(raw).digest('hex');
  assert.equal(signatureOk(raw, sig, 'secret'), true);
  assert.equal(signatureOk(raw, sig, 'other'), false);
  assert.equal(signatureOk(Buffer.from('{"a":2}'), sig, 'secret'), false);
  assert.equal(signatureOk(raw, undefined, 'secret'), false);
  assert.equal(signatureOk(raw, 'sha1=abc', 'secret'), false);
});

test('incoming text with profile name', () => {
  const r = parseWebhook(wrap('messages', {
    contacts: [{ profile: { name: 'Ahmed' }, wa_id: '966501234567' }],
    messages: [{ from: '966501234567', id: 'wamid.1', timestamp: '1766200000', type: 'text', text: { body: 'مرحبا' } }],
  }));
  assert.deepEqual(r.numbers, [{ phoneNumberId: '1538882242637240', display: '15556332498', wabaId: '2783483648755697' }]);
  assert.equal(r.messages.length, 1);
  const m = r.messages[0];
  assert.equal(m.key, '1538882242637240_966501234567');
  assert.equal(m.dir, 'in');
  assert.equal(m.via, 'live');
  assert.equal(m.text, 'مرحبا');
  assert.equal(m.profileName, 'Ahmed');
  assert.equal(m.at, 1766200000000);
});

test('image with caption, document, location, reaction, reply', () => {
  const r = parseWebhook(wrap('messages', {
    messages: [
      { from: '966501234567', id: 'a', timestamp: '1', type: 'image', image: { id: 'MEDIA1', mime_type: 'image/jpeg', caption: 'this decor' }, context: { id: 'wamid.0' } },
      { from: '966501234567', id: 'b', timestamp: '2', type: 'document', document: { id: 'MEDIA2', mime_type: 'application/pdf', filename: 'po.pdf' } },
      { from: '966501234567', id: 'c', timestamp: '3', type: 'location', location: { latitude: 24.7, longitude: 46.6, name: 'Showroom' } },
      { from: '966501234567', id: 'd', timestamp: '4', type: 'reaction', reaction: { message_id: 'wamid.0', emoji: '👍' } },
    ],
  }));
  const [img, doc, loc, rea] = r.messages;
  assert.equal(img.media.id, 'MEDIA1');
  assert.equal(img.text, 'this decor');
  assert.equal(img.replyTo, 'wamid.0');
  assert.equal(doc.media.filename, 'po.pdf');
  assert.equal(previewOf(doc), '📄 Document');
  assert.deepEqual(loc.location, { lat: 24.7, lng: 46.6, name: 'Showroom', address: '' });
  assert.equal(rea.reaction.emoji, '👍');
});

test('statuses keep errors and pricing', () => {
  const r = parseWebhook(wrap('messages', {
    statuses: [
      { id: 'wamid.9', status: 'read', timestamp: '10', recipient_id: '966501234567' },
      { id: 'wamid.8', status: 'failed', timestamp: '11', recipient_id: '966501234567', errors: [{ code: 131047, title: 'Re-engagement message' }], pricing: { billable: false, category: 'service' } },
    ],
  }));
  assert.equal(r.messages.length, 0);
  assert.equal(r.statuses[0].status, 'read');
  assert.equal(r.statuses[0].key, '1538882242637240_966501234567');
  assert.deepEqual(r.statuses[1].errors, [{ code: 131047, title: 'Re-engagement message' }]);
  assert.equal(r.statuses[1].category, 'service');
});

test('echo = sent from the phone app, chat keyed by the customer', () => {
  const r = parseWebhook(wrap('smb_message_echoes', {
    message_echoes: [{ from: '15556332498', to: '966501234567', id: 'e1', timestamp: '5', type: 'text', text: { body: 'price is 260' } }],
  }));
  assert.equal(r.messages[0].dir, 'out');
  assert.equal(r.messages[0].via, 'phone');
  assert.equal(r.messages[0].key, '1538882242637240_966501234567');
});

test('history: direction from the business number', () => {
  const r = parseWebhook(wrap('history', {
    history: [{ metadata: { phase: 0 }, threads: [{ id: '966501234567', messages: [
      { from: '966501234567', id: 'h1', timestamp: '6', type: 'text', text: { body: 'hi' } },
      { from: '15556332498', id: 'h2', timestamp: '7', type: 'text', text: { body: 'hello' }, history_context: { status: 'READ' } },
    ] }] }],
  }));
  assert.deepEqual(r.messages.map((m) => [m.dir, m.via]), [['in', 'history'], ['out', 'history']]);
  assert.equal(r.messages[1].historyStatus, 'READ');
});

test('other objects and fields are ignored', () => {
  assert.deepEqual(parseWebhook({ object: 'page', entry: [] }).messages, []);
  const r = parseWebhook(wrap('smb_app_state_sync', { state_sync: [] }));
  assert.deepEqual(r.ignored, ['smb_app_state_sync']);
  assert.equal(r.numbers.length, 1);
});

const { wantsMedia, mediaExt, mediaPath, needsM4a, keepCutoff } = require('./whatsapp');

test('media: only new live / phone messages, once', () => {
  const live = { via: 'live', media: { id: 'm1' } };
  assert.equal(wantsMedia(undefined, live), true);
  assert.equal(wantsMedia(undefined, { ...live, via: 'phone' }), true);
  assert.equal(wantsMedia(undefined, { ...live, via: 'history' }), false);
  assert.equal(wantsMedia(undefined, { via: 'live', type: 'text' }), false);
  // A stub (status first) filled in by the message = first time with media.
  assert.equal(wantsMedia({ stub: true, via: 'unknown' }, live), true);
  // Meta re-sends the same message / our own update after saving: no second download.
  assert.equal(wantsMedia(live, live), false);
  assert.equal(wantsMedia(undefined, { via: 'live', media: { id: 'm1', path: 'x' } }), false);
  assert.equal(wantsMedia(undefined, { via: 'live', media: { id: 'm1', error: 'gone' } }), false);
});

test('media: file names and voice notes', () => {
  assert.equal(mediaExt('application/pdf', 'Quote S123.PDF'), 'pdf');
  assert.equal(mediaExt('audio/ogg; codecs=opus', null), 'ogg');
  assert.equal(mediaExt('image/jpeg'), 'jpg');
  assert.equal(mediaExt('application/x-weird', 'no extension'), 'bin');
  assert.equal(mediaPath('1_9665', 'wamid.X', 'jpg'), 'wa_media/1_9665/wamid.X.jpg');
  assert.equal(needsM4a('audio/ogg; codecs=opus'), true);
  assert.equal(needsM4a('audio/mpeg'), false);
  assert.equal(needsM4a('video/mp4'), false);
});

test('retention: 90 days', () => {
  const now = Date.UTC(2026, 11, 21);
  assert.equal(keepCutoff(now), Date.UTC(2026, 8, 22));
});

const { parseDuration, hasLength } = require('./whatsapp');

test('length of voice notes and videos', () => {
  assert.equal(parseDuration('Input #0, ogg\n  Duration: 00:00:07.48, start: 0.000000, bitrate: 7 kb/s'), 7.5);
  assert.equal(parseDuration('  Duration: 01:02:03.00, start'), 3723);
  assert.equal(parseDuration('  Duration: N/A, start'), null);
  assert.equal(parseDuration(''), null);
  assert.equal(hasLength('audio/ogg; codecs=opus'), true);
  assert.equal(hasLength('video/mp4'), true);
  assert.equal(hasLength('image/jpeg'), false);
});

const { sendAs, mediaBody, forwardTargets } = require('./whatsapp');

test('forward: what WhatsApp takes', () => {
  assert.equal(sendAs('image', 'image/jpeg'), 'image');
  assert.equal(sendAs('image', 'image/webp'), 'document');
  assert.equal(sendAs('video', 'video/mp4'), 'video');
  assert.equal(sendAs('video', 'video/quicktime'), 'document');
  assert.equal(sendAs('audio', 'audio/ogg; codecs=opus'), 'audio');
  assert.equal(sendAs('sticker', 'image/webp'), 'sticker');
  assert.equal(sendAs('sticker', 'image/png'), null);
  assert.equal(sendAs('text', ''), null);
  const b = mediaBody('9665', 'image', 'M1', { caption: 'Hi', filename: 'x', replyTo: 'wamid.A' });
  assert.deepEqual(b.image, { id: 'M1', caption: 'Hi' });
  assert.deepEqual(b.context, { message_id: 'wamid.A' });
  assert.deepEqual(mediaBody('9665', 'document', 'M2', {}).document, { id: 'M2', filename: 'file' });
  assert.deepEqual(mediaBody('9665', 'audio', 'M3', { voice: true, caption: 'no' }).audio, { id: 'M3', voice: true });
});

test('forward: only chats whose 24-hour window is open', () => {
  const now = Date.UTC(2026, 11, 21, 12);
  const chats = { a: { lastInAtMs: now - 3600e3 }, b: { lastInAtMs: now - 30 * 3600e3 }, c: {} };
  assert.deepEqual(forwardTargets('a', ['a', 'b', 'c', 'x', 'b'], chats, now), { send: [], closed: ['b', 'c'], unknown: ['x'] });
  assert.deepEqual(forwardTargets('z', ['a'], chats, now).send, ['a']);
});

test('template status updates and stop button', () => {
  const body = {
    object: 'whatsapp_business_account',
    entry: [{ id: 'W1', changes: [{ field: 'message_template_status_update', value: {
      event: 'REJECTED', message_template_id: 99, message_template_name: 'wpc_news', message_template_language: 'ar', reason: 'INVALID_FORMAT',
    } }] }],
  };
  assert.deepEqual(parseWebhook(body).templates, [{ wabaId: 'W1', id: '99', name: 'wpc_news', lang: 'ar', status: 'REJECTED', reason: 'INVALID_FORMAT' }]);
  const btn = parseWebhook(wrap('messages', { messages: [{ from: '9665', id: 'wamid.B', timestamp: '1', type: 'button', button: { text: 'Stop updates', payload: 'wpc_stop' } }] }));
  assert.equal(btn.messages[0].buttonPayload, 'wpc_stop');
  assert.equal(btn.messages[0].text, 'Stop updates');
});

test('a reply from the phone clears unread; later customer messages count again', () => {
  const { unreadAfter } = require('./whatsapp');
  const inn = (at) => ({ dir: 'in', via: 'live', type: 'text', at });
  const out = (at) => ({ dir: 'out', via: 'phone', type: 'text', at });
  assert.equal(unreadAfter([inn(1), inn(2)], [true, true], null), 2);
  assert.equal(unreadAfter([inn(1), out(3), inn(4)], [true, true, true], 3), 1);
  assert.equal(unreadAfter([inn(1), out(3)], [true, true], 3), 0);
  assert.equal(unreadAfter([inn(5)], [false], null), 0);
  assert.equal(unreadAfter([{ ...inn(6), type: 'reaction' }], [true], null), 0);
});

test('a reply or reaction from the phone proves the chat was read; history does not', () => {
  const { readProofAt, unreadAfter } = require('./whatsapp');
  const m = (dir, at, o = {}) => ({ dir, via: dir === 'in' ? 'live' : 'phone', type: 'text', at, ...o });
  assert.equal(readProofAt([m('in', 1)], [true]), null);
  assert.equal(readProofAt([m('in', 1), m('out', 3)], [true, true]), 3);
  const list = [m('in', 1), m('out', 2, { type: 'reaction' }), m('in', 5)];
  assert.equal(readProofAt(list, [true, true, true]), 2);
  assert.equal(unreadAfter(list, [true, true, true], 2), 1);
  assert.equal(readProofAt([m('out', 3, { via: 'history' })], [true]), null);
  assert.equal(readProofAt([m('out', 3)], [false]), null);
});
