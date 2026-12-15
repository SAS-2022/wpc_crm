const test = require('node:test');
const assert = require('node:assert/strict');
const { createVals, updateVals, stateAllows, mayQuote, htmlToText, textToHtml } = require('./odooQuotes');
const { checkValues, odooWriter } = require('./odoo');

const line = (productId, qty, extra = {}) => ({ productId, qty, ...extra });

test('createVals: partner, company, salesperson, header, lines (price / discount only when given)', () => {
  const v = createVals({
    partnerId: 55, companyId: 1, validity: '2026-12-31', customerRef: ' PO-7 ', note: '',
    lines: [line(9, 2), line(10, 1.5, { price: 120, discount: 5, description: 'Cut to size' })],
  }, { salespersonId: 22 });
  assert.deepEqual(v, {
    partner_id: 55, company_id: 1, user_id: 22, validity_date: '2026-12-31', client_order_ref: 'PO-7',
    order_line: [
      [0, 0, { product_id: 9, product_uom_qty: 2, sequence: 10 }],
      [0, 0, { product_id: 10, product_uom_qty: 1.5, sequence: 20, price_unit: 120, discount: 5, name: 'Cut to size' }],
    ],
  });
  assert.doesNotThrow(() => checkValues('sale.order', 'create', v));
});

test('createVals refuses bad input', () => {
  assert.throws(() => createVals({ partnerId: 0, companyId: 1, lines: [line(9, 1)] }), /customer/);
  assert.throws(() => createVals({ partnerId: 5, companyId: 2, lines: [line(9, 1)] }), /company/);
  assert.throws(() => createVals({ partnerId: 5, companyId: 1, lines: [] }), /at least one/);
  assert.throws(() => createVals({ partnerId: 5, companyId: 1, lines: [line(9, 0)] }), /quantity/);
  assert.throws(() => createVals({ partnerId: 5, companyId: 1, lines: [line(9, 1, { discount: 120 })] }), /Discount/);
  assert.throws(() => createVals({ partnerId: 5, companyId: 1, lines: [line(9, 1, { price: -1 })] }), /negative/);
});

test('updateVals: change kept lines, add new ones, remove the rest', () => {
  const v = updateVals({ note: 'x', lines: [line(9, 3, { lineId: 101 }), line(11, 1)] }, [101, 102]);
  assert.deepEqual(v.order_line, [
    [1, 101, { product_id: 9, product_uom_qty: 3, sequence: 10 }],
    [0, 0, { product_id: 11, product_uom_qty: 1, sequence: 20 }],
    [2, 102],
  ]);
  assert.equal(v.note, '<p>x</p>');
  assert.equal('validity_date' in v, false);
  assert.throws(() => updateVals({ lines: [line(9, 1, { lineId: 999 })] }, [101]), /removed in Odoo/);
});

test('stateAllows: edit / confirm quotations only; cancel also orders; back to quotation from cancelled', () => {
  assert.equal(stateAllows('quote.update', 'draft'), true);
  assert.equal(stateAllows('quote.update', 'sale'), false);
  assert.equal(stateAllows('quote.confirm', 'sent'), true);
  assert.equal(stateAllows('quote.cancel', 'sale'), true);
  assert.equal(stateAllows('quote.draft', 'cancel'), true);
  assert.equal(stateAllows('quote.draft', 'draft'), false);
});

test('mayQuote: own = their client, team = also their team\'s, all = anyone', () => {
  assert.equal(mayQuote({ uid: 'a', level: 'own', client: { assignedTo: 'a' } }), true);
  assert.equal(mayQuote({ uid: 'a', level: 'own', client: { assignedTo: 'b' } }), false);
  assert.equal(mayQuote({ uid: 'k', level: 'team', client: { assignedTo: 'b' }, ownerKam: 'k' }), true);
  assert.equal(mayQuote({ uid: 'k', level: 'own', client: { assignedTo: 'b' }, ownerKam: 'k' }), false);
  assert.equal(mayQuote({ uid: 'a', level: 'own', client: null }), false);
  assert.equal(mayQuote({ uid: 'x', level: 'all', client: null }), true);
  assert.equal(mayQuote({ uid: 'a', level: 'own', doc: { ownerIds: ['a'], teamIds: ['a', 'k'] } }), true);
  assert.equal(mayQuote({ uid: 'k', level: 'team', doc: { ownerIds: ['a'], teamIds: ['a', 'k'] } }), true);
  assert.equal(mayQuote({ uid: 'a', level: 'none', client: { assignedTo: 'a' } }), false);
});

test('writer whitelist: other models, fields and line fields are refused', () => {
  assert.throws(() => checkValues('res.partner', 'create', { name: 'x' }), /Refused/);
  assert.throws(() => checkValues('sale.order', 'write', { partner_id: 3 }), /Refused/);
  assert.throws(() => checkValues('sale.order', 'write', { order_line: [[5, 0, 0]] }), /Refused/);
  assert.throws(() => checkValues('sale.order', 'write', { order_line: [[0, 0, { tax_id: [6, 0, []] }]] }), /Refused/);
});

test('writer refuses the live database (by settings, and by its uuid before any write)', async () => {
  assert.throws(() => odooWriter({ login: 'x', apiKey: 'y', url: 'https://wood-panels-co.odoo.com', db: 'wood-panels-co' }), /live/);
  assert.throws(() => odooWriter({ login: 'x', apiKey: 'y', live: true }), /live writes are off/);
  // A "test" address that answers with the live uuid: refused before writing.
  const calls = [];
  const fetchFn = async (_url, init) => {
    const body = JSON.parse(init.body);
    calls.push(body.params.method);
    const result = body.params.service === 'common' ? 7
      : body.params.args[4] === 'search_read' ? [{ key: 'database.uuid', value: 'e48e0e23-aaaa' }] : 1;
    return { ok: true, json: async () => ({ result }) };
  };
  const w = odooWriter({ login: 'x', apiKey: 'y', fetchFn });
  await assert.rejects(() => w.create('sale.order', { partner_id: 1, company_id: 1, order_line: [] }), /live database/);
  assert.equal(calls.filter((m) => m === 'execute_kw').length, 1); // only the uuid read
});

test('sections, notes, descriptions and the template', () => {
  const v = createVals({
    partnerId: 5, companyId: 1, templateId: 6,
    lines: [{ kind: 'section', text: ' Kitchen ' }, line(9, 2, { description: '[066] Panel\nCut to 60 cm' }), { kind: 'note', text: 'Deliver after 4 pm' }],
  });
  assert.equal(v.sale_order_template_id, 6);
  assert.equal('note' in v, false); // Odoo fills the terms from the template
  assert.deepEqual(v.order_line, [
    [0, 0, { name: 'Kitchen', sequence: 10, display_type: 'line_section' }],
    [0, 0, { product_id: 9, product_uom_qty: 2, sequence: 20, name: '[066] Panel\nCut to 60 cm' }],
    [0, 0, { name: 'Deliver after 4 pm', sequence: 30, display_type: 'line_note' }],
  ]);
  assert.doesNotThrow(() => checkValues('sale.order', 'create', v));
  assert.throws(() => createVals({ partnerId: 5, companyId: 1, lines: [{ kind: 'section', text: 'A' }] }), /at least one product/);
  assert.throws(() => createVals({ partnerId: 5, companyId: 1, lines: [line(9, 1), { kind: 'section', text: ' ' }] }), /needs a text/);
  // Editing: an existing section keeps its type (not sent), can't become a product.
  const u = updateVals({ lines: [{ kind: 'section', text: 'Bathroom', lineId: 7 }, line(9, 1, { lineId: 8 })] },
    [{ id: 7, kind: 'section' }, { id: 8, kind: null }, { id: 9, kind: 'note' }]);
  assert.deepEqual(u.order_line, [[1, 7, { name: 'Bathroom', sequence: 10 }], [1, 8, { product_id: 9, product_uom_qty: 1, sequence: 20 }], [2, 9]]);
  assert.throws(() => updateVals({ lines: [line(9, 1, { lineId: 7 })] }, [{ id: 7, kind: 'section' }]), /changed type/);
});

test('terms: Odoo HTML to text and back', () => {
  assert.equal(htmlToText('<div><strong>Payment Terms</strong></div><div>All paid&nbsp;first &amp; more</div><p><br></p><p>Line</p>'),
    'Payment Terms\nAll paid first & more\n\nLine');
  assert.equal(textToHtml('A < B\n\nC'), '<p>A &lt; B</p><p><br></p><p>C</p>');
  assert.equal(htmlToText(false), '');
});
