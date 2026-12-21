'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const t = require('./waTemplates');

test('every template has both languages, examples and the right number of values', () => {
  for (const def of Object.values(t.TEMPLATES)) {
    for (const lang of t.LANGS) {
      const nums = [...def.text[lang].matchAll(/\{\{(\d+)\}\}/g)].map((m) => Number(m[1]));
      assert.deepEqual([...new Set(nums)].sort(), def.params.map((_, i) => i + 1), `${def.name} ${lang}`);
      assert.equal(def.examples[lang].length, def.params.length);
      // Meta: a body may not start or end with a variable.
      assert.ok(!/^\{\{/.test(def.text[lang]) && !/\}\}$/.test(def.text[lang].trim()));
    }
  }
});

test('create body', () => {
  const b = t.createBody(t.TEMPLATES.news, 'ar', 'HANDLE');
  assert.equal(b.name, 'wpc_news');
  assert.equal(b.language, 'ar');
  assert.equal(b.category, 'MARKETING');
  assert.deepEqual(b.components[0], { type: 'HEADER', format: 'IMAGE', example: { header_handle: ['HANDLE'] } });
  assert.equal(b.components[3].buttons[0].text, 'إيقاف التحديثات');
  assert.equal(t.createBody(t.TEMPLATES.invoice, 'en', 'H').components.length, 3);
});

test('values: no new lines, filled text, problems', () => {
  assert.equal(t.cleanParam('a\nb\t c      d'), 'a b  c   d');
  assert.equal(t.fillText(t.TEMPLATES.quotation, 'en', ['Ali', 'S1', '01/01/2027']).split('\n')[2],
    'Please find attached our quotation S1, valid until 01/01/2027.');
  assert.deepEqual(t.paramProblems(t.TEMPLATES.quotation, ['Ali', 'S1']), ['needs 3 values']);
  assert.deepEqual(t.paramProblems(t.TEMPLATES.quotation, ['Ali', ' ', 'x']), ['number is empty']);
  assert.deepEqual(t.paramProblems(t.TEMPLATES.quotation, ['Ali', 'S1', 'x']), []);
});

test('send bodies', () => {
  const tb = t.templateBody(t.TEMPLATES.invoice, 'en', '9665', ['A', 'B', 'C', 'D'], { id: 'M', filename: 'INV.pdf' });
  assert.equal(tb.template.name, 'wpc_invoice');
  assert.deepEqual(tb.template.components[0].parameters[0], { type: 'document', document: { id: 'M', filename: 'INV.pdf' } });
  assert.equal(tb.template.components[1].parameters.length, 4);
  const nb = t.templateBody(t.TEMPLATES.news, 'en', '9665', ['A', 'News'], { id: 'I' });
  assert.equal(nb.template.components[2].parameters[0].payload, 'wpc_stop');
  const fb = t.freeBody(t.TEMPLATES.invoice, 'ar', '9665', ['A', 'B', 'C', 'D'], { id: 'M', filename: 'INV.pdf' });
  assert.equal(fb.type, 'document');
  assert.ok(fb.document.caption.startsWith('مرحبًا A'));
  assert.equal(t.freeBody(t.TEMPLATES.news, 'en', '9665', ['A', 'B'], { id: 'I' }).type, 'image');
});

test('statuses and what is missing', () => {
  const s = t.statusesOf([
    { id: '1', name: 'wpc_quotation', language: 'en', status: 'APPROVED', rejected_reason: 'NONE' },
    { id: '2', name: 'wpc_news', language: 'ar', status: 'REJECTED', rejected_reason: 'INVALID_FORMAT' },
    { id: '3', name: 'hello_world', language: 'en_US', status: 'APPROVED' },
  ]);
  assert.deepEqual(Object.keys(s).sort(), ['wpc_news:ar', 'wpc_quotation:en']);
  assert.equal(s['wpc_quotation:en'].reason, null);
  assert.equal(s['wpc_news:ar'].reason, 'INVALID_FORMAT');
  assert.equal(t.missing(s).length, 6);
});

test('phone numbers to WhatsApp ids', () => {
  assert.equal(t.waIdFromPhone('0501234567'), '966501234567');
  assert.equal(t.waIdFromPhone('+966 50 123 4567'), '966501234567');
  assert.equal(t.waIdFromPhone('00966501234567'), '966501234567');
  assert.equal(t.waIdFromPhone('501234567'), '966501234567');
  assert.equal(t.waIdFromPhone('٠٥٠١٢٣٤٥٦٧'), '966501234567');
  assert.equal(t.waIdFromPhone('011 456 7890'), '');
  assert.equal(t.waIdFromPhone('+971 50 123 4567'), '971501234567');
  assert.equal(t.waIdFromPhone(''), '');
});

test('stop replies', () => {
  assert.equal(t.isStopReply({ dir: 'in', buttonPayload: 'wpc_stop' }), true);
  assert.equal(t.isStopReply({ dir: 'in', text: ' STOP ' }), true);
  assert.equal(t.isStopReply({ dir: 'in', text: 'إيقاف' }), true);
  assert.equal(t.isStopReply({ dir: 'in', text: 'stop sending the wrong colour' }), false);
  assert.equal(t.isStopReply({ dir: 'out', text: 'stop' }), false);
});

test('sample pdf', () => {
  const pdf = t.samplePdf().toString('latin1');
  assert.ok(pdf.startsWith('%PDF-1.4') && pdf.trimEnd().endsWith('%%EOF'));
});
