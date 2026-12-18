import '../../../l10n/app_localizations.dart';
import '../../odoo/odoo_client_data.dart';
import '../../odoo/odoo_specs.dart';
import '../kit/erp_spec.dart';

// Sales workspace (ERP plan step 5, 2026-12-14; web, developer only for now):
// quotations, orders and deliveries from the Odoo mirror (`erp_sale_orders`,
// `erp_deliveries`, synced every 15 minutes in the day by
// functions/odooSync/sales.js). Pure: models, list specs, overview numbers
// (tested in test/erp_sales_test.dart).

Map<String, Object?> _map(Object? v) => v is Map ? v.map((k, v) => MapEntry('$k', v)) : const {};
double _num(Object? v) => v is num ? v.toDouble() : 0;
String _str(Object? v) => v is String ? v : '';

/// One move of a delivery (product, demand, done).
class ErpDeliveryMove {
  ErpDeliveryMove(Map<String, Object?> m)
      : id = (m['id'] as num?)?.toInt(),
        productId = (m['productId'] as num?)?.toInt(),
        product = _str(m['product']),
        ref = _str(m['ref']),
        decorCode = _str(m['decorCode']),
        description = _str(m['description']),
        demand = _num(m['demand']),
        done = _num(m['done']),
        returned = _num(m['returned']),
        uom = _str(m['uom']),
        state = _str(m['state']);

  /// Odoo stock.move id (receiving writes the received quantity on it).
  final int? id;
  final int? productId;
  final String product, ref, decorCode, description, uom, state;
  final double demand, done;

  /// Test receipts: how much of a received line went back to the vendor.
  final double returned;

  String get name => product.isNotEmpty ? product : description;
}

/// An outgoing transfer (delivery order or shop / PoS order) of Odoo.
class ErpDelivery {
  ErpDelivery(Map<String, Object?> m)
      : _raw = m,
        id = (m['id'] as num?)?.toInt() ?? 0,
        testOrderId = (m['testOrderId'] as num?)?.toInt(),
        name = _str(m['name']),
        state = _str(m['state']),
        scheduled = odooDate(_str(m['scheduled'])),
        deadline = odooDate(_str(m['deadline'])),
        doneAt = odooDate(_str(m['doneAt'])),
        origin = _str(m['origin']),
        saleId = (m['saleId'] as num?)?.toInt(),
        saleName = _str(m['saleName']),
        purchaseId = (m['purchaseId'] as num?)?.toInt(),
        purchaseName = _str(m['purchaseName']),
        warehouse = _str(m['warehouse']),
        type = _str(m['type']),
        pos = m['pos'] == true,
        location = _str(m['location']),
        company = _str(m['company']),
        companyId = (m['companyId'] as num?)?.toInt(),
        contact = _str(m['contact']),
        customer = _str(m['customer']),
        clientId = m['clientId'] is String ? m['clientId'] as String : null,
        carrier = _str(m['carrier']),
        tracking = _str(m['tracking']),
        responsible = _str(m['responsible']),
        backorderOf = _str(m['backorderOf']),
        urgent = m['urgent'] == true,
        pin = _str(m['pin']),
        moveCount = (m['moveCount'] as num?)?.toInt() ?? 0,
        qty = _num(m['qty']),
        products = _str(m['products']),
        gone = m['gone'] == true,
        writeDate = _str(m['writeDate']).isEmpty ? null : _str(m['writeDate']),
        moves = [for (final r in (m['moves'] as List? ?? const [])) ErpDeliveryMove(_map(r))];

  final int id;
  final String name, state, origin, saleName, purchaseName, warehouse, type, location, company, contact, customer;
  final String carrier, tracking, responsible, backorderOf, pin, products;
  final DateTime? scheduled, deadline, doneAt;
  final int? saleId, companyId;

  /// Receipts (incoming transfers, Purchasing) only.
  final int? purchaseId;
  final String? clientId;
  final bool pos, urgent, gone;
  final int moveCount;
  final double qty;
  final List<ErpDeliveryMove> moves;

  /// Odoo's write_date (receiving refuses when it moved meanwhile).
  final String? writeDate;

  bool get isDone => state == 'done';
  bool get isCancelled => state == 'cancel';
  bool get isOpen => !isDone && !isCancelled;
  bool get isReady => state == 'assigned';
  bool get isWaiting => state == 'confirmed' || state == 'waiting';

  /// The day it went out, else the day it is planned for.
  DateTime? get day => doneAt ?? scheduled;

  /// Not done and planned before today.
  bool lateOn(DateTime today) {
    final s = scheduled;
    return isOpen && s != null && s.isBefore(DateTime(today.year, today.month, today.day));
  }

  final Map<String, Object?> _raw;

  /// The WPC quotation it belongs to (test copy only: erp_test_*).
  final int? testOrderId;

  ErpDelivery withMoves(List<Object?> rows) => ErpDelivery({..._raw, 'moves': rows});

  /// Test receipts (2026-12-17): a return to the vendor, of which receipt,
  /// why ('damaged' | 'wrongItem' | 'extra' | 'quality' | 'other') and notes.
  bool get isReturn => _raw['isReturn'] == true;
  String get returnOf => _str(_raw['returnOf']);
  int? get returnOfId => (_raw['returnOfId'] as num?)?.toInt();
  String get returnReason => _str(_raw['returnReason']);
  String get returnNote => _str(_raw['returnNote']);

  /// Photos / files of a test receipt or return (delivery note, damage;
  /// 2026-12-17), raw maps — `ReceiptPhoto` in purchase/erp_receive.dart.
  List<Object?> get photoData => _raw['photos'] is List ? _raw['photos'] as List : const [];
}

String deliveryStateLabel(AppLocalizations l10n, String s) => switch (s) {
      'draft' => l10n.erpDeliveryDraft,
      'waiting' || 'confirmed' => l10n.erpDeliveryWaiting,
      'assigned' => l10n.erpDeliveryReady,
      'done' => l10n.erpDeliveryDone,
      'cancel' => l10n.odooStateCancelled,
      _ => s,
    };

List<ErpStatus> deliveryStatuses(AppLocalizations l10n, ErpDelivery d, DateTime today) => [
      ErpStatus(
        deliveryStateLabel(l10n, d.state),
        switch (d.state) {
          'done' => ErpTone.done,
          'cancel' => ErpTone.danger,
          'assigned' => ErpTone.info,
          'draft' => ErpTone.neutral,
          _ => ErpTone.waiting,
        },
      ),
      if (d.lateOn(today)) ErpStatus(l10n.erpLate, ErpTone.danger),
      if (d.urgent && d.isOpen) ErpStatus(l10n.erpUrgent, ErpTone.danger),
      if (d.pos) ErpStatus(l10n.erpShopSale, ErpTone.neutral),
    ];

/// Status sort order: quotation, sent, order (waiting delivery, then
/// waiting invoice, then done), cancelled.
int orderStatusRank(OdooOrder o) => switch (o.state) {
      'draft' => 0,
      'sent' => 1,
      'sale' => o.waitingDelivery ? 2 : (o.invoiceStatus == 'to invoice' ? 3 : 4),
      'cancel' => 5,
      _ => 6,
    };

/// Status sort order: draft, waiting, ready, delivered, cancelled.
int deliveryStatusRank(ErpDelivery d) => switch (d.state) {
      'draft' => 0,
      'waiting' || 'confirmed' => 1,
      'assigned' => 2,
      'done' => 3,
      'cancel' => 4,
      _ => 5,
    };

/// Which Sales list.
enum SalesList { quotations, orders }

String _orderSearch(OdooOrder o) =>
    [o.name, o.customerRef, o.customer, o.contact, o.salesperson, o.products].join(' ');

ErpFacet<OdooOrder> _salespersonFacet(AppLocalizations l10n) => ErpFacet<OdooOrder>(
      id: 'salesperson',
      label: l10n.erpColSalesperson,
      values: (o) => [o.salesperson.isEmpty ? '—' : o.salesperson],
    );

ErpFacet<OdooOrder> _companyFacet(AppLocalizations l10n) => ErpFacet<OdooOrder>(
      id: 'company',
      label: l10n.odooCompany,
      values: (o) => [if (o.company.isNotEmpty) o.company],
    );

/// Quotations (draft / sent) or orders (confirmed / cancelled) of every
/// customer, for the Sales workspace.
ErpListSpec<OdooOrder> salesOrderSpec(
  AppLocalizations l10n,
  SalesList list, {
  required DateTime today,
  required String Function(double v, String currency) money,
  required String Function(DateTime? d) day,
  int? mine,
}) {
  final quotations = list == SalesList.quotations;
  final start = DateTime(today.year, today.month, today.day);
  bool expiringSoon(OdooOrder o) =>
      o.validity != null && !o.validity!.isBefore(start) && o.validity!.isBefore(start.add(const Duration(days: 8)));
  bool expired(OdooOrder o) => o.validity != null && o.validity!.isBefore(start);
  return ErpListSpec<OdooOrder>(
    id: quotations ? 'erp_quotations' : 'erp_orders',
    model: 'sale.order',
    collection: 'erp_sale_orders',
    searchHint: l10n.erpSearchSales,
    search: _orderSearch,
    dateOf: (o) => o.date,
    defaultSort: const ErpSort('date'),
    emptyText: quotations ? l10n.odooNoQuotations : l10n.odooNoOrders,
    title: (o) => o.name,
    amount: (o) => money(o.total, o.currency),
    cardLines: (o) => [
      o.customer.isEmpty ? o.contact : o.customer,
      [day(o.date), o.salesperson, o.company].where((x) => x.isNotEmpty).join(' · '),
    ],
    statuses: (o) => [
      ...orderStatuses(l10n, o, day: (d) => day(d)),
      if (quotations && expired(o)) ErpStatus(l10n.erpExpired, ErpTone.danger),
    ],
    facets: [_salespersonFacet(l10n), _companyFacet(l10n)],
    columns: [
      ErpColumn(id: 'number', label: l10n.erpColNumber, value: (o) => o.name, width: 120, bold: true),
      ErpColumn(id: 'date', label: l10n.odooColDate, value: (o) => o.date, kind: ErpKind.date, width: 105),
      if (quotations)
        ErpColumn(
          id: 'validity',
          label: l10n.erpColValidUntil,
          value: (o) => o.validity,
          kind: ErpKind.date,
          width: 105,
          tone: (o) => expired(o) ? ErpTone.danger : (expiringSoon(o) ? ErpTone.waiting : null),
        ),
      ErpColumn(
        id: 'customer',
        label: l10n.erpColCustomer,
        value: (o) => o.customer.isEmpty ? o.contact : o.customer,
        secondary: (o) => o.contact != o.customer ? o.contact : '',
      ),
      ErpColumn(id: 'salesperson', label: l10n.erpColSalesperson, value: (o) => o.salesperson, width: 170),
      ErpColumn(id: 'company', label: l10n.odooCompany, value: (o) => o.company, hidden: true),
      ErpColumn(id: 'customerRef', label: l10n.erpColCustomerRef, value: (o) => o.customerRef, hidden: true, sortable: false),
      ErpColumn(id: 'status', label: l10n.erpColStatus, value: orderStatusRank, kind: ErpKind.status, width: 230),
      if (!quotations)
        ErpColumn(id: 'toDeliver', label: l10n.erpColToDeliver, value: (o) => o.toDeliver > 0 ? o.toDeliver : null, kind: ErpKind.money, width: 130, total: true, hidden: true),
      ErpColumn(id: 'untaxed', label: l10n.odooUntaxed, value: (o) => o.untaxed, kind: ErpKind.money, width: 130, total: true, hidden: true),
      ErpColumn(id: 'total', label: l10n.odooTotal, value: (o) => o.total, kind: ErpKind.money, width: 130, total: true, bold: true),
    ],
    filters: [
      if (mine != null) ErpFilter(id: 'mine', label: l10n.erpMineCount, test: (o) => o.salespersonId == mine),
      if (quotations) ...[
        ErpFilter(id: 'sent', label: l10n.erpSentCount, test: (o) => o.state == 'sent'),
        ErpFilter(id: 'expiring', label: l10n.erpExpiringCount, test: expiringSoon),
        ErpFilter(id: 'expired', label: l10n.erpExpiredCount, test: expired),
        ErpFilter(id: 'empty', label: l10n.odooShowEmptyQuotations, test: (o) => o.isEmpty, kind: ErpFilterKind.include),
      ] else ...[
        ErpFilter(id: 'toDeliver', label: l10n.erpWaitingDeliveryCount, test: (o) => o.waitingDelivery),
        ErpFilter(id: 'toInvoice', label: l10n.odooToInvoiceCount, test: (o) => o.toInvoice),
        ErpFilter(id: 'cancelled', label: l10n.odooShowCancelled, test: (o) => o.isCancelled, kind: ErpFilterKind.include),
      ],
    ],
  );
}

/// Outgoing deliveries (and shop sales) of every customer.
ErpListSpec<ErpDelivery> deliverySpec(
  AppLocalizations l10n, {
  required DateTime today,
  required String Function(double v) qty,
  required String Function(DateTime? d) day,
}) =>
    ErpListSpec<ErpDelivery>(
      id: 'erp_deliveries',
      model: 'stock.picking',
      collection: 'erp_deliveries',
      searchHint: l10n.erpSearchDeliveries,
      search: (d) => [d.name, d.origin, d.customer, d.contact, d.warehouse, d.carrier, d.tracking, d.products].join(' '),
      dateOf: (d) => d.day,
      defaultSort: const ErpSort('day'),
      emptyText: l10n.erpNoDeliveries,
      title: (d) => d.name,
      amount: (d) => qty(d.qty),
      cardLines: (d) => [
        d.customer.isEmpty ? d.contact : d.customer,
        [day(d.day), d.origin, d.warehouse].where((x) => x.isNotEmpty).join(' · '),
      ],
      statuses: (d) => deliveryStatuses(l10n, d, today),
      facets: [
        ErpFacet<ErpDelivery>(id: 'warehouse', label: l10n.erpWarehouse, values: (d) => [if (d.warehouse.isNotEmpty) d.warehouse]),
        ErpFacet<ErpDelivery>(id: 'company', label: l10n.odooCompany, values: (d) => [if (d.company.isNotEmpty) d.company]),
      ],
      columns: [
        ErpColumn(id: 'number', label: l10n.erpColNumber, value: (d) => d.name, width: 150, bold: true, secondary: (d) => d.origin),
        ErpColumn(
          id: 'day',
          label: l10n.erpColDeliveryDate,
          value: (d) => d.day,
          kind: ErpKind.date,
          width: 110,
          tone: (d) => d.lateOn(today) ? ErpTone.danger : null,
        ),
        ErpColumn(
          id: 'customer',
          label: l10n.erpColCustomer,
          value: (d) => d.customer.isEmpty ? d.contact : d.customer,
          secondary: (d) => d.contact != d.customer ? d.contact : '',
        ),
        ErpColumn(id: 'warehouse', label: l10n.erpWarehouse, value: (d) => d.warehouse, width: 150),
        ErpColumn(id: 'company', label: l10n.odooCompany, value: (d) => d.company, hidden: true),
        ErpColumn(id: 'carrier', label: l10n.erpColCarrier, value: (d) => d.carrier, hidden: true),
        ErpColumn(id: 'status', label: l10n.erpColStatus, value: deliveryStatusRank, kind: ErpKind.status, width: 200),
        ErpColumn(id: 'qty', label: l10n.odooColQty, value: (d) => d.qty, kind: ErpKind.qty, width: 100, total: true),
      ],
      filters: [
        ErpFilter(id: 'open', label: l10n.erpToDoCount, test: (d) => d.isOpen),
        ErpFilter(id: 'ready', label: l10n.erpReadyCount, test: (d) => d.isReady),
        ErpFilter(id: 'waiting', label: l10n.erpWaitingCount, test: (d) => d.isWaiting),
        ErpFilter(id: 'late', label: l10n.erpLateCount, test: (d) => d.lateOn(today)),
        ErpFilter(id: 'shop', label: l10n.erpShopSalesCount, test: (d) => d.pos, kind: ErpFilterKind.include),
        ErpFilter(id: 'cancelled', label: l10n.odooShowCancelled, test: (d) => d.isCancelled, kind: ErpFilterKind.include),
      ],
    );

/// Moves of one delivery (record page table).
List<ErpColumn<ErpDeliveryMove>> deliveryMoveColumns(AppLocalizations l10n, ErpDelivery d) => [
      ErpColumn(
        id: 'item',
        label: l10n.odooColItem,
        value: (m) => m.name,
        secondary: (m) => [m.ref, m.decorCode].where((x) => x.isNotEmpty).join(' · '),
      ),
      ErpColumn(id: 'demand', label: l10n.erpColDemand, value: (m) => m.demand, kind: ErpKind.qty, width: 120, total: true, secondary: (m) => m.uom),
      ErpColumn(
        id: 'done',
        label: d.isDone ? l10n.odooDelivered : l10n.erpColReserved,
        value: (m) => m.done,
        kind: ErpKind.qty,
        width: 120,
        total: true,
        tone: (m) => d.isDone && m.done < m.demand ? ErpTone.waiting : null,
      ),
    ];

/// The Sales overview numbers for a company (null = both).
class SalesOverview {
  SalesOverview({
    required this.quotedCount,
    required this.quotedValue,
    required this.orderedCount,
    required this.orderedValue,
    required this.openQuotations,
    required this.expiring,
    required this.waitingDelivery,
    required this.toInvoice,
    required this.lateDeliveries,
    required this.readyDeliveries,
  });

  /// Quotations made this month (any outcome, empty ones left out), untaxed.
  final int quotedCount;
  final double quotedValue;

  /// Orders confirmed this month (by order date), untaxed.
  final int orderedCount;
  final double orderedValue;

  /// Open quotations of the last 365 days, biggest first.
  final List<OdooOrder> openQuotations;

  /// Open quotations whose validity ends in the next 7 days (soonest first).
  final List<OdooOrder> expiring;

  /// Confirmed orders not fully delivered, oldest first.
  final List<OdooOrder> waitingDelivery;

  /// Confirmed orders with something to invoice, biggest first.
  final List<OdooOrder> toInvoice;

  /// Deliveries not done and planned before today, oldest first.
  final List<ErpDelivery> lateDeliveries;

  /// Deliveries ready to go (stock reserved), soonest first.
  final List<ErpDelivery> readyDeliveries;

  double get toDeliverValue => waitingDelivery.fold(0.0, (s, o) => s + o.toDeliver);
  double get toInvoiceValue => toInvoice.fold(0.0, (s, o) => s + o.toInvoiceAmount);
  double get openQuotationValue => openQuotations.fold(0.0, (s, o) => s + o.untaxed);
}

SalesOverview salesOverview(List<OdooOrder> orders, List<ErpDelivery> deliveries, DateTime today, {int? companyId}) {
  final start = DateTime(today.year, today.month, today.day);
  final monthStart = DateTime(today.year, today.month);
  final yearAgo = start.subtract(const Duration(days: 365));
  bool inCompany(int? c) => companyId == null || c == companyId;
  final live = [for (final o in orders) if (!o.gone && inCompany(o.companyId)) o];
  final thisMonth = [for (final o in live) if (o.date != null && !o.date!.isBefore(monthStart)) o];
  final quoted = [for (final o in thisMonth) if (!o.isEmpty) o];
  final ordered = [for (final o in thisMonth) if (o.isConfirmed) o];
  final open = [
    for (final o in live)
      if (o.isQuotation && !o.isEmpty && o.date != null && !o.date!.isBefore(yearAgo)) o,
  ]..sort((a, b) => b.untaxed.compareTo(a.untaxed));
  final expiring = [
    for (final o in open)
      if (o.validity != null && !o.validity!.isBefore(start) && o.validity!.isBefore(start.add(const Duration(days: 8)))) o,
  ]..sort((a, b) => a.validity!.compareTo(b.validity!));
  final waiting = [for (final o in live) if (o.waitingDelivery) o]..sort(_oldestFirst);
  final toInvoice = [for (final o in live) if (o.toInvoice) o]..sort((a, b) => b.toInvoiceAmount.compareTo(a.toInvoiceAmount));
  final liveDeliveries = [for (final d in deliveries) if (!d.gone && !d.pos && inCompany(d.companyId)) d];
  int bySchedule(ErpDelivery a, ErpDelivery b) =>
      (a.scheduled ?? DateTime(9999)).compareTo(b.scheduled ?? DateTime(9999));
  return SalesOverview(
    quotedCount: quoted.length,
    quotedValue: quoted.fold(0.0, (s, o) => s + o.untaxed),
    orderedCount: ordered.length,
    orderedValue: ordered.fold(0.0, (s, o) => s + o.untaxed),
    openQuotations: open,
    expiring: expiring,
    waitingDelivery: waiting,
    toInvoice: toInvoice,
    lateDeliveries: [for (final d in liveDeliveries) if (d.lateOn(today)) d]..sort(bySchedule),
    readyDeliveries: [for (final d in liveDeliveries) if (d.isReady) d]..sort(bySchedule),
  );
}

int _oldestFirst(OdooOrder a, OdooOrder b) => (a.date ?? DateTime(9999)).compareTo(b.date ?? DateTime(9999));
