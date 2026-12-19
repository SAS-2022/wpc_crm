import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/fuzzy_search.dart';
import '../../../core/latin_digits.dart';
import '../../../core/providers.dart';
import '../../../core/search_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachments/attachments.dart' show PendingFile;
import '../../odoo/odoo_client_data.dart' show OdooLine;
import '../erp_access_providers.dart';
import '../kit/erp_format.dart';
import '../kit/erp_list_view.dart';
import '../products/erp_product.dart';
import '../products/erp_products_repository.dart';
import '../sales/erp_quote_screens.dart' show TestDatabaseBanner, showCommandProgress;
import '../sales/erp_quotes.dart' show sendOdooCommand;
import 'erp_bills.dart';
import 'erp_po.dart';
import 'erp_purchase.dart';
import 'erp_receive.dart' show uploadReceivePhotos;
import 'erp_receive_screens.dart' show ReceivePhotos;
import '../../history/change_log_pane.dart';

// Vendors and vendor bills on the Odoo TEST copy (2026-12-18):
// /erp/purchase/test/vendors (list), /new (?pick=1 returns the new vendor to
// the RFQ / bill form), /:id/edit; /erp/purchase/test/bills (list), /new
// (?order= a test PO id, or none = a bill without an order), /:id/edit (drafts).
// The bill page itself is ErpVendorBillScreen(test: true) + [testBillActions].

const _bills = '/erp/purchase/test/bills';
const _vendors = '/erp/purchase/test/vendors';

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

double? _parse(String t) => double.tryParse(latinDigits(t).replaceAll(',', '').trim());

String _num(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

/// Country names for the vendor form (codes in [vendorCountries]).
String countryName(String code, bool ar) => switch (code) {
      'SA' => ar ? 'السعودية' : 'Saudi Arabia',
      'AE' => ar ? 'الإمارات' : 'United Arab Emirates',
      'CN' => ar ? 'الصين' : 'China',
      'TR' => ar ? 'تركيا' : 'Turkey',
      'IT' => ar ? 'إيطاليا' : 'Italy',
      'DE' => ar ? 'ألمانيا' : 'Germany',
      'ES' => ar ? 'إسبانيا' : 'Spain',
      'MY' => ar ? 'ماليزيا' : 'Malaysia',
      'IN' => ar ? 'الهند' : 'India',
      'EG' => ar ? 'مصر' : 'Egypt',
      'US' => ar ? 'الولايات المتحدة' : 'United States',
      'GB' => ar ? 'المملكة المتحدة' : 'United Kingdom',
      _ => code,
    };

// --- Vendors ----------------------------------------------------------------------------

/// `/erp/purchase/test/vendors`: vendors added from WPC on the test copy.
class TestVendorsScreen extends ConsumerWidget {
  const TestVendorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(testVendorsProvider);
    final list = v.value ?? const <TestVendor>[];
    final canAdd = ref.watch(erpAccessProvider).canPurchase;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.vendorTestTitle)),
      floatingActionButton: canAdd
          ? FloatingActionButton.extended(
              onPressed: () => context.push('$_vendors/new'),
              icon: const Icon(Icons.add_business_outlined),
              label: Text(l10n.vendorNew),
            )
          : null,
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: v.isLoading && !v.hasValue
              ? const Center(child: CircularProgressIndicator())
              : list.isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.vendorTestEmpty, textAlign: TextAlign.center)))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (_, i) {
                        final x = list[i];
                        return Card(
                          margin: EdgeInsets.zero,
                          child: ListTile(
                            leading: Icon(x.isCompany ? Icons.storefront_outlined : Icons.person_outline),
                            title: Text(x.name),
                            subtitle: Text(
                              [
                                if (x.vat.isNotEmpty) '${l10n.vendorVat}: ${x.vat}',
                                x.city,
                                x.country,
                                x.currency,
                                'Odoo #${x.id}',
                              ].where((s) => s.isNotEmpty).join(' · '),
                            ),
                            trailing: canAdd
                                ? IconButton(
                                    tooltip: l10n.quoteEdit,
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => context.push('$_vendors/${x.id}/edit'),
                                  )
                                : null,
                            onTap: canAdd ? () => context.push('$_vendors/${x.id}/edit') : null,
                          ),
                        );
                      },
                    ),
        ),
      ]),
    );
  }
}

/// `/erp/purchase/test/vendors/new` and `/:id/edit`. With [pick] the new
/// vendor is returned to the screen that opened it (a [PoVendor]).
class VendorFormScreen extends ConsumerStatefulWidget {
  const VendorFormScreen({super.key, this.vendorId, this.pick = false});
  final int? vendorId;
  final bool pick;

  @override
  ConsumerState<VendorFormScreen> createState() => _VendorFormScreenState();
}

class _VendorFormScreenState extends ConsumerState<VendorFormScreen> {
  final _name = TextEditingController();
  final _vat = TextEditingController();
  final _cr = TextEditingController();
  final _phone = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _street = TextEditingController();
  final _city = TextEditingController();
  final _notes = TextEditingController();
  final _iban = TextEditingController();
  final _bankName = TextEditingController();
  final _bic = TextEditingController();
  final _holder = TextEditingController();
  // Boxes left once: their format errors show from then on (all after Save).
  final _touched = <String>{};
  // Payment terms per company ('1' / '4').
  final _terms = <String, int?>{'1': null, '4': null};
  bool _isCompany = true;
  String _country = 'SA';
  String _currency = '';
  bool _loaded = false;
  bool _tried = false;
  bool _busy = false;
  TestVendor? _vendor;

  bool get _editing => widget.vendorId != null;

  @override
  void dispose() {
    for (final c in [_name, _vat, _cr, _phone, _mobile, _email, _street, _city, _notes, _iban, _bankName, _bic, _holder]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(List<TestVendor> list) {
    if (_loaded) return;
    if (!_editing) {
      _loaded = true;
      return;
    }
    final v = list.where((x) => x.id == widget.vendorId).firstOrNull;
    if (v == null) return;
    _vendor = v;
    _name.text = v.name;
    _vat.text = v.vat;
    _cr.text = v.cr;
    _phone.text = v.phone;
    _mobile.text = v.mobile;
    _email.text = v.email;
    _street.text = v.street;
    _city.text = v.city;
    _notes.text = v.notes;
    _iban.text = v.bank.account;
    _bankName.text = v.bank.bankName;
    _bic.text = v.bank.bic;
    _holder.text = v.bank.holder;
    for (final c in _terms.keys.toList()) {
      _terms[c] = v.paymentTerms[c]?.id;
    }
    _isCompany = v.isCompany;
    _country = v.countryCode;
    _currency = vendorCurrencies.contains(v.currency) ? v.currency : '';
    _loaded = true;
  }

  VendorDraft get _draft => VendorDraft(
        name: _name.text,
        isCompany: _isCompany,
        vat: _vat.text,
        cr: _cr.text,
        phone: _phone.text,
        mobile: _mobile.text,
        email: _email.text,
        street: _street.text,
        city: _city.text,
        country: _country,
        currency: _currency,
        notes: _notes.text,
        bank: VendorBank(account: _iban.text, bankName: _bankName.text, bic: _bic.text, holder: _holder.text),
        // Sent only once Odoo's list is in (else a failed read would clear them).
        paymentTerms: ref.read(testPaymentTermsProvider).hasValue ? Map.of(_terms) : null,
      );

  Future<void> _save() async {
    setState(() => _tried = true);
    if (vendorProblems(_draft).isNotEmpty) return;
    final me = ref.read(currentUserProvider).value;
    if (me == null) return;
    setState(() => _busy = true);
    try {
      final id = await sendOdooCommand(me.id, _editing ? 'vendor.update' : 'vendor.create', {
        'vendor': _draft.toMap(),
        if (_editing) 'partnerId': widget.vendorId,
        if (_editing) 'baseWriteDate': _vendor?.writeDate,
      });
      if (!mounted) return;
      int? vendorId;
      String name = _name.text.trim();
      await showCommandProgress(context, id, onDone: (c) {
        vendorId = (c.result['vendorId'] as num?)?.toInt();
        name = '${c.result['name'] ?? name}';
      });
      if (!mounted || vendorId == null) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).vendorSaved(name))));
      if (widget.pick) {
        context.pop(PoVendor(vendorId!, name));
      } else {
        context.go(_vendors);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final access = ref.watch(erpAccessProvider);
    _load(ref.watch(testVendorsProvider).value ?? const []);
    if (!access.canPurchase) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.poNotAllowed)));
    }
    if (!_loaded) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    Widget pairOf(Widget a, Widget b) => LayoutBuilder(
          builder: (_, c) => c.maxWidth < 560
              ? Column(children: [a, const SizedBox(height: 12), b])
              : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)]),
        );
    final all = vendorProblems(_draft);
    // Name: after Save; formats: once the box was left (or after Save).
    List<VendorProblem> shown(String box) => _tried || _touched.contains(box) ? all : const [];
    final problems = _tried ? all : const <VendorProblem>[];
    final saudi = _country == 'SA';
    final upper = TextInputFormatter.withFunction((_, v) => v.copyWith(text: v.text.toUpperCase()));
    final phoneChars = <TextInputFormatter>[const LatinDigitsFormatter(), FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ()-]')), LengthLimitingTextInputFormatter(20)];
    Widget field(TextEditingController c, String label,
            {String? box, IconData? icon, String? error, String? helper, String? hint, TextInputType? type, int lines = 1, List<TextInputFormatter>? formatters, int? maxLength}) =>
        Focus(
          onFocusChange: (f) {
            if (!f && box != null && c.text.trim().isNotEmpty && _touched.add(box)) setState(() {});
          },
          child: TextField(
            controller: c,
            keyboardType: type,
            maxLines: lines,
            minLines: 1,
            maxLength: maxLength,
            inputFormatters: formatters,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: label,
              prefixIcon: icon == null ? null : Icon(icon),
              border: const OutlineInputBorder(),
              errorText: error,
              helperText: error == null ? helper : null,
              hintText: hint,
            ),
          ),
        );
    String? phoneError(List<VendorProblem> p, {bool mobile = false}) {
      if (p.contains(mobile ? VendorProblem.mobileNeedsCode : VendorProblem.phoneNeedsCode)) return l10n.vendorPhoneNeedsCode;
      if (p.contains(mobile ? VendorProblem.badMobile : VendorProblem.badPhone)) return mobile ? l10n.vendorBadMobile : l10n.vendorBadPhone;
      return null;
    }
    List<TextInputFormatter> idFormatters(int max) => [
          const LatinDigitsFormatter(),
          if (saudi) FilteringTextInputFormatter.digitsOnly else FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 -]')),
          if (!saudi) upper,
          LengthLimitingTextInputFormatter(saudi ? max : max + 6),
        ];
    final vatField = field(_vat, l10n.vendorVat,
        box: 'vat',
        type: saudi ? TextInputType.number : TextInputType.text,
        formatters: idFormatters(vendorVatMax(_country)),
        maxLength: saudi ? vendorVatMax(_country) : null,
        error: shown('vat').contains(VendorProblem.badVat) ? (saudi ? l10n.vendorBadVat : l10n.vendorBadVatForeign) : null);
    final crField = field(_cr, l10n.vendorCr,
        box: 'cr',
        type: saudi ? TextInputType.number : TextInputType.text,
        formatters: idFormatters(vendorCrMax(_country)),
        maxLength: saudi ? vendorCrMax(_country) : null,
        error: shown('cr').contains(VendorProblem.badCr) ? (saudi ? l10n.vendorBadCr : l10n.vendorBadCrForeign) : null);
    final bankP = shown('iban');
    final found = saudiBankOf(_iban.text);
    final bankSection = <Widget>[
      const SizedBox(height: 20),
      Text(l10n.vendorBank, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      Text(l10n.vendorBankNote, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 12),
      field(_iban, saudi ? l10n.vendorIban : l10n.vendorIbanOrAccount,
          box: 'iban',
          icon: Icons.account_balance_outlined,
          formatters: [const LatinDigitsFormatter(), FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 ]')), upper, LengthLimitingTextInputFormatter(42)],
          hint: saudi ? 'SA00 0000 0000 0000 0000 0000' : null,
          helper: found == null ? null : l10n.vendorBankFound(found.$1, found.$2),
          error: bankP.contains(VendorProblem.noAccount)
              ? l10n.vendorNoAccount
              : bankP.contains(VendorProblem.badIban)
                  ? (saudi || vendorId(_iban.text).startsWith('SA') ? l10n.vendorBadIban : l10n.vendorBadIbanForeign)
                  : bankP.contains(VendorProblem.badAccount)
                      ? l10n.vendorBadAccount
                      : null),
      const SizedBox(height: 12),
      pairOf(
        field(_bankName, l10n.vendorBankName, hint: found?.$1),
        field(_bic, l10n.vendorBic,
            box: 'bic',
            hint: found?.$2,
            formatters: [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')), upper, LengthLimitingTextInputFormatter(11)],
            error: shown('bic').contains(VendorProblem.badBic) ? l10n.vendorBadBic : null),
      ),
      const SizedBox(height: 12),
      field(_holder, l10n.vendorHolder, hint: _name.text.trim().isEmpty ? null : l10n.vendorHolderHint(_name.text.trim())),
    ];
    return WithChangeLog(
      path: _editing ? 'erp_test_vendors/${widget.vendorId}' : null,
      child: Scaffold(
      appBar: AppBar(
        title: Text(_editing ? l10n.vendorEditTitle(_vendor?.name ?? '') : l10n.vendorNew),
        actions: [if (_editing) ChangeLogButton(path: 'erp_test_vendors/${widget.vendorId}')],
      ),
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: true, icon: const Icon(Icons.storefront_outlined), label: Text(l10n.vendorIsCompany)),
                    ButtonSegment(value: false, icon: const Icon(Icons.person_outline), label: Text(l10n.vendorIsPerson)),
                  ],
                  selected: {_isCompany},
                  onSelectionChanged: (s) => setState(() => _isCompany = s.first),
                ),
                const SizedBox(height: 16),
                field(_name, '${l10n.vendorName} *', icon: Icons.badge_outlined, error: problems.contains(VendorProblem.noName) ? l10n.vendorNeedName : null),
                const SizedBox(height: 12),
                pairOf(vatField, crField),
                const SizedBox(height: 12),
                pairOf(
                    field(_phone, l10n.vendorPhone,
                        box: 'phone',
                        icon: Icons.phone_outlined,
                        type: TextInputType.phone,
                        formatters: phoneChars,
                        helper: saudi ? l10n.vendorPhoneHint : l10n.vendorPhoneHintForeign,
                        error: phoneError(shown('phone'))),
                    field(_mobile, l10n.vendorMobile,
                        box: 'mobile',
                        icon: Icons.smartphone_outlined,
                        type: TextInputType.phone,
                        formatters: phoneChars,
                        helper: saudi ? l10n.vendorMobileHint : l10n.vendorPhoneHintForeign,
                        error: phoneError(shown('mobile'), mobile: true))),
                const SizedBox(height: 12),
                field(_email, l10n.vendorEmail,
                    box: 'email',
                    icon: Icons.email_outlined,
                    type: TextInputType.emailAddress,
                    hint: l10n.vendorEmailHint,
                    formatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
                    error: shown('email').contains(VendorProblem.badEmail) ? l10n.vendorBadEmail : null),
                const SizedBox(height: 12),
                field(_street, l10n.vendorStreet, icon: Icons.place_outlined),
                const SizedBox(height: 12),
                pairOf(
                  field(_city, l10n.vendorCity),
                  DropdownButtonFormField<String>(
                    initialValue: _country,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.vendorCountry, border: const OutlineInputBorder()),
                    items: [
                      DropdownMenuItem(value: '', child: Text(l10n.vendorNoCountry)),
                      for (final c in {...vendorCountries, if (_country.isNotEmpty) _country})
                        DropdownMenuItem(value: c, child: Text(countryName(c, ar))),
                    ],
                    onChanged: (v) => setState(() => _country = v ?? ''),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _currency,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.vendorCurrency,
                    helperText: l10n.vendorCurrencyHint,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(value: '', child: Text(l10n.vendorCurrencyDefault)),
                    for (final c in vendorCurrencies) DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) => setState(() => _currency = v ?? ''),
                ),
                const SizedBox(height: 20),
                Text(l10n.vendorPaymentTerms, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(l10n.vendorPaymentTermsNote, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                ref.watch(testPaymentTermsProvider).when(
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => Text(l10n.odooFailed('$e'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      data: (all) {
                        Widget pick(int company, String label) {
                          final list = termsOfCompany(all, company);
                          final cur = _terms['$company'];
                          return DropdownButtonFormField<int?>(
                            key: ValueKey('terms$company'),
                            initialValue: list.any((t) => t.id == cur) ? cur : null,
                            isExpanded: true,
                            decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), prefixIcon: const Icon(Icons.event_available_outlined)),
                            items: [
                              DropdownMenuItem<int?>(value: null, child: Text(l10n.vendorNoPaymentTerms)),
                              for (final t in list) DropdownMenuItem<int?>(value: t.id, child: Text(t.name, overflow: TextOverflow.ellipsis)),
                            ],
                            onChanged: (v) => setState(() => _terms['$company'] = v),
                          );
                        }

                        return pairOf(pick(1, l10n.vendorTermsFor('Wood Panels Co')), pick(4, l10n.vendorTermsFor('WPC Service Center')));
                      },
                    ),
                ...bankSection,
                const SizedBox(height: 12),
                field(_notes, l10n.vendorNotes, lines: 4),
                const SizedBox(height: 12),
                Text(l10n.vendorDuplicateNote, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 20),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _save,
                    icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check),
                    label: Text(_editing ? l10n.save : l10n.vendorNew),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]),
    ),
    );
  }
}

// --- Vendor bills -------------------------------------------------------------------------

/// `/erp/purchase/test/bills`: every test vendor bill.
class TestBillsScreen extends ConsumerWidget {
  const TestBillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(testBillsProvider);
    final canBill = ref.watch(erpAccessProvider).canBill;
    final today = _today();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.billTestTitle),
        actions: [
          TextButton.icon(
            onPressed: () => context.push(_vendors),
            icon: const Icon(Icons.storefront_outlined),
            label: Text(l10n.vendorTestTitle),
          ),
          if (canBill)
            TextButton.icon(
              onPressed: () => context.push('$_bills/new?refund=1'),
              icon: const Icon(Icons.request_quote_outlined),
              label: Text(l10n.billCreditNoPo),
            ),
        ],
      ),
      floatingActionButton: canBill
          ? FloatingActionButton.extended(
              onPressed: () => context.push('$_bills/new'),
              icon: const Icon(Icons.add),
              label: Text(l10n.billNoPo),
            )
          : null,
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: v.isLoading && !v.hasValue
              ? const Center(child: CircularProgressIndicator())
              : (v.value ?? const []).isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.billTestEmpty, textAlign: TextAlign.center)))
                  : ErpListView<ErpVendorBill>(
                      spec: vendorBillSpec(l10n, today: today, money: (x, c) => erpMoney(context, x, c), day: (d) => erpDay(context, d)),
                      items: v.value!,
                      onOpen: (b) => context.push('$_bills/${b.id}'),
                    ),
        ),
      ]),
    );
  }
}

/// The buttons of a test bill's page: Edit / Confirm / Reset to draft / Cancel.
List<Widget> testBillActions(BuildContext context, WidgetRef ref, ErpVendorBill b) {
  final l10n = AppLocalizations.of(context);
  if (!ref.watch(erpAccessProvider).canBill) return const [];
  final can = billActions(b.state, b.paymentState, refund: b.refund);
  Future<void> run(String kind, {String? ask}) async {
    if (ask != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(ask),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.quoteYes)),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
    }
    final uid = ref.read(currentUserProvider).value?.id;
    if (uid == null) return;
    final id = await sendOdooCommand(uid, kind, {'billId': b.id, 'baseWriteDate': b.writeDate});
    if (context.mounted) await showCommandProgress(context, id);
  }

  return [
    if (can.edit)
      OutlinedButton.icon(
        onPressed: () => context.push('$_bills/${b.id}/edit'),
        icon: const Icon(Icons.edit_outlined),
        label: Text(l10n.quoteEdit),
      ),
    if (can.post)
      FilledButton.icon(
        onPressed: () => run('bill.post', ask: l10n.billConfirmAsk(b.shownName(l10n.erpDraft))),
        icon: const Icon(Icons.check),
        label: Text(l10n.billConfirm),
      ),
    if (can.toDraft)
      OutlinedButton.icon(
        onPressed: () => run('bill.draft'),
        icon: const Icon(Icons.undo),
        label: Text(l10n.billToDraft),
      ),
    if (can.cancel)
      OutlinedButton.icon(
        onPressed: () => run('bill.cancel', ask: l10n.billCancelAsk(b.shownName(l10n.erpDraft))),
        icon: const Icon(Icons.block),
        label: Text(l10n.billCancel),
      ),
    if (can.creditNote)
      OutlinedButton.icon(
        onPressed: () => context.push('$_bills/new?reverse=${b.id}'),
        icon: const Icon(Icons.assignment_return_outlined),
        label: Text(l10n.billCreditNote),
      ),
  ];
}

/// One line of the bill form.
class _BillRow {
  _BillRow({this.poLine, this.fromLine, this.maxQty, this.lineId, String description = '', double? qty, double? price})
      : description = TextEditingController(text: description),
        qty = TextEditingController(text: qty == null ? '' : _num(qty)),
        price = TextEditingController(text: price == null ? '' : _num(price));

  /// A line of the bill's purchase order (create from a PO).
  final ErpPurchaseLine? poLine;

  /// A line of the bill a credit note reverses, and what's left to credit of it.
  final OdooLine? fromLine;
  final double? maxQty;

  /// A saved line (editing a draft).
  final int? lineId;
  ErpProduct? product;
  final TextEditingController description, qty, price;

  double get qtyValue => _parse(qty.text) ?? 0;
  double? get priceValue => _parse(price.text);
  double get discount => poLine?.discount ?? fromLine?.discount ?? 0;
  bool get fixed => poLine != null || fromLine != null;
  double get subtotal => qtyValue * (priceValue ?? 0) * (1 - discount / 100);

  BillLineDraft toDraft() => BillLineDraft(
        poLineId: poLine?.lineId,
        fromLineId: fromLine?.lineId,
        lineId: lineId,
        productId: !fixed && lineId == null ? product?.id : null,
        description: fixed ? '' : description.text,
        qty: qtyValue,
        price: priceValue,
      );

  void dispose() {
    description.dispose();
    qty.dispose();
    price.dispose();
  }
}

/// `/erp/purchase/test/bills/new` (`?order=` a test PO id; `?refund=1` = a
/// vendor credit note, `?reverse=` = credit note of that bill) and `/:id/edit`.
class BillFormScreen extends ConsumerStatefulWidget {
  const BillFormScreen({super.key, this.orderId, this.billId, this.refund = false, this.reverseId});
  final int? orderId, billId, reverseId;
  final bool refund;

  @override
  ConsumerState<BillFormScreen> createState() => _BillFormScreenState();
}

class _BillFormScreenState extends ConsumerState<BillFormScreen> {
  final _rows = <_BillRow>[];
  final _ref = TextEditingController();
  DateTime? _billDate = _today();
  DateTime? _dueDate;
  int? _vendorId;
  String _vendorName = '';
  int? _companyId = 1;
  bool _loaded = false;
  bool _tried = false;
  bool _busy = false;
  ErpPurchaseOrder? _order;
  ErpVendorBill? _bill;
  ErpVendorBill? _source;
  final _files = <PendingFile>[];

  bool get _editing => widget.billId != null;
  bool get _refund => widget.refund || widget.reverseId != null || (_bill?.refund ?? false);
  bool get _fromOrder => widget.orderId != null || widget.reverseId != null || (_bill?.testOrderId != null);

  @override
  void dispose() {
    _ref.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _load() {
    if (_loaded) return;
    if (_editing) {
      final b = ref.read(erpTestVendorBillProvider(widget.billId!)).value;
      if (b == null) return;
      _bill = b;
      _billDate = b.day ?? _today();
      _dueDate = b.due;
      _ref.text = b.ref;
      _vendorId = b.vendorId;
      _vendorName = b.vendor;
      _companyId = b.companyId;
      for (final l in b.lines) {
        _rows.add(_BillRow(lineId: l.lineId, description: l.description, qty: l.qty, price: l.priceUnit));
      }
    } else if (widget.reverseId != null) {
      final b = ref.read(erpTestVendorBillProvider(widget.reverseId!)).value;
      final taken = ref.read(creditNoteLinesProvider(widget.reverseId!));
      if (b == null || !taken.hasValue) return;
      _source = b;
      _vendorId = b.vendorId;
      _vendorName = b.vendor;
      _companyId = b.companyId;
      final left = creditLeft(b.lines, taken.value!);
      for (final l in b.lines) {
        if (!l.isProduct || l.lineId == null) continue;
        _rows.add(_BillRow(fromLine: l, maxQty: left[l.lineId] ?? l.qty, qty: 0, price: l.priceUnit));
      }
    } else if (widget.orderId != null) {
      final o = ref.read(erpTestPurchaseOrderProvider(widget.orderId!)).value;
      if (o == null) return;
      _order = o;
      _vendorId = o.vendorId;
      _vendorName = o.vendor;
      _companyId = o.companyId;
      _ref.text = '';
      for (final s in widget.refund ? refundStartLines(o) : billStartLines(o)) {
        _rows.add(_BillRow(poLine: s.line, qty: s.qty, price: s.line.priceUnit));
      }
    } else {
      _rows.add(_BillRow(qty: 1));
    }
    _loaded = true;
  }

  /// What is sent: order lines left at 0 are dropped.
  List<BillLineDraft> get _lines => [
        for (final r in _rows)
          if (!(r.fixed && r.qtyValue == 0)) r.toDraft(),
      ];

  Future<DateTime?> _pickDay(DateTime? initial) => showDatePicker(
        context: context,
        initialDate: initial ?? _today(),
        firstDate: DateTime(_today().year - 2),
        lastDate: DateTime(_today().year + 2),
      );

  Future<void> _submit({required bool post}) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _tried = true);
    final lines = _lines;
    if (billProblems(
      fromOrder: _fromOrder || _editing,
      vendorId: _vendorId,
      companyId: _companyId,
      billDate: _billDate,
      dueDate: _dueDate,
      lines: lines,
    ).isNotEmpty) {
      return;
    }
    // Credit note of a bill: never more than is left of a line.
    final tooMuch = [for (final r in _rows) if (r.fromLine != null && r.qtyValue > (r.maxQty ?? 0) + 1e-9) r];
    if (tooMuch.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.billCreditTooMuch(tooMuch.map((r) => r.fromLine!.name).join(', ')))));
      return;
    }
    final over = [for (final r in _rows) if (!_refund && r.poLine != null && billsTooMuch(r.poLine!, r.qtyValue)) r];
    if (over.isNotEmpty) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.billTooMuchTitle),
          content: Text(l10n.billTooMuchBody(over.map((r) => r.poLine!.name).join(', '))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.receiveAnyway)),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    final me = ref.read(currentUserProvider).value;
    if (me == null) return;
    setState(() => _busy = true);
    try {
      final photos = _files.isEmpty ? null : await uploadReceivePhotos(me.id, _files, folder: billFilesFolder);
      final header = {
        'photos': ?photos,
        'billDate': dayKey(_billDate!),
        'dueDate': _dueDate == null ? null : dayKey(_dueDate!),
        'vendorRef': _ref.text.trim(),
        'lines': [for (final l in lines) l.toMap()],
      };
      final String id;
      if (_editing) {
        id = await sendOdooCommand(me.id, 'bill.update', {...header, 'billId': widget.billId, 'baseWriteDate': _bill?.writeDate});
      } else {
        id = await sendOdooCommand(me.id, 'bill.create', {
          ...header,
          if (widget.orderId != null)
            'orderId': widget.orderId
          else if (widget.reverseId != null)
            'reversedId': widget.reverseId
          else ...{'partnerId': _vendorId, 'companyId': _companyId},
          if (_refund) 'refund': true,
          'post': post,
        });
      }
      if (!mounted) return;
      int? billId;
      String? postError;
      await showCommandProgress(context, id, onDone: (c) {
        billId = (c.result['billId'] as num?)?.toInt();
        final e = c.result['postError'];
        if (e is String && e.isNotEmpty) postError = e;
      });
      if (!mounted || billId == null) return;
      if (postError != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration: const Duration(seconds: 10), content: Text(l10n.billPostFailed(postError!))));
      }
      context.go('$_bills/$billId');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.odooFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final access = ref.watch(erpAccessProvider);
    if (_editing) ref.watch(erpTestVendorBillProvider(widget.billId!));
    if (widget.orderId != null) ref.watch(erpTestPurchaseOrderProvider(widget.orderId!));
    if (widget.reverseId != null) {
      ref.watch(erpTestVendorBillProvider(widget.reverseId!));
      ref.watch(creditNoteLinesProvider(widget.reverseId!));
    }
    _load();
    if (!access.canBill) {
      return Scaffold(appBar: AppBar(), body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.billNotAllowed))));
    }
    if (!_loaded) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    final vendors = ref.watch(poVendorsProvider);
    final products = [
      for (final p in ref.watch(erpProductsProvider).value ?? const <ErpProduct>[])
        if (p.purchaseOk && p.active && !p.gone && (p.company == null || p.company == _companyId)) p,
    ];
    final currency = _order?.currency ?? _bill?.currency ?? _source?.currency ?? 'SAR';
    final problems = _tried
        ? billProblems(
            fromOrder: _fromOrder || _editing,
            vendorId: _vendorId,
            companyId: _companyId,
            billDate: _billDate,
            dueDate: _dueDate,
            lines: _lines,
          )
        : const <BillProblem>[];
    String problemText(BillProblem p) => switch (p) {
          BillProblem.noVendor => l10n.poNeedVendor,
          BillProblem.noCompany => l10n.quoteNeedCompany,
          BillProblem.noDate => l10n.billNeedDate,
          BillProblem.dueBeforeBill => l10n.billDueBefore,
          BillProblem.noLines => l10n.billNeedLines,
          BillProblem.badQty => l10n.quoteBadQty,
          BillProblem.badPrice => l10n.billBadPrice,
          BillProblem.noProduct => l10n.billNeedProduct,
        };
    final total = _rows.fold<double>(0, (s, r) => s + r.subtotal);
    final title = _editing
        ? l10n.billEditTitle(_bill?.shownName(l10n.erpDraft) ?? l10n.erpDraft)
        : _source != null
            ? l10n.billCreditFor(_source!.shownName(l10n.erpDraft))
            : _order != null
                ? (_refund ? l10n.billCreditForOrder(_order!.name) : l10n.billForOrder(_order!.name))
                : (_refund ? l10n.billCreditNoPo : l10n.billNoPo);

    Widget dateBox(String label, DateTime? value, void Function(DateTime?) set, {bool clearable = false, String? helper, bool error = false}) =>
        SizedBox(
          width: 220,
          child: InkWell(
            onTap: () async {
              final d = await _pickDay(value);
              if (d != null) setState(() => set(d));
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                helperText: helper,
                helperMaxLines: 2,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.event_outlined),
                errorText: error ? '' : null,
                suffixIcon: clearable && value != null
                    ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () => setState(() => set(null)))
                    : null,
              ),
              child: Text(value == null ? '–' : erpDay(context, value)),
            ),
          ),
        );

    final vendorBox = _fromOrder || _editing
        ? ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.storefront_outlined),
            title: Text(_vendorName),
            subtitle: Text([_order?.name ?? _source?.origin ?? '', _order?.company ?? _bill?.company ?? _source?.company ?? '']
                .where((s) => s.isNotEmpty)
                .join(' · ')),
          )
        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Autocomplete<PoVendor>(
                key: ValueKey('v$_vendorId'),
                initialValue: TextEditingValue(text: _vendorName),
                displayStringForOption: (v) => v.name,
                optionsBuilder: (v) {
                  final t = v.text.trim();
                  if (t.isEmpty) return vendors.take(40);
                  return vendors.where((x) => searchHas(x.name, t)).take(40);
                },
                onSelected: (v) => setState(() {
                  _vendorId = v.id;
                  _vendorName = v.name;
                }),
                fieldViewBuilder: (ctx, controller, focus, onSubmit) => TextField(
                  controller: controller,
                  focusNode: focus,
                  onSubmitted: (_) => onSubmit(),
                  decoration: InputDecoration(
                    labelText: '${l10n.erpColVendor} *',
                    prefixIcon: const Icon(Icons.storefront_outlined),
                    border: const OutlineInputBorder(),
                    errorText: problems.contains(BillProblem.noVendor) ? l10n.poNeedVendor : null,
                  ),
                ),
              ),
            ),
            if (access.canPurchase) ...[
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: TextButton.icon(
                  onPressed: () async {
                    final v = await context.push<PoVendor>('$_vendors/new?pick=1');
                    if (v != null && mounted) {
                      setState(() {
                        _vendorId = v.id;
                        _vendorName = v.name;
                      });
                    }
                  },
                  icon: const Icon(Icons.add_business_outlined),
                  label: Text(l10n.vendorAddNew),
                ),
              ),
            ],
          ]);

    Widget numBox(TextEditingController c, {String? label, String? suffix, bool error = false}) => TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: numberInputFormatters,
          textAlign: TextAlign.end,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            isDense: true,
            labelText: label,
            suffixText: suffix,
            border: const OutlineInputBorder(),
            enabledBorder: error ? OutlineInputBorder(borderSide: BorderSide(color: theme.colorScheme.error)) : null,
          ),
        );

    Widget itemBox(_BillRow r) {
      if (r.fromLine != null) {
        final l = r.fromLine!;
        final over = r.qtyValue > (r.maxQty ?? 0) + 1e-9;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.name, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          Text(l10n.billCreditLineFacts(erpQty(context, l.qty), erpQty(context, r.maxQty ?? 0), l.uom), style: theme.textTheme.bodySmall),
          if (over) Text(l10n.billCreditOver, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
        ]);
      }
      if (r.poLine != null) {
        final l = r.poLine!;
        final over = !_refund && billsTooMuch(l, r.qtyValue);
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.name, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          Text(
            l10n.billLineFacts(erpQty(context, l.qty), erpQty(context, l.received), erpQty(context, l.billed), l.uom),
            style: theme.textTheme.bodySmall,
          ),
          if (over) Text(l10n.billTooMuch, style: theme.textTheme.bodySmall?.copyWith(color: Colors.orange.shade800)),
        ]);
      }
      if (r.lineId != null) {
        return TextField(
          controller: r.description,
          minLines: 1,
          maxLines: 3,
          decoration: InputDecoration(isDense: true, labelText: l10n.billLineText, border: const OutlineInputBorder()),
        );
      }
      final missing = _tried && r.product == null && r.description.text.trim().isEmpty;
      return Autocomplete<ErpProduct>(
        initialValue: TextEditingValue(text: r.product?.displayName ?? r.description.text),
        displayStringForOption: (p) => p.displayName,
        optionsBuilder: (v) => v.text.trim().isEmpty
            ? const Iterable<ErpProduct>.empty()
            : fuzzySearch(products, v.text, (x) => '${x.displayName} | ${x.ref} ${x.decorCode} ${x.color}', shownLength: (x) => x.displayName.length)
                .map((h) => h.$1),
        onSelected: (p) => setState(() {
          r.product = p;
          r.description.text = '';
          if ((r.priceValue ?? 0) == 0) r.price.text = '';
        }),
        fieldViewBuilder: (ctx, controller, focus, onSubmit) => TextField(
          controller: controller,
          focusNode: focus,
          onSubmitted: (_) => onSubmit(),
          // Typed without picking = a description line.
          onChanged: (t) => setState(() {
            if (r.product != null && t != r.product!.displayName) r.product = null;
            if (r.product == null) r.description.text = t;
          }),
          decoration: InputDecoration(
            isDense: true,
            labelText: l10n.billLineProductOrText,
            border: const OutlineInputBorder(),
            enabledBorder: missing ? OutlineInputBorder(borderSide: BorderSide(color: theme.colorScheme.error)) : null,
          ),
        ),
      );
    }

    Widget lineRow(_BillRow r, int i, bool wide) {
      final badQty = (_tried && !r.fixed && !(r.qtyValue > 0)) || (r.fromLine != null && r.qtyValue > (r.maxQty ?? 0) + 1e-9);
      final badPrice = _tried && (r.priceValue == null || r.priceValue! < 0) && !(r.fixed && r.qtyValue == 0);
      final remove = IconButton(
        tooltip: l10n.quoteRemoveLine,
        icon: const Icon(Icons.delete_outline),
        onPressed: () => setState(() => _rows.removeAt(i).dispose()),
      );
      final qty = numBox(r.qty, label: wide ? null : l10n.quoteQty, suffix: r.poLine?.uom ?? r.fromLine?.uom ?? r.product?.uom, error: badQty);
      final price = numBox(r.price, label: wide ? null : l10n.quotePrice, error: badPrice);
      final sub = Text(erpMoney(context, r.subtotal, ''), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600));
      if (wide) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: itemBox(r)),
            const SizedBox(width: 10),
            SizedBox(width: 130, child: qty),
            const SizedBox(width: 10),
            SizedBox(width: 130, child: price),
            const SizedBox(width: 10),
            SizedBox(width: 120, height: 44, child: Align(alignment: AlignmentDirectional.centerEnd, child: sub)),
            remove,
          ]),
        );
      }
      return Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: itemBox(r)), remove]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: qty),
              const SizedBox(width: 8),
              Expanded(child: price),
              const SizedBox(width: 8),
              sub,
            ]),
          ]),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(children: [
        const TestDatabaseBanner(),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: LayoutBuilder(builder: (context, c) {
                final wide = c.maxWidth >= 680;
                return ListView(padding: const EdgeInsets.all(16), children: [
                  vendorBox,
                  if (!_fromOrder && !_editing) ...[
                    const SizedBox(height: 16),
                    Text(l10n.quoteCompany, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 6),
                    SegmentedButton<int>(
                      segments: [
                        ButtonSegment(value: 1, label: Text(l10n.quoteCompanyWpc)),
                        ButtonSegment(value: 4, label: Text(l10n.quoteCompanyServiceCenter)),
                      ],
                      selected: {?_companyId},
                      emptySelectionAllowed: true,
                      onSelectionChanged: (s) => setState(() => _companyId = s.firstOrNull),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Wrap(spacing: 12, runSpacing: 12, children: [
                    dateBox('${l10n.billDate} *', _billDate, (d) => _billDate = d ?? _billDate, error: problems.contains(BillProblem.noDate)),
                    dateBox(l10n.billDue, _dueDate, (d) => _dueDate = d,
                        clearable: true,
                        helper: _fromOrder || _editing ? l10n.billDueHint : l10n.billDueVendorHint,
                        error: problems.contains(BillProblem.dueBeforeBill)),
                    SizedBox(
                      width: 260,
                      child: TextField(
                        controller: _ref,
                        decoration: InputDecoration(
                          labelText: _refund ? l10n.billCreditRef : l10n.billRef,
                          helperText: _refund ? l10n.billCreditRefHint : l10n.billRefHint,
                          prefixIcon: const Icon(Icons.tag),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  Text(
                      _source != null
                          ? l10n.billCreditLinesFromBill
                          : _order != null
                              ? (_refund ? l10n.billCreditLinesFromPo : l10n.billLinesFromPo)
                              : l10n.erpTabLines,
                      style: theme.textTheme.titleMedium),
                  if (_source != null)
                    Text(l10n.billCreditZeroLeftOut, style: theme.textTheme.bodySmall)
                  else if (_order != null)
                    Text(_refund ? l10n.billCreditPoHint : l10n.billZeroLeftOut, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 10),
                  if (wide)
                    Container(
                      padding: const EdgeInsets.only(bottom: 6),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: theme.dividerColor))),
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                        child: Row(children: [
                          Expanded(child: Text(l10n.quoteProduct)),
                          const SizedBox(width: 10),
                          SizedBox(width: 130, child: Text(l10n.quoteQty, textAlign: TextAlign.end)),
                          const SizedBox(width: 10),
                          SizedBox(width: 130, child: Text(l10n.quotePrice, textAlign: TextAlign.end)),
                          const SizedBox(width: 10),
                          SizedBox(width: 120, child: Text(l10n.quoteSubtotal, textAlign: TextAlign.end)),
                          const SizedBox(width: 48),
                        ]),
                      ),
                    ),
                  for (var i = 0; i < _rows.length; i++) lineRow(_rows[i], i, wide),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => setState(() => _rows.add(_BillRow(qty: 1))),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.billAddLine),
                    ),
                  ),
                  const Divider(height: 24),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(l10n.billUntaxedTotal(erpMoney(context, total, currency)), style: theme.textTheme.titleMedium),
                  ),
                  Align(alignment: AlignmentDirectional.centerEnd, child: Text(l10n.billTaxNote, style: theme.textTheme.bodySmall)),
                  // The vendor's invoice / credit note, attached in Odoo with the save.
                  ReceivePhotos(
                    pending: _files,
                    canAdd: true,
                    title: l10n.billFilesTitle(_files.length),
                    hint: l10n.billFilesHint,
                    folder: billFilesFolder,
                    onChanged: () => setState(() {}),
                  ),
                  if (problems.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    for (final p in problems.toSet())
                      Text('• ${problemText(p)}', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error)),
                  ],
                  const SizedBox(height: 20),
                  Wrap(alignment: WrapAlignment.end, spacing: 12, runSpacing: 8, children: [
                    if (_editing)
                      FilledButton.icon(
                        onPressed: _busy ? null : () => _submit(post: false),
                        icon: const Icon(Icons.check),
                        label: Text(l10n.save),
                      )
                    else ...[
                      OutlinedButton.icon(
                        onPressed: _busy ? null : () => _submit(post: false),
                        icon: const Icon(Icons.save_outlined),
                        label: Text(l10n.billSaveDraft),
                      ),
                      FilledButton.icon(
                        onPressed: _busy ? null : () => _submit(post: true),
                        icon: const Icon(Icons.check),
                        label: Text(l10n.billSaveConfirm),
                      ),
                    ],
                  ]),
                  const SizedBox(height: 40),
                ]);
              }),
            ),
          ),
        ),
      ]),
    );
  }
}
