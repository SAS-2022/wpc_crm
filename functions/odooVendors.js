// Vendors written from WPC (ERP phase 2, Purchasing, 2026-12-18, user: "build
// vendors and vendor bills on the test database"). Same queue as RFQs: the app
// writes `odoo_commands/{id}` and `odooCommandCreated` (index.js) runs it on
// the Odoo TEST database only.
//
//   vendor.create { vendor }
//   vendor.update { partnerId, baseWriteDate, vendor }   (vendors made in WPC)
// vendor = { name, isCompany, vat, cr, phone, mobile, email, street, city,
//            country (ISO code, '' = none), currency ('SAR' | 'EUR' | 'USD' | 'AED' | ''),
//            notes, bank { account, bankName, bic, holder },
//            paymentTerms { '1' | '4': termId | null } }   (per company: Odoo keeps
//            a vendor's payment terms per company)
//
// Checks (2026-12-18, user: limit VAT / CR digits, email and phone
// validation, bank details): Saudi VAT 15 digits 3…3, Saudi CR 10 digits,
// foreign ones up to 20 letters / digits; phones Saudi (mobile 5…, landline
// 1…, 800 / 92 numbers) saved as +966…, foreign ones need the country code
// (+ and 7–15 digits); IBANs checked (mod 97, Saudi = SA + 22). The same
// rules are in lib/features/erp/purchase/erp_bills.dart (keep in sync).
//
// Odoo: res.partner with supplier_rank 1 (shown as a vendor), no company
// (shared by both companies, like Odoo's existing vendors). Never a duplicate
// (user decision for clients, kept here): same VAT, CR or name (compared like
// the client duplicate check, without company words) as any active contact
// is refused and names the contact found.
//
// This file: the pure parts, node tested in odooVendors.test.js.

const { textToHtml } = require('./odooQuotes');

const VENDOR_KINDS = ['vendor.create', 'vendor.update'];
const VENDOR_CURRENCIES = ['SAR', 'EUR', 'USD', 'AED'];

const cleanText = (v, max) => (typeof v === 'string' ? v.trim().replace(/\s+/g, ' ').slice(0, max) : '');
const digits = (v) => String(v || '').replace(/\D+/g, '');

const upperId = (v) => String(v || '').toUpperCase().replace(/[^A-Z0-9]+/g, '');

/** Saudi numbers: the national part (no 0, no +966) of [raw], or null. */
function saudiNational(raw) {
  let d = digits(raw);
  if (/^\s*(\+|00)/.test(String(raw || ''))) {
    d = d.replace(/^00/, '');
    if (!d.startsWith('966')) return null;
    d = d.slice(3);
  } else if (d.startsWith('966') && d.length >= 12) {
    d = d.slice(3);
  }
  return d.replace(/^0/, '');
}

/**
 * A phone number cleaned for Odoo, or throws. [mobileOnly] = the Mobile box
 * (Saudi numbers must be 5…). Saudi (vendor in Saudi Arabia, or +966 typed):
 * mobile 5XXXXXXXX, landline 1[1-7]XXXXXXX → +966…; 800XXXXXXX and
 * 92XXXXXXX kept as dialled. Others: + (or 00) and 7–15 digits.
 */
function cleanPhone(raw, country, { mobileOnly = false } = {}) {
  const text = String(raw || '').trim();
  if (!text) return '';
  const intl = /^(\+|00)/.test(text);
  if (!intl || digits(text).replace(/^00/, '').startsWith('966')) {
    if (!intl && country && country !== 'SA') throw new Error('PHONE_CODE');
    const n = saudiNational(text);
    if (n && /^5\d{8}$/.test(n)) return `+966${n}`;
    if (!mobileOnly && n && /^1[1-7]\d{7}$/.test(n)) return `+966${n}`;
    const d = digits(text);
    if (!mobileOnly && !intl && (/^800\d{7}$/.test(d) || /^92\d{7}$/.test(d))) return d;
    throw new Error(mobileOnly ? 'MOBILE_BAD' : 'PHONE_BAD');
  }
  const d = digits(text).replace(/^00/, '');
  if (d.length < 7 || d.length > 15) throw new Error('PHONE_BAD');
  return `+${d}`;
}

const IBAN_LENGTH = { SA: 24, AE: 23, TR: 26, IT: 27, DE: 22, ES: 24, EG: 29, GB: 22, BH: 22, KW: 30, QA: 29, JO: 30, LB: 28, FR: 27, NL: 18, BE: 16, PT: 25, PL: 28, CH: 21, AT: 20 };

/** True when [iban] (no spaces, upper case) passes the IBAN check (length per country, mod 97). */
function ibanValid(iban) {
  if (!/^[A-Z]{2}\d{2}[A-Z0-9]{10,30}$/.test(iban)) return false;
  const len = IBAN_LENGTH[iban.slice(0, 2)];
  if (len && iban.length !== len) return false;
  if (iban.startsWith('SA') && !/^SA\d{4}[A-Z0-9]{18}$/.test(iban)) return false;
  const moved = iban.slice(4) + iban.slice(0, 4);
  let rest = 0;
  for (const ch of moved) {
    const n = /\d/.test(ch) ? ch : String(ch.charCodeAt(0) - 55);
    for (const c of n) rest = (rest * 10 + Number(c)) % 97;
  }
  return rest === 1;
}

/** Saudi banks by the 2-digit code in the IBAN (SAkk BB…). */
const SAUDI_BANKS = {
  10: { name: 'Saudi National Bank', bic: 'NCBKSAJE' },
  15: { name: 'Bank AlBilad', bic: 'ALBISARI' },
  20: { name: 'Riyad Bank', bic: 'RIBLSARI' },
  30: { name: 'Arab National Bank', bic: 'ARNBSARI' },
  45: { name: 'Saudi Awwal Bank', bic: 'SABBSARI' },
  55: { name: 'Banque Saudi Fransi', bic: 'BSFRSARI' },
  60: { name: 'Bank AlJazira', bic: 'BJAZSAJE' },
  65: { name: 'Saudi Investment Bank', bic: 'SIBCSARI' },
  80: { name: 'Al Rajhi Bank', bic: 'RJHISARI' },
  '05': { name: 'Alinma Bank', bic: 'INMASARI' },
};

/** The Saudi bank of a Saudi IBAN, or null. */
function saudiBankOf(iban) {
  if (!/^SA\d{4}/.test(iban || '')) return null;
  return SAUDI_BANKS[iban.slice(4, 6)] || null;
}

/** Bank details cleaned, null when none; throws when they don't look right. */
function checkBank(b, { country, name }) {
  if (!b || typeof b !== 'object') return null;
  const account = upperId(b.account);
  const bankName = cleanText(b.bankName, 100);
  const bic = upperId(b.bic).slice(0, 11);
  const holder = cleanText(b.holder, 200);
  if (!account && !bankName && !bic && !holder) return null;
  if (!account) throw new Error('Type the IBAN or account number');
  const looksIban = /^[A-Z]{2}\d{2}/.test(account);
  if (country === 'SA' || account.startsWith('SA') || looksIban) {
    if (!ibanValid(account)) throw new Error(country === 'SA' || account.startsWith('SA')
      ? 'A Saudi IBAN is SA and 22 more characters (24 in all) – check the number'
      : 'The IBAN doesn\'t look right – check the number');
  } else if (!/^[A-Z0-9]{5,34}$/.test(account)) {
    throw new Error('The account number doesn\'t look right');
  }
  if (bic && !/^[A-Z]{4}[A-Z]{2}[A-Z0-9]{2}([A-Z0-9]{3})?$/.test(bic)) throw new Error('A SWIFT / BIC code has 8 or 11 letters and digits');
  const known = saudiBankOf(account);
  return {
    account,
    bankName: bankName || (known ? known.name : ''),
    bic: bic || (known ? known.bic : ''),
    holder: holder || name,
  };
}

const PHONE_ERRORS = {
  PHONE_CODE: 'Start a foreign number with its country code, e.g. +971…',
  PHONE_BAD: 'The phone number doesn\'t look right',
  MOBILE_BAD: 'A Saudi mobile number is 05X XXX XXXX',
};

/** Checks and cleans the form; throws a readable message. */
function checkVendor(v) {
  if (!v || typeof v !== 'object') throw new Error('Vendor details missing');
  const country = cleanText(v.country, 2).toUpperCase();
  const saudi = country === 'SA';
  const out = {
    name: cleanText(v.name, 200),
    isCompany: v.isCompany !== false,
    vat: saudi ? digits(v.vat) : upperId(v.vat),
    cr: saudi ? digits(v.cr) : upperId(v.cr),
    phone: '',
    mobile: '',
    email: cleanText(v.email, 200).toLowerCase(),
    street: cleanText(v.street, 200),
    city: cleanText(v.city, 100),
    country,
    currency: cleanText(v.currency, 3).toUpperCase(),
    notes: typeof v.notes === 'string' ? v.notes.trim().slice(0, 4000) : '',
    bank: null,
    paymentTerms: {},
  };
  if (out.name.length < 2) throw new Error('Type the vendor name');
  if (out.country && !/^[A-Z]{2}$/.test(out.country)) throw new Error('Bad country');
  if (out.vat && saudi && !/^3\d{13}3$/.test(out.vat)) throw new Error('A Saudi VAT number has 15 digits and starts and ends with 3');
  if (out.vat && !saudi && !/^[A-Z0-9]{5,20}$/.test(out.vat)) throw new Error('A VAT number has 5 to 20 letters and digits');
  if (out.cr && saudi && !/^\d{10}$/.test(out.cr)) throw new Error('A Saudi CR number has 10 digits');
  if (out.cr && !saudi && !/^[A-Z0-9]{3,20}$/.test(out.cr)) throw new Error('A registration number has up to 20 letters and digits');
  try {
    out.phone = cleanPhone(v.phone, country);
    out.mobile = cleanPhone(v.mobile, country, { mobileOnly: true });
  } catch (e) {
    throw new Error(PHONE_ERRORS[e.message] || e.message);
  }
  if (out.email && !EMAIL_RE.test(out.email)) throw new Error('The email address doesn\'t look right');
  if (out.currency && !VENDOR_CURRENCIES.includes(out.currency)) throw new Error('Bad currency');
  out.bank = checkBank(v.bank, { country, name: out.name });
  // Payment terms per company ({1: termId | null, 4: …}; a company left out = unchanged).
  if (v.paymentTerms != null) {
    if (typeof v.paymentTerms !== 'object' || Array.isArray(v.paymentTerms)) throw new Error('Bad payment terms');
    for (const [k, t] of Object.entries(v.paymentTerms)) {
      if (!['1', '4'].includes(String(k))) throw new Error('Bad payment terms');
      if (t !== null && !(Number.isInteger(t) && t > 0)) throw new Error('Bad payment terms');
      out.paymentTerms[String(k)] = t;
    }
  }
  return out;
}

const EMAIL_RE = /^[a-z0-9!#$%&'*+/=?^_`{|}~-]+(\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*@[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)*\.[a-z]{2,}$/;

/**
 * res.partner values. [countryId] / [currencyId] = the Odoo ids of the
 * country / currency (null = not set); [bankVals] = res.partner.bank values
 * {acc_number, acc_holder_name, bank_id}, [bankId] = the account to change. On update every field is sent, so a
 * cleared box clears it in Odoo.
 */
function vendorVals(v, { countryId = null, currencyId = null, create = true, bankVals = null, bankId = null } = {}) {
  const vals = {
    name: v.name,
    is_company: v.isCompany,
    vat: v.vat || false,
    company_registry: v.cr || false,
    phone: v.phone || false,
    mobile: v.mobile || false,
    email: v.email || false,
    street: v.street || false,
    city: v.city || false,
    country_id: countryId || false,
    property_purchase_currency_id: currencyId || false,
    comment: v.notes ? textToHtml(v.notes) : false,
  };
  if (create) vals.supplier_rank = 1;
  // Bank account: added (0) or the one WPC added changed (1); never removed.
  if (bankVals) vals.bank_ids = [bankId ? [1, bankId, bankVals] : [0, 0, bankVals]];
  return vals;
}

// Company words left out when names are compared (English + Arabic), like
// the client duplicate check.
const COMPANY_WORDS = new Set([
  'co', 'company', 'est', 'establishment', 'llc', 'ltd', 'limited', 'trading', 'group', 'factory', 'corp', 'corporation', 'inc', 'the', 'for',
  'شركة', 'شركه', 'مؤسسة', 'مؤسسه', 'مصنع', 'للتجارة', 'للتجاره', 'التجارية', 'التجاريه', 'المحدودة', 'المحدوده', 'ذ.م.م', 'ذمم',
]);

/** A name reduced for comparing: case, punctuation, Arabic letter forms, company words. */
function nameKey(name) {
  const folded = String(name || '').toLowerCase()
    .replace(/[\u064B-\u065F\u0670\u0640]/g, '')
    .replace(/[أإآٱ]/g, 'ا').replace(/ة/g, 'ه').replace(/[ىیئ]/g, 'ي').replace(/ؤ/g, 'و')
    .replace(/[^\p{L}\p{N}.]+/gu, ' ');
  return folded.split(' ').map((w) => w.replace(/\.+$/, '')).filter((w) => w && !COMPANY_WORDS.has(w)).join(' ');
}

/**
 * The first existing contact [v] would duplicate, or null. [contacts] =
 * {id, name, vat, cr} of active Odoo contacts found by the server's search
 * (same VAT / CR / similar name); [selfId] = the vendor being edited.
 * Returns {id, name, why: 'vat' | 'cr' | 'name'}.
 */
function findDuplicate(v, contacts, { selfId = null } = {}) {
  const key = nameKey(v.name);
  for (const why of ['vat', 'cr', 'name']) {
    for (const c of contacts) {
      if (c.id === selfId) continue;
      if (why === 'vat' && v.vat && digits(c.vat) === v.vat) return { id: c.id, name: c.name, why };
      if (why === 'cr' && v.cr && digits(c.cr) && digits(c.cr) === digits(v.cr)) return { id: c.id, name: c.name, why };
      if (why === 'name' && key && nameKey(c.name) === key) return { id: c.id, name: c.name, why };
    }
  }
  return null;
}

/** Words to search Odoo with (ilike on the longest word of the name). */
function searchWord(name) {
  const words = nameKey(name).split(' ').filter((w) => w.length >= 2);
  return words.sort((a, b) => b.length - a.length)[0] || cleanText(name, 50);
}

module.exports = { VENDOR_KINDS, VENDOR_CURRENCIES, checkVendor, cleanPhone, ibanValid, saudiBankOf, checkBank, EMAIL_RE, vendorVals, nameKey, findDuplicate, searchWord };
