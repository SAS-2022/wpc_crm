#!/usr/bin/env node
// READ-ONLY: match Odoo contacts to CRM clients on this Mac, with the same
// code as the odooMatchReport Cloud Function (functions/odooMatch.js).
//   node tools/odoo/match.cjs
// Odoo credentials: ~/.config/wpc-crm/odoo.env. Firestore: Google application
// default credentials (gcloud auth application-default login). Only reads.
// Output: tools/odoo/out/match_report.json (git-ignored).

const { readFileSync, writeFileSync, mkdirSync } = require('node:fs');
const { homedir } = require('node:os');
const { join } = require('node:path');
const fn = join(__dirname, '..', '..', 'functions');
const admin = require(join(fn, 'node_modules', 'firebase-admin'));
const { odooClient } = require(join(fn, 'odoo.js'));
const { matchReport, PARTNER_FIELDS } = require(join(fn, 'odooMatch.js'));

const env = {};
for (const line of readFileSync(join(homedir(), '.config', 'wpc-crm', 'odoo.env'), 'utf8').split('\n')) {
  const m = line.match(/^\s*([A-Z_]+)\s*=\s*(.*?)\s*$/);
  if (m) env[m[1]] = m[2];
}

(async () => {
  const odoo = odooClient({ login: env.ODOO_LOGIN, apiKey: env.ODOO_API_KEY });
  const partners = await odoo.searchReadAll('res.partner', [], PARTNER_FIELDS, { context: { active_test: false } });
  admin.initializeApp({ projectId: 'wpc-crm-a9247' });
  const snap = await admin.firestore().collection('clients')
    .select('name', 'aliases', 'vat', 'companyId', 'phone', 'mobile', 'contacts', 'source', 'assignedTo', 'hidden')
    .get();
  const clients = snap.docs.map((d) => ({ id: d.id, ...d.data() }));
  const r = matchReport(partners, clients);
  mkdirSync(join(__dirname, 'out'), { recursive: true });
  writeFileSync(join(__dirname, 'out', 'match_report.json'), JSON.stringify(r, null, 2));
  console.log(JSON.stringify({ odoo: r.odoo, crm: r.crm }, null, 2));
})().catch((e) => { console.error(e.message); process.exit(1); });
