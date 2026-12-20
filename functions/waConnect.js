'use strict';
/**
 * Connecting a WhatsApp number to WPC through Meta's Embedded Signup
 * (2026-12-20). The browser runs Meta's pop-up (Facebook Login for Business
 * with the Embedded Signup configuration) and gets back a one-time `code` plus
 * the session info Meta posts to the page {waba_id, phone_number_id,
 * business_id}. The `waConnect` callable (index.js) then:
 *   1. swaps the code for a business token (oauth/access_token),
 *   2. asks Meta which WhatsApp accounts that token really covers
 *      (debug_token granular_scopes) — the browser's ids are never trusted alone,
 *   3. checks the number belongs to that account,
 *   4. subscribes our app to the account's webhooks,
 *   5. coexistence (number stays on the WhatsApp Business app): asks Meta to
 *      share the contacts and the chat history (must be within 24 h);
 *      API-only numbers: registers the number with a 6-digit PIN,
 *   6. saves the token (wa_tokens, functions only) and the number (wa_numbers).
 * Pure parts here, node tested in waConnect.test.js.
 */
const { randomInt } = require('node:crypto');

/** Every WhatsApp Business account id the token was granted (from debug_token). */
function wabaIdsOf(granularScopes) {
  const ids = new Set();
  for (const s of granularScopes || []) {
    if (s?.scope !== 'whatsapp_business_management' && s?.scope !== 'whatsapp_business_messaging') continue;
    for (const id of s.target_ids || []) ids.add(String(id));
  }
  return [...ids];
}

/**
 * The account to connect: the one Meta's pop-up reported, if the token covers
 * it; without a report, the only account the token covers. Else an error text.
 */
function pickWaba(sessionWabaId, granted) {
  const want = sessionWabaId ? String(sessionWabaId) : '';
  if (want) {
    if (granted.includes(want)) return { wabaId: want };
    return { error: 'The WhatsApp account from the sign-up was not shared with WPC. Please try again.' };
  }
  if (granted.length === 1) return { wabaId: granted[0] };
  if (!granted.length) return { error: 'No WhatsApp account was shared with WPC. Please try again and finish every step.' };
  return { error: 'Several WhatsApp accounts were shared. Please connect one number at a time.' };
}

/**
 * The number to connect among the account's numbers [{id, display_phone_number, …}]:
 * the reported one (must be there), else the only one.
 */
function pickNumber(sessionPhoneId, numbers) {
  const list = (numbers || []).map((n) => String(n.id));
  const want = sessionPhoneId ? String(sessionPhoneId) : '';
  if (want) {
    if (list.includes(want)) return { phoneNumberId: want };
    return { error: 'That phone number is not in the WhatsApp account that was shared.' };
  }
  if (list.length === 1) return { phoneNumberId: list[0] };
  if (!list.length) return { error: 'The WhatsApp account has no phone number yet.' };
  return { error: 'The WhatsApp account has several numbers; finish the sign-up with the one to connect.' };
}

/** A 6-digit two-step verification PIN for API-only numbers. */
function newPin() {
  return String(randomInt(0, 1000000)).padStart(6, '0');
}

const digits = (s) => String(s ?? '').replace(/\D/g, '');

/** The wa_numbers fields from Meta's phone number object (missing values left out). */
function numberFields(info) {
  const i = info || {};
  const out = {};
  if (i.display_phone_number) {
    out.display = digits(i.display_phone_number);
    out.displayText = String(i.display_phone_number);
  }
  if (i.verified_name) out.verifiedName = String(i.verified_name);
  if (i.quality_rating) out.quality = String(i.quality_rating);
  if (i.platform_type) out.platformType = String(i.platform_type);
  if (i.status) out.status = String(i.status);
  if (i.code_verification_status) out.codeVerification = String(i.code_verification_status);
  if (typeof i.is_on_biz_app === 'boolean') out.onBizApp = i.is_on_biz_app;
  return out;
}

/** Meta's error object → one readable line. */
function graphError(data, status) {
  const e = data?.error || {};
  return e.error_user_msg || e.message || `WhatsApp refused (${status})`;
}

/** The steps after the account is checked, in order. */
function connectSteps(coexistence) {
  return coexistence
    ? ['subscribe', 'syncContacts', 'syncHistory']
    : ['subscribe', 'register'];
}

module.exports = { wabaIdsOf, pickWaba, pickNumber, newPin, numberFields, graphError, connectSteps };
