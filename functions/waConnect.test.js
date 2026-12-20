'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { wabaIdsOf, pickWaba, pickNumber, newPin, numberFields, graphError, connectSteps } = require('./waConnect');

test('granted accounts come from both WhatsApp scopes, once each', () => {
  const ids = wabaIdsOf([
    { scope: 'business_management', target_ids: ['999'] },
    { scope: 'whatsapp_business_management', target_ids: ['111', 222] },
    { scope: 'whatsapp_business_messaging', target_ids: ['111'] },
  ]);
  assert.deepEqual(ids, ['111', '222']);
  assert.deepEqual(wabaIdsOf(undefined), []);
});

test('the reported account must be granted', () => {
  assert.deepEqual(pickWaba('111', ['111', '222']), { wabaId: '111' });
  assert.match(pickWaba('333', ['111']).error, /not shared/);
});

test('without a report: the only granted account, else an error', () => {
  assert.deepEqual(pickWaba('', ['111']), { wabaId: '111' });
  assert.match(pickWaba(null, []).error, /No WhatsApp account/);
  assert.match(pickWaba(undefined, ['1', '2']).error, /Several/);
});

test('the number must belong to the account', () => {
  const nums = [{ id: '5001' }, { id: '5002' }];
  assert.deepEqual(pickNumber('5002', nums), { phoneNumberId: '5002' });
  assert.match(pickNumber('6000', nums).error, /not in the WhatsApp account/);
  assert.deepEqual(pickNumber('', [{ id: 7 }]), { phoneNumberId: '7' });
  assert.match(pickNumber('', nums).error, /several numbers/);
  assert.match(pickNumber('', []).error, /no phone number/);
});

test('PIN is six digits', () => {
  for (let i = 0; i < 50; i++) assert.match(newPin(), /^\d{6}$/);
});

test('number fields keep only what Meta sent', () => {
  assert.deepEqual(numberFields({
    display_phone_number: '+966 50 123 4567', verified_name: 'Wood Panels Co', quality_rating: 'GREEN',
    platform_type: 'CLOUD_API', is_on_biz_app: true,
  }), {
    display: '966501234567', displayText: '+966 50 123 4567', verifiedName: 'Wood Panels Co',
    quality: 'GREEN', platformType: 'CLOUD_API', onBizApp: true,
  });
  assert.deepEqual(numberFields(null), {});
});

test('errors read like Meta wrote them', () => {
  assert.equal(graphError({ error: { message: 'Invalid code', error_user_msg: 'Code expired' } }, 400), 'Code expired');
  assert.equal(graphError({ error: { message: 'Invalid code' } }, 400), 'Invalid code');
  assert.equal(graphError({}, 500), 'WhatsApp refused (500)');
});

test('coexistence shares contacts + history; API-only numbers are registered', () => {
  assert.deepEqual(connectSteps(true), ['subscribe', 'syncContacts', 'syncHistory']);
  assert.deepEqual(connectSteps(false), ['subscribe', 'register']);
});
