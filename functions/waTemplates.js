'use strict';
/**
 * WhatsApp message templates of WPC (2026-12-21, user: quotations, invoices,
 * statements and marketing news, each in English and Arabic). Meta keeps
 * templates per WhatsApp account (WABA): the same four are created in every
 * connected account and approved by Meta. A template is needed only to write
 * after the customer's 24-hour window closed; inside it the same text goes out
 * as a normal (free) message with the file.
 */

const FOOTER = 'Wood Panels Co';

/**
 * key → definition. text {en, ar} uses {{1}}… ; params = what each number is
 * (in order); header = the file sent on top (DOCUMENT = the PDF, IMAGE = a photo).
 */
const TEMPLATES = {
  quotation: {
    name: 'wpc_quotation', category: 'UTILITY', header: 'DOCUMENT', params: ['customer', 'number', 'validUntil'],
    text: {
      en: 'Hello {{1}},\n\nPlease find attached our quotation {{2}}, valid until {{3}}.\n\nIf you have any questions, simply reply to this message.',
      ar: 'مرحبًا {{1}}،\n\nمرفق عرض السعر رقم {{2}}، وهو صالح حتى {{3}}.\n\nإذا كان لديك أي استفسار، يمكنك الرد على هذه الرسالة.',
    },
    examples: { en: ['Ahmed', 'S12761', '31/12/2026'], ar: ['أحمد', 'S12761', '31/12/2026'] },
  },
  invoice: {
    name: 'wpc_invoice', category: 'UTILITY', header: 'DOCUMENT', params: ['customer', 'number', 'date', 'amount'],
    text: {
      en: 'Hello {{1}},\n\nPlease find attached invoice {{2}} dated {{3}}, amount {{4}}.\n\nThank you for your business. If you have any questions, simply reply to this message.',
      ar: 'مرحبًا {{1}}،\n\nمرفق الفاتورة رقم {{2}} بتاريخ {{3}}، بمبلغ {{4}}.\n\nشكرًا لتعاملكم معنا. إذا كان لديك أي استفسار، يمكنك الرد على هذه الرسالة.',
    },
    examples: { en: ['Ahmed', 'INV/2026/01234', '21/12/2026', '11,500.00 SAR'], ar: ['أحمد', 'INV/2026/01234', '21/12/2026', '11,500.00 ر.س'] },
  },
  statement: {
    name: 'wpc_statement', category: 'UTILITY', header: 'DOCUMENT', params: ['customer', 'date', 'balance'],
    text: {
      en: 'Hello {{1}},\n\nPlease find attached your account statement as of {{2}}. Balance due: {{3}}.\n\nIf you have any questions, simply reply to this message.',
      ar: 'مرحبًا {{1}}،\n\nمرفق كشف حسابكم حتى تاريخ {{2}}. الرصيد المستحق: {{3}}.\n\nإذا كان لديك أي استفسار، يمكنك الرد على هذه الرسالة.',
    },
    examples: { en: ['Ahmed', '21/12/2026', '25,300.00 SAR'], ar: ['أحمد', '21/12/2026', '25,300.00 ر.س'] },
  },
  news: {
    name: 'wpc_news', category: 'MARKETING', header: 'IMAGE', params: ['customer', 'message'],
    text: {
      en: 'Hello {{1}},\n\n{{2}}\n\nThank you for choosing Wood Panels Co.',
      ar: 'مرحبًا {{1}}،\n\n{{2}}\n\nشكرًا لاختياركم Wood Panels Co.',
    },
    examples: {
      en: ['Ahmed', 'Our new Starwood decors have arrived in all our showrooms. Visit us to see the full collection.'],
      ar: ['أحمد', 'وصلت ديكورات Starwood الجديدة إلى جميع معارضنا. تفضلوا بزيارتنا للاطلاع على المجموعة كاملة.'],
    },
    // Meta wants a way out of marketing: the reply button's payload marks the chat.
    stopButton: { en: 'Stop updates', ar: 'إيقاف التحديثات' },
  },
};

const LANGS = ['en', 'ar'];
const STOP_PAYLOAD = 'wpc_stop';

/** "wpc_quotation:en" — how statuses are keyed. */
const statusKey = (name, lang) => `${name}:${lang}`;

/** The Graph body that creates one template (one language) in a WABA. */
function createBody(def, lang, headerHandle) {
  const components = [
    { type: 'HEADER', format: def.header, example: { header_handle: [headerHandle] } },
    { type: 'BODY', text: def.text[lang], example: { body_text: [def.examples[lang]] } },
    { type: 'FOOTER', text: FOOTER },
  ];
  if (def.stopButton) components.push({ type: 'BUTTONS', buttons: [{ type: 'QUICK_REPLY', text: def.stopButton[lang] }] });
  return { name: def.name, language: lang, category: def.category, components };
}

/**
 * A value for a template variable: WhatsApp refuses new lines, tabs and more
 * than 4 spaces in a row inside them.
 */
function cleanParam(v, max = 900) {
  return String(v ?? '').replace(/[\r\n\t]+/g, ' ').replace(/ {4,}/g, '   ').trim().slice(0, max);
}

/** The message text with the values put in (what the customer reads). */
function fillText(def, lang, params) {
  return def.text[lang].replace(/\{\{(\d+)\}\}/g, (_, n) => cleanParam(params[Number(n) - 1]));
}

/** Problems with the values ([] = fine). */
function paramProblems(def, params) {
  const out = [];
  if (!Array.isArray(params) || params.length !== def.params.length) out.push(`needs ${def.params.length} values`);
  else params.forEach((p, i) => { if (!cleanParam(p)) out.push(`${def.params[i]} is empty`); });
  return out;
}

/** Template message body (window closed). [media] = {id, filename}. */
function templateBody(def, lang, to, params, media) {
  const header = def.header === 'DOCUMENT'
    ? { type: 'document', document: { id: media.id, filename: media.filename || 'document.pdf' } }
    : { type: 'image', image: { id: media.id } };
  const components = [
    { type: 'header', parameters: [header] },
    { type: 'body', parameters: params.map((p) => ({ type: 'text', text: cleanParam(p) })) },
  ];
  if (def.stopButton) {
    components.push({ type: 'button', sub_type: 'quick_reply', index: '0', parameters: [{ type: 'payload', payload: STOP_PAYLOAD }] });
  }
  return {
    messaging_product: 'whatsapp', recipient_type: 'individual', to, type: 'template',
    template: { name: def.name, language: { code: lang }, components },
  };
}

/** Normal message (window open): the file with the same text as caption. */
function freeBody(def, lang, to, params, media) {
  const caption = fillText(def, lang, params).slice(0, 1024);
  return def.header === 'DOCUMENT'
    ? { messaging_product: 'whatsapp', recipient_type: 'individual', to, type: 'document', document: { id: media.id, filename: media.filename || 'document.pdf', caption } }
    : { messaging_product: 'whatsapp', recipient_type: 'individual', to, type: 'image', image: { id: media.id, caption } };
}

/** Our templates' statuses from GET /{waba}/message_templates. */
function statusesOf(list) {
  const names = new Set(Object.values(TEMPLATES).map((d) => d.name));
  const out = {};
  for (const t of list || []) {
    if (!names.has(t.name)) continue;
    out[statusKey(t.name, t.language)] = {
      id: String(t.id || ''), status: String(t.status || ''), category: t.category || null,
      reason: t.rejected_reason && t.rejected_reason !== 'NONE' ? t.rejected_reason : null,
    };
  }
  return out;
}

/** Which definition × language pairs a WABA still lacks. */
function missing(statuses) {
  const out = [];
  for (const [key, def] of Object.entries(TEMPLATES)) {
    for (const lang of LANGS) if (!statuses[statusKey(def.name, lang)]) out.push({ key, lang });
  }
  return out;
}

/**
 * A customer's phone as WhatsApp wants it (digits with country code), or ''.
 * Saudi numbers written 05…, 5…, 9665…, +966 5… or 009665… all become 9665….
 */
function waIdFromPhone(s) {
  let d = String(s ?? '').replace(/[٠-٩]/g, (c) => String(c.charCodeAt(0) - 0x660)).trim();
  const plus = d.startsWith('+');
  d = d.replace(/\D/g, '');
  if (d.startsWith('00')) return d.length >= 10 ? d.slice(2) : '';
  if (/^05\d{8}$/.test(d)) return `966${d.slice(1)}`;
  if (/^5\d{8}$/.test(d)) return `966${d}`;
  if (/^9665\d{8}$/.test(d)) return d;
  if (plus && d.length >= 8 && d.length <= 15) return d;
  if (/^0\d{8}$/.test(d)) return ''; // Saudi landline: no WhatsApp
  return d.length >= 11 && d.length <= 15 ? d : '';
}

/** A reply that asks to stop marketing: the button, or the word itself. */
function isStopReply(m) {
  if (m.dir !== 'in') return false;
  if (m.buttonPayload === STOP_PAYLOAD) return true;
  const t = String(m.text || '').trim().toLowerCase();
  return ['stop', 'stop updates', 'إيقاف', 'ايقاف', 'إيقاف التحديثات', 'ايقاف التحديثات'].includes(t);
}

/** A tiny valid one-page PDF: the example file Meta wants when a document template is created. */
function samplePdf() {
  const text = 'BT /F1 18 Tf 72 720 Td (Wood Panels Co - sample document) Tj ET';
  const objs = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>',
    `<< /Length ${text.length} >>\nstream\n${text}\nendstream`,
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
  ];
  let pdf = '%PDF-1.4\n';
  const offsets = [];
  objs.forEach((o, i) => { offsets.push(pdf.length); pdf += `${i + 1} 0 obj\n${o}\nendobj\n`; });
  const xref = pdf.length;
  pdf += `xref\n0 ${objs.length + 1}\n0000000000 65535 f \n`;
  for (const o of offsets) pdf += `${String(o).padStart(10, '0')} 00000 n \n`;
  pdf += `trailer\n<< /Size ${objs.length + 1} /Root 1 0 R >>\nstartxref\n${xref}\n%%EOF\n`;
  return Buffer.from(pdf, 'latin1');
}

module.exports = {
  TEMPLATES, LANGS, FOOTER, STOP_PAYLOAD, statusKey, createBody, cleanParam, fillText, paramProblems,
  templateBody, freeBody, statusesOf, missing, waIdFromPhone, isStopReply, samplePdf,
};
