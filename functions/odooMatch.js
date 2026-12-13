// Matching Odoo contacts (res.partner) to CRM clients (user rules
// 2026-12-13): by Name, then Tax ID (VAT), then CR number, then phone.
// A step that finds one client decides. A step that finds several narrows
// the candidates and the next steps choose among them. A step that finds
// nothing (or the contact has no value for it) is skipped. Still several at
// the end = "several possible"; nothing at all = not matched.
// Names compare like the duplicate check: case, spaces, punctuation, Arabic
// letter forms and company words (Co, Est, شركة …) ignored; CRM aliases count.

const { compactName, phoneKey } = require('./duplicates');
const { IGNORED_COMPANY_IDS } = require('./odoo');

const STEPS = ['name', 'vat', 'cr', 'phone'];
const digits = (s) => String(s || '').replace(/\D/g, '');
const idKey = (v, min) => { const d = digits(v); return d.length >= min ? d : ''; };
const m2o = (v) => (Array.isArray(v) ? { id: v[0], name: v[1] } : null);
const str = (v) => (typeof v === 'string' ? v.trim() : '');

const clean = (arr) => [...new Set(arr.filter(Boolean))];

function odooKeys(p) {
  const crs = [p.company_registry];
  if (p.l10n_sa_additional_identification_scheme === 'CRN') crs.push(p.l10n_sa_additional_identification_number);
  return {
    name: clean([compactName(str(p.name))]),
    vat: clean([idKey(p.vat, 8)]),
    cr: clean(crs.map((c) => idKey(c, 7))),
    phone: clean([phoneKey(p.phone), phoneKey(p.mobile)]),
  };
}

function clientKeys(c) {
  const contacts = Array.isArray(c.contacts) ? c.contacts : [];
  const aliases = Array.isArray(c.aliases) ? c.aliases : [];
  return {
    name: clean([c.name, ...aliases].map((n) => compactName(str(n)))),
    vat: clean([idKey(c.vat, 8)]),
    cr: clean([idKey(c.companyId, 7)]),
    phone: clean([c.phone, c.mobile, ...contacts.flatMap((x) => [x && x.phone, x && x.mobile])].map(phoneKey)),
  };
}

/** Which Odoo contacts take part, and why the others don't. */
function partnerScope(p) {
  if (p.active === false) return 'archived';
  const company = m2o(p.company_id);
  if (company && IGNORED_COMPANY_IDS.includes(company.id)) return 'oldCompany';
  if (m2o(p.parent_id)) return 'childContact';
  if (!compactName(str(p.name))) return 'noName';
  return 'included';
}

function buildIndex(clients) {
  const index = Object.fromEntries(STEPS.map((s) => [s, new Map()]));
  const keys = new Map();
  for (const c of clients) {
    const k = clientKeys(c);
    keys.set(c.id, k);
    for (const s of STEPS) {
      for (const v of k[s]) {
        if (!index[s].has(v)) index[s].set(v, new Set());
        index[s].get(v).add(c.id);
      }
    }
  }
  return { index, keys };
}

/** {status: matched|several|none, clientId?, candidates?, via: [steps used]} */
function matchPartner(keys, index) {
  let pool = null;
  const via = [];
  for (const s of STEPS) {
    if (!keys[s].length) continue;
    const hits = new Set();
    for (const v of keys[s]) for (const id of index[s].get(v) || []) hits.add(id);
    const found = pool ? new Set([...pool].filter((id) => hits.has(id))) : hits;
    if (!found.size) continue;
    via.push(s);
    if (found.size === 1) return { status: 'matched', clientId: [...found][0], via };
    pool = found;
  }
  return pool ? { status: 'several', candidates: [...pool], via } : { status: 'none', via };
}

/** Steps where both sides have a value and none agree (e.g. same name, other VAT). */
function differences(a, b) {
  return ['vat', 'cr'].filter((s) => a[s].length && b[s].length && !a[s].some((v) => b[s].includes(v)));
}

function matchReport(partners, clients) {
  const { index, keys } = buildIndex(clients);
  const byId = new Map(clients.map((c) => [c.id, c]));
  const skipped = { archived: 0, oldCompany: 0, childContact: 0, noName: 0 };
  const matched = [];
  const several = [];
  const unmatchedOdoo = [];
  const viaCount = Object.fromEntries(STEPS.map((s) => [s, 0]));
  const matchedBy = new Map(); // clientId → odoo ids

  const odooRow = (p) => ({
    odooId: p.id,
    name: str(p.name),
    vat: str(p.vat),
    cr: str(p.company_registry) || (p.l10n_sa_additional_identification_scheme === 'CRN' ? str(p.l10n_sa_additional_identification_number) : ''),
    phone: str(p.phone) || str(p.mobile),
    salesperson: (m2o(p.user_id) || {}).name || '',
    company: (m2o(p.company_id) || {}).name || '',
    customer: (p.customer_rank || 0) > 0,
  });
  const clientRow = (id) => {
    const c = byId.get(id) || {};
    return { clientId: id, name: str(c.name) };
  };

  for (const p of partners) {
    const scope = partnerScope(p);
    if (scope !== 'included') { skipped[scope]++; continue; }
    const k = odooKeys(p);
    const m = matchPartner(k, index);
    if (m.status === 'matched') {
      viaCount[m.via[m.via.length - 1]]++;
      if (!matchedBy.has(m.clientId)) matchedBy.set(m.clientId, []);
      matchedBy.get(m.clientId).push(p.id);
      matched.push({ ...odooRow(p), clientId: m.clientId, clientName: str((byId.get(m.clientId) || {}).name),
        via: m.via, differs: differences(k, keys.get(m.clientId)) });
    } else if (m.status === 'several') {
      several.push({ ...odooRow(p), via: m.via, candidates: m.candidates.slice(0, 10).map(clientRow), candidateCount: m.candidates.length });
    } else {
      unmatchedOdoo.push(odooRow(p));
    }
  }
  // Several Odoo contacts on one CRM client (e.g. same-VAT rows merged by the import).
  for (const r of matched) r.sharedWith = matchedBy.get(r.clientId).length - 1;

  const unmatchedCrm = clients
    .filter((c) => !matchedBy.has(c.id))
    .map((c) => ({
      clientId: c.id, name: str(c.name), vat: str(c.vat), cr: str(c.companyId),
      phone: str(c.phone) || str(c.mobile), source: str(c.source), assignedTo: str(c.assignedTo),
      hidden: c.hidden === true,
    }));

  const included = matched.length + several.length + unmatchedOdoo.length;
  return {
    odoo: {
      total: partners.length,
      included,
      skipped,
      matched: matched.length,
      matchedVia: viaCount,
      matchedWithDifferences: matched.filter((r) => r.differs.length).length,
      several: several.length,
      unmatched: unmatchedOdoo.length,
      unmatchedCustomers: unmatchedOdoo.filter((r) => r.customer).length,
    },
    crm: {
      total: clients.length,
      matched: matchedBy.size,
      matchedBySeveral: [...matchedBy.values()].filter((v) => v.length > 1).length,
      unmatched: unmatchedCrm.length,
    },
    rows: { matched, several, unmatchedOdoo, unmatchedCrm },
  };
}

const PARTNER_FIELDS = [
  'id', 'name', 'active', 'is_company', 'parent_id', 'company_id', 'user_id', 'customer_rank',
  'vat', 'company_registry', 'l10n_sa_additional_identification_scheme',
  'l10n_sa_additional_identification_number', 'phone', 'mobile',
];

module.exports = { matchReport, matchPartner, odooKeys, clientKeys, partnerScope, buildIndex, PARTNER_FIELDS, STEPS };
