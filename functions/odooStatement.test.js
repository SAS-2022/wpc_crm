const test = require('node:test');
const assert = require('node:assert');
const { shapeStatement } = require('./odooStatement');

const line = (id, date, debit, credit, residual, due = date) => ({
  id, date, debit, credit, amount_residual: residual, date_maturity: due, move_name: `M${id}`, move_id: [id, `M${id}`],
  journal_id: [1, 'Bills'], company_id: [1, 'Wood Panels Co'],
});

test('customer: balance = they owe us, overdue capped at what is due', () => {
  const s = shapeStatement({ id: 5, name: 'ACME', property_payment_term_id: [1, '30 Days'] }, [
    line(2, '2026-11-20', 0, 40, -40),
    line(1, '2026-11-01', 100, 0, 100, '2026-11-30'),
  ], 'customer', '2026-12-14');
  assert.deepStrictEqual(s.ledger.map((r) => r.balance), [100, 60]);
  assert.strictEqual(s.summary.due, 60);
  assert.strictEqual(s.summary.overdue, 60);
  assert.strictEqual(s.partner.paymentTerm, '30 Days');
});

test('vendor: sign turned, balance = we owe them, supplier payment term', () => {
  const s = shapeStatement({ id: 7, name: 'Starwood', property_supplier_payment_term_id: [2, '60 Days'] }, [
    line(1, '2026-10-01', 0, 1000, -1000, '2026-11-01'),
    line(2, '2026-10-15', 600, 0, 0),
    line(3, '2026-12-01', 0, 500, -500, '2027-01-30'),
  ], 'vendor', '2026-12-14');
  assert.deepStrictEqual(s.ledger.map((r) => r.balance), [1000, 400, 900]);
  assert.deepStrictEqual(s.ledger.map((r) => r.residual), [1000, 0, 500]);
  assert.strictEqual(s.summary.due, 1500);
  assert.strictEqual(s.summary.overdue, 1000);
  assert.strictEqual(s.partner.paymentTerm, '60 Days');
});
