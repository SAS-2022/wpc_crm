// CRM client → Odoo customer (res.partner) on the TEST database (2026-12-18,
// user: "proceed with that on the testing before we proceed to live").
// Plan: docs/odoo_client_sync_plan.md (latest edit wins, never a duplicate —
// a match links instead of creating, an uncertain match waits, salesperson
// from the owner's odooUserId, no deletes, tags not synced).
// Pure: the values sent, which CRM edits matter, and the match in Odoo.

const { compactName } = require('./duplicates');
const { odooKeys, clientKeys, partnerScope, STEPS } = require('./odooMatch');

const str = (v) => (typeof v === 'string' ? v.trim() : '');
const digits = (v) => String(v || '').replace(/\D/g, '');
const num = (v) => (typeof v === 'number' && Number.isFinite(v) ? v : null);
const EMAIL_RE = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$/;

/** CRM client fields → the Odoo fields they fill. */
const FIELD_MAP = {
  name: ['name'],
  clientType: ['is_company'],
  vat: ['vat'],
  companyId: ['company_registry', 'l10n_sa_additional_identification_scheme', 'l10n_sa_additional_identification_number'],
  phone: ['phone'],
  mobile: ['mobile'],
  email: ['email'],
  street: ['street'],
  address: ['street'],
  city: ['city', 'state_id'],
  lat: ['partner_latitude', 'partner_longitude', 'x_studio_google_pin'],
  lng: ['partner_latitude', 'partner_longitude', 'x_studio_google_pin'],
  googlePin: ['x_studio_google_pin'],
  contactPerson: ['x_studio_contact_person'],
  assignedTo: ['user_id'],
};
const CLIENT_FIELDS = Object.keys(FIELD_MAP);

// Saudi cities → Odoo state codes (res.country.state of SA; read by code).
const CITY_STATES = {
  RUH: ['riyadh', 'الرياض', 'رياض'],
  JED: ['jeddah', 'jedda', 'jiddah', 'جده'],
  DMM: ['dammam', 'الدمام', 'دمام'],
  ALK: ['khobar', 'alkhobar', 'الخبر', 'خبر'],
  MAK: ['makkah', 'mecca', 'makkah almukarramah', 'مكه', 'مكه المكرمه'],
  MED: ['madinah', 'medina', 'almadinah', 'المدينه', 'المدينه المنوره'],
  TIF: ['taif', 'الطائف', 'طائف'],
  TUU: ['tabuk', 'تبوك'],
  AHB: ['abha', 'ابها'],
  GIZ: ['jizan', 'jazan', 'جازان', 'جيزان'],
  BUR: ['buraydah', 'buraidah', 'بريده'],
  ELQ: ['qassim', 'gassim', 'القصيم'],
  HAS: ['hail', 'حائل'],
  JUB: ['jubail', 'الجبيل', 'جبيل'],
  HOF: ['hofuf', 'الهفوف'],
  ALH: ['alhasa', 'ahsa', 'alahsa', 'الاحساء', 'احساء'],
  KMX: ['khamismushait', 'khamismushayt', 'خميس مشيط'],
  NJN: ['najran', 'نجران'],
  YNB: ['yanbu', 'ينبع'],
  QTF: ['qatif', 'القطيف'],
  DHA: ['dhahran', 'الظهران'],
  AKH: ['kharj', 'alkharj', 'الخرج'],
  HBT: ['hafaralbatin', 'حفر الباطن'],
  UZH: ['unayzah', 'unaizah', 'عنيزه'],
};

const fold = (s) => str(s).toLowerCase()
  .replace(/[أإآٱ]/g, 'ا').replace(/ة/g, 'ه').replace(/[ىی]/g, 'ي')
  .replace(/[\u064B-\u065F\u0640]/g, '')
  .replace(/[^a-z\u0600-\u06FF]/g, '');
const CITY_INDEX = new Map();
for (const [code, names] of Object.entries(CITY_STATES)) {
  for (const n of names) {
    const k = fold(n);
    CITY_INDEX.set(k, code);
    if (k.startsWith('al') && k.length > 4) CITY_INDEX.set(k.slice(2), code);
    if (k.startsWith('ال') && k.length > 4) CITY_INDEX.set(k.slice(2), code);
  }
}

/** Odoo state code of a Saudi city name (EN / AR), or null. */
function stateCodeOf(city) {
  const k = fold(city);
  if (!k) return null;
  return CITY_INDEX.get(k) || CITY_INDEX.get(k.replace(/^al/, '')) || CITY_INDEX.get(k.replace(/^ال/, '')) || null;
}

function pinOf(c) {
  const pin = str(c.googlePin);
  if (pin) return pin;
  const lat = num(c.lat);
  const lng = num(c.lng);
  return lat != null && lng != null ? `https://maps.google.com/?q=${lat},${lng}` : '';
}

/**
 * The res.partner values for [client]. {vals, skipped: [{field, reason}]}.
 * Values the CRM has but Odoo would refuse (a VAT that isn't 15 digits 3…3,
 * a bad email) are left out and named in skipped, never sent half-right.
 * Empty CRM values become false (only sent on an edit that cleared them).
 */
function partnerVals(client, { stateIds = {}, countryId = null, salespersonId = null, create = false } = {}) {
  const c = client || {};
  const skipped = [];
  const name = str(c.name);
  if (!name) throw new Error('The client has no name');
  const company = c.clientType !== 'individual';
  const vals = { name, is_company: company };

  const vatRaw = str(c.vat);
  const vat = digits(vatRaw);
  if (/^3\d{13}3$/.test(vat)) vals.vat = vat;
  else if (vatRaw) skipped.push({ field: 'vat', reason: 'VAT must be 15 digits starting and ending with 3' });
  else vals.vat = false;

  const crRaw = str(c.companyId);
  const cr = digits(crRaw);
  if (/^\d{10}$/.test(cr)) {
    vals.company_registry = cr;
    vals.l10n_sa_additional_identification_scheme = 'CRN';
    vals.l10n_sa_additional_identification_number = cr;
  } else if (crRaw) {
    skipped.push({ field: 'companyId', reason: 'CR number must be 10 digits' });
  } else {
    vals.company_registry = false;
  }

  vals.phone = str(c.phone) || false;
  vals.mobile = str(c.mobile) || false;
  const email = str(c.email);
  if (!email) vals.email = false;
  else if (EMAIL_RE.test(email)) vals.email = email;
  else skipped.push({ field: 'email', reason: 'Not a valid email' });

  vals.street = str(c.street) || str(c.address) || false;
  vals.city = str(c.city) || false;
  const code = stateCodeOf(c.city);
  if (code && Number.isInteger(stateIds[code])) vals.state_id = stateIds[code];
  if (Number.isInteger(countryId)) vals.country_id = countryId;

  const lat = num(c.lat);
  const lng = num(c.lng);
  if (lat != null && lng != null) {
    vals.partner_latitude = lat;
    vals.partner_longitude = lng;
  }
  vals.x_studio_google_pin = pinOf(c) || false;
  vals.x_studio_contact_person = str(c.contactPerson) || false;
  // An owner without an Odoo user leaves Odoo's salesperson as it is.
  if (Number.isInteger(salespersonId)) vals.user_id = salespersonId;

  if (create) {
    vals.customer_rank = 1;
    for (const [k, v] of Object.entries(vals)) if (v === false && k !== 'is_company') delete vals[k];
  }
  return { vals, skipped };
}

const same = (a, b) => JSON.stringify(a ?? null) === JSON.stringify(b ?? null);

/** CRM fields that changed between two client docs (only those synced). */
function changedClientFields(before, after) {
  const b = before || {};
  const a = after || {};
  return CLIENT_FIELDS.filter((f) => !same(b[f], a[f]));
}

/** The Odoo fields filled by the changed CRM fields. */
function odooFieldsOf(clientFields) {
  return [...new Set(clientFields.flatMap((f) => FIELD_MAP[f] || []))];
}

/** Only [fields] of [vals] (an edit sends what was changed, clearing too). */
function pick(vals, fields) {
  const out = {};
  for (const f of fields) if (f in vals) out[f] = vals[f];
  return out;
}

/** Odoo's current value in the shape we send (many2one → id, empty → false). */
function odooValue(v) {
  if (Array.isArray(v)) return v[0];
  if (v === '' || v == null) return false;
  return v;
}

/**
 * A manual push to a linked contact: only the CRM values that are set and
 * differ from Odoo's (never wipes what Odoo has with a CRM blank).
 */
function differingVals(vals, partner) {
  const out = {};
  for (const [k, v] of Object.entries(vals)) {
    if (v === false || k === 'customer_rank') continue;
    const cur = odooValue(partner[k]);
    if (typeof v === 'number' && typeof cur === 'number' && Math.abs(v - cur) < 1e-6) continue;
    if (!same(v, cur)) out[k] = v;
  }
  return out;
}

/**
 * Finds [client] among Odoo contacts: Name → VAT → CR → Phone like the match
 * report (one hit decides, several narrow, none skips). Contacts already
 * linked to another CRM client ([takenBy] partnerId → clientId) don't count
 * but are reported. {status: matched|several|none, partnerId?, candidates, via, taken}
 */
/** Odoo contacts prepared once for many findPartner calls. */
function partnerIndex(partners) {
  const pool0 = partners.filter((p) => partnerScope(p) === 'included');
  return { pool0, pkeys: new Map(pool0.map((p) => [p.id, odooKeys(p)])) };
}

function findPartner(client, partners, takenBy = new Map()) {
  const keys = clientKeys(client);
  const { pool0, pkeys } = Array.isArray(partners) ? partnerIndex(partners) : partners;
  let pool = null;
  const via = [];
  for (const s of STEPS) {
    if (!keys[s].length) continue;
    const from = pool || pool0;
    const found = from.filter((p) => pkeys.get(p.id)[s].some((v) => keys[s].includes(v)));
    if (!found.length) continue;
    via.push(s);
    pool = found;
    if (found.length === 1) break;
  }
  const all = pool || [];
  const taken = all.filter((p) => takenBy.has(p.id) && takenBy.get(p.id) !== client.id)
    .map((p) => ({ id: p.id, name: p.name, clientId: takenBy.get(p.id) }));
  const free = all.filter((p) => !(takenBy.has(p.id) && takenBy.get(p.id) !== client.id));
  const candidates = free.map((p) => ({ id: p.id, name: p.name }));
  if (free.length === 1 && all.length === 1) return { status: 'matched', partnerId: free[0].id, candidates, via, taken };
  if (!all.length) return { status: 'none', candidates, via, taken };
  // Several, or the only match belongs to another client: a person decides.
  return { status: 'several', candidates, via, taken };
}

/**
 * The nightly check (2026-12-18, user: every night, which clients are on Odoo
 * and add those that aren't). For every CRM client, in order:
 * - test link whose contact still exists → onOdoo;
 * - test link whose contact is gone → treated as not linked (gone);
 * - live link (odoo_links, same ids on the test copy) with exactly one id
 *   there → linkLive; several → several;
 * - match among the copy's contacts: one → linkMatch, several / taken →
 *   several, none → create; no name → noName.
 * Links made here count as taken for the clients after them.
 * [testLinks] clientId → {partnerId, state}; [liveLinks] clientId → [ids];
 * [testIds] Set of contact ids that exist on the copy; [index] partnerIndex.
 */
function planClients({ clients, testLinks = new Map(), liveLinks = new Map(), testIds = new Set(), index }) {
  const out = { onOdoo: [], gone: [], linkLive: [], linkMatch: [], several: [], create: [], noName: [] };
  const takenBy = new Map();
  for (const [cid, ids] of liveLinks) for (const id of ids) if (testIds.has(id) && !takenBy.has(id)) takenBy.set(id, cid);
  for (const [cid, l] of testLinks) if (Number.isInteger(l.partnerId) && testIds.has(l.partnerId)) takenBy.set(l.partnerId, cid);
  for (const c of clients) {
    const t = testLinks.get(c.id);
    if (t && Number.isInteger(t.partnerId)) {
      if (testIds.has(t.partnerId)) { out.onOdoo.push({ clientId: c.id, partnerId: t.partnerId }); continue; }
      out.gone.push({ clientId: c.id, partnerId: t.partnerId });
    }
    if (!compactName(str(c.name))) { out.noName.push({ clientId: c.id }); continue; }
    const live = (liveLinks.get(c.id) || []).filter((id) => testIds.has(id));
    if (live.length === 1) {
      out.linkLive.push({ clientId: c.id, partnerId: live[0] });
      takenBy.set(live[0], c.id);
      continue;
    }
    if (live.length > 1) {
      out.several.push({ clientId: c.id, candidates: live.map((id) => ({ id, name: '' })), taken: [], via: ['live'] });
      continue;
    }
    const m = findPartner(c, index, takenBy);
    if (m.status === 'matched') {
      out.linkMatch.push({ clientId: c.id, partnerId: m.partnerId, via: m.via });
      takenBy.set(m.partnerId, c.id);
    } else if (m.status === 'several') {
      out.several.push({ clientId: c.id, candidates: m.candidates, taken: m.taken, via: m.via });
    } else {
      out.create.push({ clientId: c.id });
    }
  }
  return out;
}

/** Name compare for "the linked contact has another name" notes. */
const sameName = (a, b) => compactName(str(a)) === compactName(str(b));

module.exports = {
  CLIENT_FIELDS, FIELD_MAP, CITY_STATES, stateCodeOf, partnerVals, changedClientFields, odooFieldsOf, pick,
  differingVals, findPartner, partnerIndex, planClients, sameName, odooValue,
};
