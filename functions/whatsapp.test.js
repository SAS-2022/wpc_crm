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
