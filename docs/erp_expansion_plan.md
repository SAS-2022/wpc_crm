# ERP expansion plan: Products, Sales, Purchasing, Accounting → writes → WhatsApp → AI

Drafted 2026-12-13 after the read-only Odoo connection worked. Status: **proposal, waiting for the user's answers (section 11)**. Nothing is built yet.
Related: `docs/odoo_client_sync_plan.md` (two-way client sync; still valid, becomes part of phase 2).

## 0. Principles (apply to every phase)
1. **One pattern everywhere.** Every Odoo document (product, quotation, order, invoice, bill, payment) uses the same list page and the same record page. Once people learn one, they know all of them.
2. **People see only their own work.** A section appears only when the person has a page in it. A sales exec never sees Purchasing; an accountant never sees Visits.
3. **Adding a feature means adding an entry, not a new screen family.** Each new Odoo model is a *spec*: fields, columns, filters, statuses and who may see it. Navigation, the list page, the record page, the sync and the access rules read that spec.
4. **One door to Odoo.** Reads go through the sync engine and writes go through the command queue (phase 2). WhatsApp (phase 3) and AI (phase 4) use those same two doors, so the later phases don't redesign anything.
5. **Developer-only first, then open per role** (as now: everything Odoo stays visible only to the developer account until the user says otherwise).

## 1. What Odoo has today (read 2026-12-13, `tools/odoo/inventory.mjs`)
Odoo 18.0+e, 320 modules, 32 apps. Full output in git-ignored `tools/odoo/out/inventory.md` / `inventory.json` / `fields/*.json`. Counts are for companies 1 + 4 only (company 2 never read).

**Apps in use for the ERP workspaces:** Sales, Purchase, Inventory, Accounting (with follow-ups, reports, assets, loans, bank sync), Landed Costs, Approvals (with purchase requests), Manufacturing, Documents, Sign, WhatsApp, Saudi e-invoicing (`l10n_sa_edi`). Also installed: Point of Sale (0 orders), eCommerce (21 website orders), Expenses (0), HR / Payroll / Time Off / Attendances (the CRM already does HR).

| Area | Records | Last 12 months | Notes |
|---|---|---|---|
| Products | 910 (818 active), 52 categories, 4 price lists (370 rules) | – | no real variants (product = variant); custom: Color Code, Color, Brand, Vendor, Vendor Price, **At Sea**, Forecast, Incoming, Outgoing, Total Stock |
| Stock | 8 warehouses (5 active: Riyadh, Jeddah, Dammam, Saudi Warehouse, Service Center), 913 internal stock lines | – | no lots / serials |
| Transfers | 9,560 (7,801 deliveries done, 508 receipts done, 26 deliveries waiting) | 7,436 | 37,517 stock moves |
| Quotations / orders | 8,411 (7,335 confirmed, 74 quotations open, 1,002 cancelled); 38,932 lines | 6,862 | split ~half / half between the two companies |
| CRM opportunities | 2,936 | 2,635 | last created 2026-10-15 |
| Purchase orders | 443 (402 confirmed, 9 drafts) | 286 | custom "Landed Cost" fields; **157 vendors** |
| Landed costs | 180 (Wood Panels Co) | – | imports; latest 2026-12-10 |
| Purchase requests | Approvals category "Create RFQ's" exists, **0 requests ever** | – | only 2 approval requests in total (business trips) |
| Customer invoices / credit notes | 7,476 posted invoices, 259 posted credit notes | – | |
| Vendor bills | 1,069 posted, 6 drafts | – | |
| Journal entries | 44,576 posted + **5,654 drafts** | – | the drafts look odd: worth asking the accountant |
| Journal items (posted) | 211,051 | 152,021 | too many to copy; aging uses only **1,838 open receivable / payable items** |
| Payments | 7,610 (6,359 received, 1,081 paid out) | 5,821 | |
| Journals | 42 (8 bank, 6 cash) | – | |
| Manufacturing orders | 50 | – | small |
| Odoo users | 21 internal (16 active) | – | the sync bot will take a seat |
| Automation rules | 14 already (sale orders, POs, transfers, journal entries) | – | add the webhook rules next to them carefully |
| Chatter messages | 181,947 | – | not copied |

**WhatsApp in Odoo:** the Odoo WhatsApp app is connected to a Meta account "Wood Panel" (company 1) with 8 approved templates (invoice, payment, sale order, delivery, contact). All 43 messages Odoo ever tried to send **failed**, and there are no WhatsApp chats. So a Meta WhatsApp Business account already exists, but it doesn't work yet. Phase 3 must decide whether WhatsApp lives in Odoo or in the CRM: one phone number delivers its incoming messages to one integration.

**Size of the copy (phase 1):** about 36,000 header records (products, stock, orders, transfers, invoices, bills, payments, POs, landed costs) plus about 80,000 order / invoice lines. The first full read takes ~100–150 Odoo calls (a few minutes); after that only changes are read. Totals and aging come from server-side summaries, not from copying the 211,000 journal items.

## 2. Navigation: workspaces (the main fix for "too complicated")
Today the web side menu is one flat list of about 20 pages. After this change:

**Top level = workspaces** (web side rail; More screen sections on phones):

| Workspace | Contains |
|---|---|
| Home | personal dashboard (as now) |
| Field sales | Clients, Map, Visits, Team plans, Projects, KAM meetings, Catalogs, Transfers, Reports |
| Products | Catalogue, Stock, Price lists |
| Sales | Overview, Quotations, Orders, Deliveries, To invoice, Analytics |
| Purchasing | Overview, Requests, Purchase orders, Receipts, Vendor bills, Vendors, Import / customs files |
| Accounting | Overview, Customer invoices, Payments, Receivables aging, Payables aging, Statements, Vendor bills |
| People | Attendance, Employee map, Live tracking, Route history, Phone status, HR, Users, Vehicles, Documents |
| Messages (phase 3) | WhatsApp inbox |
| Settings | App settings, Page access, Import, Odoo |

- Inside a workspace: a **tab bar** of its pages, plus an **Overview** page with KPI tiles and "needs attention" lists (overdue invoices, quotations about to expire, low stock). The Overview is where each role starts.
- A workspace is shown only when the person may open at least one page in it (Page access).
- **Phones:** bottom tabs stay (up to 4 + More). More is grouped by the same workspaces. Workspace tabs scroll sideways.
- **Global search** (search icon or Ctrl K on the web): one box that finds clients, products, quotation / order / invoice numbers and vendors. ERP users rely on this more than on menus.
- Code: `lib/core/workspaces.dart` = one registry `Workspace {id, icon, label, pages: [AppPage]}`. The side menu, More, bottom-tab options, Page access and global search all read it. The personal side-menu order (`users.menuOrder`) changes to ordering workspaces; pages keep their order inside a workspace.
- This ships **first and alone** (no new data), so people get used to the new layout before the ERP pages arrive.

## 3. One UI kit for every Odoo document
`lib/features/erp/kit/`:
- **`ModelSpec`** (declarative): Odoo model, Firestore collection, fields, list columns (web) / card lines (phone), filters, status → label EN/AR + colour, related links, sensitive fields, access scope.
- **`ErpListPage(spec)`**: search (Arabic folding via `core/search_text.dart`), filter chips (status, period, salesperson, company, region), saved views ("My quotations", "Overdue"), sort, totals row, column picker, Excel export, paging, skeleton loading. Web = table; phones = cards.
- **`ErpRecordPage(spec)`**: header (number, customer / vendor, amount, status bar like Odoo's stages), summary tiles, tabs (Lines · Details · Related · History · Documents), related chips (quotation → order → deliveries → invoices → payments), PDF button (portal link method already used by `odooOrderPdf`), "Open in Odoo" (developer only).
- **Same everywhere:** status colours (draft grey, waiting amber, done green, cancelled / overdue red), money format (SAR, with or without VAT toggle), dates dd/MM/yyyy, EN / AR + RTL.
- The client page's Odoo tabs (Quotations, Orders, Statement) are rebuilt on the kit, filtered to one customer. This proves the kit on screens that already exist.

## 4. Data layer: mirror Odoo into Firestore
Why not read Odoo live per screen: Odoo Online allows about 1 call a second, one at a time. Twenty people opening lists would queue behind each other. Today's per-client cache works for one client but not for company-wide lists.

- **Sync engine** `functions/odooSync/`: a registry of models `{model, domain, fields, collection, toDoc, lines}`.
  - Incremental: `write_date > cursor` every 10 min, plus records marked stale by the Odoo webhook (the `odooWebhook` / `odooRefreshStale` path already built).
  - Nightly id sweep (ids only) marks records archived or deleted in Odoo as `gone: true`. Nothing is ever deleted.
  - One queue (`maxInstances: 1`), cursors in `odoo_sync/state`.
  - Every Odoo call stays in `functions/odoo.js`, so moving to JSON-2 / Odoo 19+ touches one file.
- **Collections** (prefix `erp_`): `erp_products`, `erp_stock` (per product × warehouse), `erp_sale_orders` (+ `lines`), `erp_pickings`, `erp_invoices` (customer + vendor `account.move`), `erp_payments`, `erp_purchase_orders` (once Purchase exists), `erp_partners` (Odoo contacts, linked to clients through `odoo_links`).
- **Every doc carries what the rules and filters need:** `odooId`, `company`, `clientId`, `ownerId` (the client's salesperson), `ownerTeam` (owner + their KAM), `nameKey`, `writeDate`, `syncedAt`.
- **Totals and aging are computed on the server** into summary docs (`erp_summary/*`, `erp_aging/{partner}`), the same way Sales analytics works now. Lists are paged (50 at a time), so Firestore reads stay low.
- **Sensitive fields go in separate docs** (e.g. `erp_product_costs/{id}`), because Firestore rules can't hide single fields.
- The existing `odoo_clients` cache and `odoo_sync/analytics` keep working; they move onto the mirror later, not as a prerequisite.
- The Products CSV import (`/import/products`) is replaced by the sync once Products is live.

## 5. Access: scopes per workspace
- Each workspace has a scope per role: **none / own / team / all**, plus a **sensitive** switch (cost, margin, vendor prices).
- Stored in `settings/erpAccess`, edited on the existing Page access screen (a scope dropdown next to each page chip).
- Firestore rules enforce it: own = `ownerId == me`, team = `ownerTeam array-contains me`, all = role check, sensitive = separate collection.
- Proposed defaults (to confirm, section 11):

| Role | Products | Sales | Purchasing | Accounting |
|---|---|---|---|---|
| Sales exec | all, no cost | own | – | own customers' invoices + balance |
| KAM | all, no cost | team | – | team's customers |
| Sales manager / GM | all + cost | all | all | all |
| Accounting | all + cost | all (read) | vendor bills | all |
| Procurement | all + cost + stock | – | all | vendor bills |
| Logistics manager | stock | deliveries | receipts | – |

## 6. Phase 1 contents (read-only)
- **Products:** catalogue with variants (grouped by decor, as the current Products page), sale price + price lists, cost (sensitive), on hand / reserved / forecast per warehouse, incoming / outgoing moves, product page with sales history and top customers, low-stock list.
- **Sales:**
  - Overview: KPIs, open quotations, expiring quotations, orders waiting to deliver / invoice.
  - Quotations, Orders, Deliveries (`stock.picking` outgoing), To invoice.
  - Analytics: the current `/odoo/analytics` moves here.
  - A salesperson sees "My …" by default.
- **Purchasing:** Purchase orders (with receipt and bill status), Receipts, Vendor bills, Vendors (what we buy from each, open bills), Landed costs / imports (shipments, costs added to stock), stock "At Sea". Purchase requests: Odoo's Approvals "Create RFQ's" exists but has never been used (see question 1).
- **Accounting:**
  - Overview: receivable, payable, overdue, bank / cash balances.
  - Customer invoices, Credit notes, Payments.
  - Receivables aging (0–30 / 31–60 / 61–90 / 90+, by customer and salesperson), Payables aging.
  - Customer statements (reuses `statement_pdf.dart`), Vendor bills.
  - Collections list: overdue customers by salesperson.
- **Links into the field work:**
  - The client page Odoo tile becomes "Sales & account" for permitted roles.
  - Check-in shows the client's overdue amount.
  - "Collect payment" can be added as a visit checklist item from the collections list.

## 7. Phase 2: writes (designed now, so phase 1 needs no rework)
- **Command queue** `odoo_commands/{id}` {target test|live, model, op create|write|call, method (e.g. `action_confirm`), recordId, values, baseWriteDate, byId, at, status queued|running|done|failed|conflict|needsApproval, error, result, idempotencyKey}.
  - One function runs the queue one command at a time. It checks the person's permission again on the server and checks a whitelist `WRITE_ALLOWED` {model: {ops, fields, methods}} in `odoo.js`.
  - If the record changed in Odoo since it was opened (`write_date`), the command stops as a conflict and the person sees what changed.
  - After success the record is read again into the mirror. Everything is logged in `odoo_sync_log`.
- **UI:** an Edit mode on the same record page, with forms built from the spec. While a change is on its way the page shows "Sending to Odoo…"; a failed change shows the error with Retry.
- **Safety:**
  - Separate settings + secrets for **test** and **live** (`odoo_sync/config.target`). Everything is tested first on the duplicate test database.
  - A limited **bot user** (no delete right) replaces the admin key.
  - App users map to Odoo users (`odooUserId`), so records show the real salesperson.
  - A switch per feature (`settings/erpWrites.{feature}`) and a dry-run mode on live.
- **Rollout order:** client sync (existing plan) → quotations (create / edit / send) → confirm order → purchase requests / POs → register payments (accounting last; most sensitive). Each feature gets a test checklist on the test database before its switch turns on.
- **Optional in-app approvals** (e.g. a discount above X % needs the sales manager) use the same queue status `needsApproval`.
- **Built 2026-12-15 — quotations on the TEST database (web):** queue `odoo_commands` (kinds quote.create / quote.update / quote.confirm / quote.cancel / quote.draft, target `test` only) run by `odooCommandCreated` (one at a time; `functions/odooQuotes.js` checks lines and who may quote, `odooWriter` in `odoo.js` refuses the live database by URL and by `database.uuid`). Result read back into `erp_test_sale_orders` / `erp_test_sale_lines`. Pages under Sales → "Test quotations". Checked end to end on 2026-12-15 (S12762: create, edit, stale edit refused as a conflict, confirm, cancel; a driver refused). Not yet: send by email, PDF, live database, the bot user, per-feature switches.

## 8. Phase 3: WhatsApp
- **WhatsApp Business Platform (Cloud API)** through the company's Meta Business account.
  - Each salesperson's number is registered on the company's WhatsApp Business Account. Personal WhatsApp numbers can't be connected.
  - A number on the WhatsApp Business app can keep using the app alongside the API through Meta's "coexistence" onboarding. Check availability for Saudi numbers when we start.
  - Otherwise the number moves to the API and the salesperson chats from the CRM.
  - Odoo already has a WhatsApp app linked to a Meta account "Wood Panel", but every message it sent failed (section 1). Decide whether the CRM or Odoo owns WhatsApp: one number's incoming messages go to one integration.
- **Server:**
  - Webhook `waWebhook` (signature checked) → `wa_conversations/{id}` {clientId matched by phone (client phones / contacts, same digit rule as client search), ownerUid, lastAt, unread} + `messages`.
  - Callable `waSend`: free text inside the 24-hour customer-service window; Meta-approved templates outside it (quotation follow-up, payment reminder, visit confirmation).
  - Media: the quotation PDF from `odooOrderPdf`.
- **UI:** a Messages workspace (inbox per salesperson; whether supervisors read the team's chats is a decision), a WhatsApp tab on the client page, and actions "Send quotation" and "Follow up in n days" (adds a plan item).
- **Costs and privacy:** Meta charges per template message (business-initiated). Message storage + retention must be added to privacy.html, plus customer consent.
- **Needed:** Meta Business verification, a WhatsApp Business Account, the numbers, and approved templates.

## 9. Phase 4: AI (Claude)
- **Server only:** Cloud Functions with the official `@anthropic-ai/sdk` (Node, like the rest of `functions/`). The key is in Secret Manager. Default model Claude Opus 5.5; a cheaper model only where measurements show quality holds (e.g. summarising many chats).
- **Tools = the same two doors:**
  - Read tools query the mirror *with the asking person's scope*, so the AI never sees more than that person.
  - Write tools only create `odoo_commands` with status `needsApproval`. The AI proposes; a person confirms.
- **Uses:** client brief before a visit; daily "who to follow up and why"; draft WhatsApp replies / follow-ups; questions on sales ("which decors dropped in the Eastern region"); visit-note and chat summaries; collections priorities; EN / AR.
- **UI:** one Assistant panel reachable from every page (side sheet on the web, button on phones), which knows the page it was opened from; plus suggestion cards on Home.
- **Controls:** `ai_log` (who, what, tokens); a monthly limit per person; management approval for sending customer data to the API; privacy.html; a small test set of real questions before rollout.

## 10. Phase 1 build order
Each step ships on its own (web deploy), with unit tests for specs / logic, node tests for sync mappers and rules tests for access.
1. **Facts:** read installed modules, record counts and `fields_get` for product / stock / sale / account / (purchase), using the read-only tool (`tools/odoo/explore.mjs`). Settle the open questions.
2. **Workspaces navigation** + registry + global search (existing pages only). DONE 2026-12-13, deployed to the web.
3. **UI kit**; move the client page's Odoo tabs onto it. DONE 2026-12-13, deployed to the web (saved views wait for the mirror, step 4).
4. **Sync engine + Products** workspace (replaces the CSV import). DONE 2026-12-13 (web, developer only): `functions/odooSync/` engine + products mirror every 15 min in the day; Products import has "Update from Odoo" (the file import stays as a fallback). Low-stock thresholds not set (no rule in Odoo yet); "At sea" is 0 on every product, left out.
5. **Sales** workspace (quotations, orders, deliveries; analytics moves in). DONE 2026-12-14 (web, developer only): orders + deliveries mirror (`functions/odooSync/sales.js`), overview, lists, order / delivery pages. "My …" per salesperson waits for the app user ↔ Odoo user link.
6. **Accounting** workspace (invoices, payments, aging, statements, collections). — DONE 2026-12-14 (statements stay on the client page).
7. **Purchasing** (POs, receipts, vendor bills, landed costs; requests per question 1). — DONE 2026-12-14 (web, developer only): purchase orders, receipts, vendor bills, landed costs mirror (`functions/odooSync/purchase.js`), overview with payables aging, vendors, files attached in Odoo downloadable on tap. Purchase requests wait for phase 2.
8. **Access scopes** on Page access; open the workspaces to roles one at a time. — BUILT 2026-12-15 as a per-person page instead (Settings → ERP access, `/erp/access`): a level per area for each person (none / own / team / all, costs switch), role defaults as a starting point; own / team from WPC ownership (`ownerIds` / `teamIds` on the mirror docs), enforced by the Firestore rules and the callables.

## 11. Decisions (user, 2026-12-13)
1. **Purchase requests:** for now the CRM only reads from Odoo. Approval and making a purchase order from the CRM come later (phase 2).
2. **"Custom documents"** = the import / customs files behind the landed costs: show them per shipment / PO.
3. **Cost and vendor prices (sensitive):** only procurement, the GM and the sales manager. Not accounting, not the sales team.
4. **Web only** for the ERP workspaces (Products / Sales / Purchasing / Accounting); phones keep the field app.
5. **Both companies** (Wood Panels Co, WPC Service Center) everywhere, with a company filter.
6. **WhatsApp lives in the CRM** (not Odoo's WhatsApp app).
7. **AI:** OK to send customer and sales data to the Claude API; no budget limit given.
8. **Draft journal entries (5,654):** unknown. Show them in Accounting as information; don't act on them.
