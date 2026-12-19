import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Change log (2026-12-19, user: "in Odoo every change in sales, purchase,
// client is logged and we need the same here … if we use a bot user we need
// to see the changes happening in the app"). Entries are written by Cloud
// Functions only (functions/changeLog.js) into a `log` subcollection of the
// record: `clients/{id}/log`, `erp_test_sale_orders/{id}/log`,
// `erp_test_purchase_orders/{id}/log`, `erp_test_vendor_bills/{id}/log`,
// `erp_test_receipts/{id}/log`, `erp_test_vendors/{id}/log`,
// `erp_meta/reorderTest/log`. Shown in `ChangeLogPane`.

/// One field change: [field] key (see [changeFieldLabel]), the line it is on
/// (product) for order / receipt lines, old and new value as text.
class ChangeLogChange {
  const ChangeLogChange({required this.field, this.line = '', this.from = '', this.to = ''});

  factory ChangeLogChange.fromMap(Map<String, dynamic> m) => ChangeLogChange(
        field: '${m['f'] ?? ''}',
        line: '${m['line'] ?? ''}',
        from: '${m['from'] ?? ''}',
        to: '${m['to'] ?? ''}',
      );

  final String field, line, from, to;
}

class ChangeLogEntry {
  const ChangeLogEntry({
    required this.id,
    this.at,
    this.byId,
    this.byName = '',
    this.action = '',
    this.status = 'done',
    this.error = '',
    this.note = '',
    this.via = '',
    this.target = '',
    this.changes = const [],
  });

  factory ChangeLogEntry.fromDoc(String id, Map<String, dynamic> d) => ChangeLogEntry(
        id: id,
        at: (d['at'] as Timestamp?)?.toDate(),
        byId: d['byId'] as String?,
        byName: '${d['byName'] ?? ''}',
        action: '${d['action'] ?? ''}',
        status: '${d['status'] ?? 'done'}',
        error: '${d['error'] ?? ''}',
        note: '${d['note'] ?? ''}',
        via: '${d['via'] ?? ''}',
        target: '${d['target'] ?? ''}',
        changes: [
          for (final c in (d['changes'] as List?) ?? const [])
            if (c is Map) ChangeLogChange.fromMap(Map<String, dynamic>.from(c)),
        ],
      );

  final String id;

  /// Null while the server time isn't back yet (just written).
  final DateTime? at;

  /// Null = made by WPC itself (nightly check, sync) or an older app build.
  final String? byId;
  final String byName, action, status, error, note, via, target;
  final List<ChangeLogChange> changes;

  bool get failed => status == 'failed';
  bool get conflict => status == 'conflict';
  bool get onTestDatabase => target == 'test';
}

/// The newest 200 entries of the log at [path] (a record path, e.g.
/// `clients/abc`), newest first.
final changeLogProvider = StreamProvider.autoDispose.family<List<ChangeLogEntry>, String>((ref, path) {
  return FirebaseFirestore.instance
      .collection('$path/log')
      .orderBy('at', descending: true)
      .limit(200)
      .snapshots()
      .map((s) => [for (final d in s.docs) ChangeLogEntry.fromDoc(d.id, d.data())]);
});

// Labels of actions and fields, English / Arabic. A table rather than ARB
// keys: the keys come from the server (changeLog.js) and grow with it; an
// unknown key is shown as it is.
const _actions = <String, (String, String)>{
  'created': ('Created', 'تم الإنشاء'),
  'edited': ('Edited', 'تم التعديل'),
  'confirmed': ('Confirmed', 'تم التأكيد'),
  'cancelled': ('Cancelled', 'تم الإلغاء'),
  'draft': ('Set back to draft', 'أعيد إلى مسودة'),
  'posted': ('Confirmed', 'تم التأكيد'),
  'received': ('Goods received', 'تم استلام البضاعة'),
  'returned': ('Returned to the vendor', 'تم الإرجاع إلى المورد'),
  'files': ('Files added', 'أضيفت ملفات'),
  'minmax': ('Min / max written', 'تم تعديل الحد الأدنى / الأعلى'),
  'imported': ('Imported', 'تم الاستيراد'),
  'transferred': ('Moved to another salesperson', 'نُقل إلى مندوب آخر'),
  'merged': ('Merged', 'تم الدمج'),
  'odooCreated': ('Added to Odoo', 'أضيف إلى أودو'),
  'odooLinked': ('Linked to its Odoo contact', 'رُبط بجهة الاتصال في أودو'),
  'odooSent': ('Sent to Odoo', 'أرسل إلى أودو'),
  'validated': ('Validated', 'تم الاعتماد'),
  'paid': ('Payment made', 'تم الدفع'),
};

const _fields = <String, (String, String)>{
  // Orders, bills, receipts, vendors.
  'name': ('Number / name', 'الرقم / الاسم'),
  'state': ('Status', 'الحالة'),
  'customer': ('Customer', 'العميل'),
  'customerRef': ('Customer reference', 'مرجع العميل'),
  'validity': ('Valid until', 'صالح حتى'),
  'salesperson': ('Salesperson', 'المندوب'),
  'company': ('Company', 'الشركة'),
  'templateName': ('Terms template', 'قالب الشروط'),
  'terms': ('Terms', 'الشروط'),
  'untaxed': ('Untaxed amount', 'المبلغ قبل الضريبة'),
  'tax': ('Tax', 'الضريبة'),
  'total': ('Total', 'الإجمالي'),
  'invoiceStatus': ('Invoice status', 'حالة الفوترة'),
  'deliveryStatus': ('Delivery status', 'حالة التسليم'),
  'vendor': ('Vendor', 'المورد'),
  'vendorRef': ('Vendor reference', 'مرجع المورد'),
  'planned': ('Expected arrival', 'موعد الوصول'),
  'deliverTo': ('Deliver to', 'التسليم إلى'),
  'currency': ('Currency', 'العملة'),
  'paymentTerm': ('Payment terms', 'شروط الدفع'),
  'receiptStatus': ('Receipt status', 'حالة الاستلام'),
  'fileCount': ('Files', 'الملفات'),
  'paymentState': ('Payment', 'الدفع'),
  'ref': ('Vendor invoice number', 'رقم فاتورة المورد'),
  'day': ('Bill date', 'تاريخ الفاتورة'),
  'due': ('Due date', 'تاريخ الاستحقاق'),
  'reversedName': ('Credit note of', 'إشعار دائن لـ'),
  'reversedOf': ('Credit note of', 'إشعار دائن لـ'),
  'residual': ('Amount due', 'المبلغ المستحق'),
  'scheduled': ('Scheduled', 'الموعد'),
  'doneAt': ('Done on', 'تم في'),
  'qty': ('Quantity', 'الكمية'),
  'returnReason': ('Return reason', 'سبب الإرجاع'),
  'returnNote': ('Return details', 'تفاصيل الإرجاع'),
  'isCompany': ('Company', 'شركة'),
  'vat': ('VAT number', 'الرقم الضريبي'),
  'cr': ('CR number', 'السجل التجاري'),
  'phone': ('Phone', 'الهاتف'),
  'mobile': ('Mobile', 'الجوال'),
  'email': ('Email', 'البريد الإلكتروني'),
  'street': ('Street', 'الشارع'),
  'city': ('City', 'المدينة'),
  'country': ('Country', 'الدولة'),
  'notes': ('Notes', 'ملاحظات'),
  'active': ('Active', 'نشط'),
  'bank.account': ('Bank account', 'الحساب البنكي'),
  'bank.holder': ('Account holder', 'صاحب الحساب'),
  'bank.bankName': ('Bank', 'البنك'),
  'bank.bic': ('SWIFT', 'سويفت'),
  'paymentTerms.1.name': ('Payment terms (Wood Panels)', 'شروط الدفع (وود بانلز)'),
  'paymentTerms.4.name': ('Payment terms (Service Center)', 'شروط الدفع (مركز الخدمة)'),
  // Landed costs and vendor payments.
  'description': ('Description', 'الوصف'),
  'amount': ('Amount', 'المبلغ'),
  'receiptNames': ('Transfers', 'عمليات الاستلام'),
  'poNames': ('Purchase orders', 'أوامر الشراء'),
  'billName': ('Bill', 'الفاتورة'),
  'journal': ('Paid from', 'الدفع من'),
  'memo': ('Memo', 'البيان'),
  'billNames': ('Bills paid', 'الفواتير المدفوعة'),
  // Lines.
  'lineAdded': ('Line added', 'أضيف سطر'),
  'lineRemoved': ('Line removed', 'حذف سطر'),
  'line.qty': ('Quantity', 'الكمية'),
  'line.priceUnit': ('Unit price', 'سعر الوحدة'),
  'line.discount': ('Discount %', 'الخصم %'),
  'line.subtotal': ('Subtotal', 'المجموع'),
  'line.description': ('Description', 'الوصف'),
  'line.delivered': ('Delivered', 'تم التسليم'),
  'line.invoiced': ('Invoiced', 'تمت الفوترة'),
  'line.received': ('Received', 'تم الاستلام'),
  'line.billed': ('Billed', 'تمت الفوترة'),
  'line.planned': ('Expected arrival', 'موعد الوصول'),
  'line.demand': ('Ordered', 'المطلوب'),
  'line.done': ('Received', 'تم الاستلام'),
  'line.returned': ('Returned', 'تم الإرجاع'),
  'line.state': ('Status', 'الحالة'),
  'line.amount': ('Amount', 'المبلغ'),
  'line.split': ('Split by', 'التوزيع حسب'),
  'minmax': ('Min / max', 'الحد الأدنى / الأعلى'),
  // Clients.
  'client.name': ('Name', 'الاسم'),
  'client.legalName': ('Legal name', 'الاسم القانوني'),
  'client.aliases': ('Other names', 'أسماء أخرى'),
  'client.clientType': ('Company / individual', 'شركة / فرد'),
  'client.companyId': ('CR number', 'السجل التجاري'),
  'client.vat': ('VAT number', 'الرقم الضريبي'),
  'client.category': ('Category', 'الفئة'),
  'client.tagIds': ('Type (tags)', 'النوع (الوسوم)'),
  'client.contactPerson': ('Contact person', 'الشخص المسؤول'),
  'client.phone': ('Phone', 'الهاتف'),
  'client.mobile': ('Mobile', 'الجوال'),
  'client.email': ('Email', 'البريد الإلكتروني'),
  'client.address': ('Address', 'العنوان'),
  'client.street': ('Street', 'الشارع'),
  'client.city': ('City', 'المدينة'),
  'client.state': ('Region', 'المنطقة'),
  'client.country': ('Country', 'الدولة'),
  'client.notes': ('Notes', 'ملاحظات'),
  'client.googlePin': ('Google pin', 'رابط الخريطة'),
  'client.location': ('Main location', 'الموقع الرئيسي'),
  'client.mainLocationType': ('Main location label', 'نوع الموقع الرئيسي'),
  'client.mainLocationName': ('Main location name', 'اسم الموقع الرئيسي'),
  'client.extraLocations': ('Other locations', 'مواقع أخرى'),
  'client.contacts': ('Contacts', 'جهات الاتصال'),
  'client.assignedTo': ('Salesperson', 'المندوب'),
  'client.hidden': ('Hidden', 'مخفي'),
  'client.status': ('Client status', 'حالة العميل'),
  'client.statusRequest': ('Status request', 'طلب تغيير الحالة'),
  'client.parentId': ('Main company', 'الشركة الرئيسية'),
  'client.visitorIds': ('Also visited by', 'يزوره أيضاً'),
  'client.receivable': ('Receivable', 'المستحق لنا'),
  'client.payable': ('Payable', 'المستحق علينا'),
  'client.currency': ('Currency', 'العملة'),
  'client.notDuplicates': ('Not duplicates of', 'ليس مكرراً لـ'),
  'client.given': ('Catalog / stand given', 'تسليم كتالوج / ستاند'),
};

String _pick((String, String) p, String lang) => lang == 'ar' ? p.$2 : p.$1;

/// The action words of an entry ("Confirmed", "Goods received" …).
String changeActionLabel(String action, String lang) {
  final p = _actions[action];
  return p == null ? action : _pick(p, lang);
}

/// The label of a changed field; Odoo fields sent from a client keep
/// Odoo's technical name after "Odoo: ".
String changeFieldLabel(String field, String lang) {
  final p = _fields[field];
  if (p != null) return _pick(p, lang);
  if (field.startsWith('odoo.')) return 'Odoo: ${field.substring(5)}';
  return field;
}
