import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../api/apis.dart';
import '../../api/network_api.dart';
import '../../api/retrofit_Api.dart';
import '../../const/preference.dart';
import '../../const/prefConstatnt.dart';
import '../../database/db_service.dart';
import '../../models/data_model.dart';
import '../../payments/care360_paystack_checkout.dart';
import '../Location/Showlocation.dart';
import '../MedicineAndPharmacy/AllPharamacy.dart';

class MedicinePayment extends StatefulWidget {
  @override
  State<MedicinePayment> createState() => _MedicinePaymentState();
}

class _MedicinePaymentState extends State<MedicinePayment> {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  final _db = DBService();
  final _base = Uri.parse(Apis.baseUrl);
  List<ProductModel> _cart = [];
  Map<String, dynamic>? _pending;
  Map<String, dynamic>? _quote;
  String? _storageKey, _message, _prescriptionPath;
  String _delivery = 'Pharmacy', _method = 'COD';
  bool _busy = true, _ready = false, _cod = false, _paystack = false;
  bool _shipping = false;
  bool _prescriptionSelectionNeedsReview = false;
  int _userId = 0, _pharmacyId = 0, _addressId = 0;
  String _address = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _notice(String value) {
    if (mounted) setState(() => _message = value);
  }

  bool _sameUser() => _userId > 0 &&
      SharedPreferenceHelper.getStoredPositiveId(Preferences.userId) == _userId;

  void _checkApi() {
    final local = kDebugMode && _base.scheme == 'http' &&
        const ['localhost', '127.0.0.1', '::1'].contains(_base.host);
    if ((!local && _base.scheme != 'https') || _base.userInfo.isNotEmpty ||
        _base.host.isEmpty || !_base.path.endsWith('/api/') ||
        _base.hasQuery || _base.hasFragment) {
      throw const FormatException('Invalid checkout configuration');
    }
  }

  Future<void> _load() async {
    try {
      _checkApi();
      _userId = SharedPreferenceHelper.getStoredPositiveId(Preferences.userId);
      final token = await SharedPreferenceHelper.getSecureString(Preferences.auth_token);
      if (!_sameUser() || token == null || token.isEmpty) {
        throw StateError('Account unavailable');
      }
      _storageKey = 'care360.medicine.pending.v1.${_base.toString()}.$_userId';
      final saved = await _storage.read(key: _storageKey!);
      if (saved != null) {
        final data = jsonDecode(saved);
        if (data is! Map<String, dynamic> || data['order_request_id'] is! String ||
            data['expected_total'] is! String ||
            !const ['COD', 'PAYSTACK'].contains(data['payment_type']) ||
            (data['payment_type'] == 'PAYSTACK' &&
                (data['payment_token'] is! String || (data['payment_token'] as String).isEmpty))) {
          throw const FormatException('Pending order unavailable');
        }
        _pending = data;
        _ready = true;
        _notice('An earlier checkout needs confirmation. Retry order confirmation only; do not pay again.');
        return;
      }
      _cart = await _db.getProducts();
      if (_cart.isEmpty) throw StateError('Cart unavailable');
      _pharmacyId = _cart.first.pharmacyId ?? 0;
      if (_pharmacyId <= 0 || _cart.any((item) =>
          item.pharmacyId != _pharmacyId || (item.medicineId ?? 0) <= 0 ||
          (item.quantity ?? 0) <= 0)) {
        _notice('A cart item is missing valid pharmacy details. Return to your cart, remove the affected item and add it again from the pharmacy. No payment was started.');
        return;
      }
      final attachments = _cart.map((item) => item.prescriptionFilePath)
          .whereType<String>().where((path) => !const ['', 'null', 'N_A'].contains(path)).toSet();
      if (attachments.length == 1 && await File(attachments.single).exists()) {
        _prescriptionPath = attachments.single;
      } else if (attachments.isNotEmpty) {
        _prescriptionSelectionNeedsReview = true;
        _notice('Select a prescription PDF before continuing. The saved cart attachments could not be used.');
      }
      _addressId = SharedPreferenceHelper.getInt('addressId');
      _address = SharedPreferenceHelper.getString('Address') ?? '';
      final settings = await RestClient(RetroApi().dioData()).settingRequest();
      final pharmacy = await RestClient(RetroApi().dioData()).pharmacyDetailRequest(_pharmacyId);
      if (settings.success != true || pharmacy.success != true ||
          !_sameUser()) throw StateError('Checkout unavailable');
      _cod = settings.data?.cod == 1;
      _paystack = settings.data?.payStack == 1;
      _shipping = pharmacy.data?.isShipping == 1;
      _method = _paystack ? 'PAYSTACK' : 'COD';
      _ready = true;
    } catch (_) {
      _notice('Checkout information is unavailable. Return to your cart or contact support if you already paid.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Map<String, dynamic> _cartPayload() => {
    'pharmacy_id': _pharmacyId,
    'medicines': jsonEncode(_cart.map((item) => {
      'id': item.medicineId, 'qty': item.quantity,
    }).toList()),
    'shipping_at': _delivery,
    if (_delivery == 'Home') 'address_id': _addressId,
  };

  Future<void> _persist(Map<String, dynamic> data) async {
    if (!_sameUser() || _storageKey == null) throw StateError('Account changed');
    final serialized = jsonEncode(data);
    await _storage.write(key: _storageKey!, value: serialized);
    if (await _storage.read(key: _storageKey!) != serialized) {
      throw StateError('Unable to preserve order');
    }
    if (mounted) setState(() => _pending = data);
    else _pending = data;
  }

  double _money(dynamic value) {
    final number = double.tryParse(value.toString());
    if (number == null || !number.isFinite || number < 0 ||
        number > 10000000 || ((number * 100) - (number * 100).round()).abs() > 0.001) {
      throw const FormatException('Invalid quote amount');
    }
    return number;
  }

  Future<void> _choosePrescription() async {
    if (_busy || _pending != null || !_sameUser()) return;
    setState(() => _busy = true);
    try {
      final picked = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf'], allowMultiple: false);
      if (picked == null || !mounted || !_sameUser()) return;
      final item = picked.files.single;
      final path = item.path;
      if (path == null || item.size < 5 || item.size > 10 * 1024 * 1024) {
        _notice('Choose a valid PDF no larger than 10 MB.'); return;
      }
      setState(() {
        _prescriptionPath = path;
        _prescriptionSelectionNeedsReview = false;
        _message = null;
      });
    } catch (_) { _notice('Unable to select a PDF.'); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _stagePrescription(Map<String, dynamic> attempt) async {
    final path = _prescriptionPath;
    if (path == null || !_sameUser()) throw StateError('Prescription unavailable');
    final size = await File(path).length();
    if (size < 5 || size > 10 * 1024 * 1024) throw const FormatException('Invalid prescription size');
    final key = attempt['order_request_id'];
    final reply = await RetroApi().dioData().postUri(
      _base.resolve('medicine_prescription_stage'),
      data: FormData.fromMap({
        'order_request_id': key,
        'pharmacy_id': attempt['pharmacy_id'],
        'pdf': await MultipartFile.fromFile(path, filename: 'prescription.pdf'),
      }),
    );
    final data = reply.data;
    if (data is! Map || data['success'] != true || data['prescription_upload_id'] != key || !_sameUser()) {
      throw StateError('Private prescription was not confirmed');
    }
    attempt['prescription_upload_id'] = key;
  }

  Future<void> _reviewAndPay() async {
    if (_busy || !_ready || _pending != null ||
        _prescriptionSelectionNeedsReview || !_sameUser()) return;
    setState(() { _busy = true; _message = null; _quote = null; });
    try {
      if (_delivery == 'Home' && _addressId <= 0) {
        _notice('Select a saved delivery address first.'); return;
      }
      final payload = _cartPayload();
      final reply = await RetroApi().dioData().postUri(
        _base.resolve('medicine_quote'), data: payload,
      );
      final body = reply.data;
      if (body is! Map || body['success'] != true || body['data'] is! Map) {
        throw const FormatException('No quote');
      }
      final quote = Map<String, dynamic>.from(body['data'] as Map);
      if (quote['checkout_ready'] != true || quote['shipping_at'] != _delivery) {
        throw StateError('Keyed checkout is unavailable');
      }
      if (quote['requires_prescription'] is! bool) throw const FormatException('Prescription requirement unknown');
      if (quote['requires_prescription'] == true && _prescriptionPath == null) {
        _notice('Select a prescription PDF before paying.'); return;
      }
      if ((quote['requires_prescription'] == true || _prescriptionPath != null) &&
          quote['secure_prescription_ready'] != true) {
        _notice('Secure prescription checkout is not yet available. No payment was started.'); return;
      }
      final subtotal = _money(quote['items_total']);
      final delivery = _money(quote['delivery_charge']);
      final total = _money(quote['total']);
      final currency = quote['currency'];
      if (currency is! String || !RegExp(r'^[A-Z]{3}$').hasMatch(currency) ||
          ((subtotal + delivery - total) * 100).abs() > 0.001) {
        throw const FormatException('Inconsistent quote');
      }
      if (_method == 'PAYSTACK' && (quote['online_checkout_ready'] != true ||
          currency != SharedPreferenceHelper.getString(Preferences.currency_code)?.toUpperCase() ||
          total < 1)) {
        _notice('Verified online medicine checkout is not available. No payment was started.');
        return;
      }
      if ((_method == 'COD' && !_cod) || (_method == 'PAYSTACK' && !_paystack)) return;
      if (!mounted || !_sameUser()) return;
      setState(() => _quote = quote);
      final confirmed = await showDialog<bool>(context: context, builder: (context) =>
        AlertDialog(
          title: const Text('Confirm server quotation'),
          content: Text('Items: $currency ${subtotal.toStringAsFixed(2)}\nDelivery: $currency ${delivery.toStringAsFixed(2)}\nTotal: $currency ${total.toStringAsFixed(2)}\n\nMedicine discounts are not currently supported.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Review later')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(_method == 'COD' ? 'Place order' : 'Continue to Paystack')),
          ],
        ),
      );
      if (confirmed != true || !mounted || !_sameUser()) return;
      final attempt = <String, dynamic>{
        ...payload,
        'order_request_id': const Uuid().v4(),
        'expected_total': total.toStringAsFixed(2),
        'payment_type': _method,
      };
      if (_prescriptionPath != null) await _stagePrescription(attempt);
      if (!mounted || !_sameUser()) return;
      if (_method == 'PAYSTACK') {
        final reference = await Care360PaystackCheckout.start(
          context, amount: total,
          beforeOpen: (reference) async {
            await _persist({...attempt, 'payment_token': reference});
          },
        );
        // A closed gateway page is not proof of failure; preserve its reference.
        if (reference == null || !mounted || !_sameUser()) {
          if (_pending != null) _notice('Payment status is uncertain. Confirm this existing order without paying again.');
          return;
        }
        if (_pending?['payment_token'] != reference) throw StateError('Receipt mismatch');
      } else {
        await _persist(attempt);
      }
      await _confirmExisting();
    } catch (_) {
      _notice(_pending == null
          ? 'Unable to prepare verified checkout. No new payment should be attempted until you review your order.'
          : 'Order not confirmed. Keep the existing reference and retry confirmation only.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmExisting() async {
    final attempt = _pending;
    if (attempt == null || !_sameUser()) return;
    final response = await RetroApi().dioData().postUri(
      _base.resolve('book_medicine'), data: Map<String,dynamic>.of(attempt),
    );
    final data = response.data;
    if (data is! Map || data['success'] != true || data['order_id'] is! int ||
        (data['order_id'] as int) <= 0) {
      throw const FormatException('Order not confirmed');
    }
    if (!_sameUser()) throw StateError('Account changed');
    // Clear only the identical cart. A changed cart must not be destroyed.
    final current = await _db.getProducts();
    final expected = jsonDecode(attempt['medicines'] as String) as List;
    final actual = current.map((item) => {'id':item.medicineId,'qty':item.quantity}).toList();
    if (current.isNotEmpty && current.every((item) => item.pharmacyId == attempt['pharmacy_id']) &&
        jsonEncode(actual) == jsonEncode(expected)) {
      await _db.deleteTable(current.first);
      if ((await _db.getProducts()).isNotEmpty) throw StateError('Order confirmed; cart cleanup pending');
      final prefs = await SharedPreferences.getInstance();
      for (final key in ['grandTotal','strFinalDeliveryCharge','pharmacyId','pharmacyIdCart','prescriptionFilePath','myFavList']) {
        await prefs.remove(key);
      }
    }
    await _storage.delete(key: _storageKey!);
    if (!mounted) return;
    setState(() => _pending = null);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order ${data['order_id']} confirmed.')));
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => AllPharamacy()), ModalRoute.withName('/'));
  }

  Future<String> _readRecoveryState() async {
    final attempt = _pending;
    if (attempt == null || !_sameUser()) throw StateError('Account changed');
    final response = await RetroApi().dioData().postUri(
      _base.resolve('medicine_checkout_status'),
      data: {
        'order_request_id': attempt['order_request_id'],
        'expected_total': attempt['expected_total'],
        'payment_type': attempt['payment_type'],
        if (attempt['payment_token'] != null) 'payment_token': attempt['payment_token'],
      },
    );
    final data = response.data;
    if (data is! Map || data['success'] != true || data['data'] is! Map || !_sameUser()) {
      throw const FormatException('Recovery state unavailable');
    }
    return (data['data'] as Map)['state']?.toString() ?? 'unknown';
  }

  Future<void> _retryConfirmation() async {
    if (_busy || _pending == null) return;
    setState(() => _busy = true);
    try {
      final state = await _readRecoveryState();
      switch (state) {
        case 'order_confirmed':
        case 'payment_verified':
        case 'cod_unconfirmed':
          await _confirmExisting();
          break;
        case 'payment_pending':
          _notice('Your payment is still pending. Check the same reference again later; do not pay again.');
          break;
        case 'payment_failed':
        case 'payment_abandoned':
          _notice('The gateway reports an unsuccessful or incomplete payment. Contact support to reconcile this attempt before making another payment.');
          break;
        case 'payment_reversed':
          _notice('The gateway reports a reversed payment. Contact support to confirm the refund or reversal before starting another order.');
          break;
        case 'payment_already_used':
          _notice('This payment reference has already been used. Check your orders or contact support. Do not pay again.');
          break;
        default:
          _notice('Payment status is unavailable. Keep your existing reference and check again or contact support.');
      }
    }
    catch (_) { _notice('Order is not confirmed. Do not pay again. Contact support with your existing payment reference if confirmation continues to fail.'); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF5F8F7),
    appBar: AppBar(title: const Text('Medicine checkout')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: const Color(0xFF123E4D),borderRadius: BorderRadius.circular(22)),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Review your order',style: TextStyle(color: Colors.white,fontSize: 24,fontWeight: FontWeight.w800)),
          SizedBox(height:8),
          Text('Your total is verified by the server before payment.',style: TextStyle(color: Colors.white)),
        ]),
      ),
      if (_busy) const LinearProgressIndicator(),
      if (_message != null) Padding(padding: const EdgeInsets.all(16),child: Semantics(liveRegion:true,child:Text(_message!))),
      if (_pending != null) ...[
        const Text('Existing order confirmation',style: TextStyle(fontWeight: FontWeight.bold)),
        Text('Order request: ${_pending!['order_request_id']}'),
        if (_pending!['payment_token'] != null) SelectableText('Payment reference: ${_pending!['payment_token']}'),
        const SizedBox(height:12),
        FilledButton(onPressed:_busy?null:_retryConfirmation,child:const Text('Check payment and retry order confirmation')),
      ] else if (_ready) ...[
        const SizedBox(height:16),
        const Text('Delivery',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
        RadioListTile<String>(title:const Text('Collect from pharmacy'),value:'Pharmacy',groupValue:_delivery,onChanged:_busy?null:(v)=>setState((){_delivery=v!;_quote=null;})),
        if (_shipping) RadioListTile<String>(title:const Text('Home delivery'),value:'Home',groupValue:_delivery,onChanged:_busy?null:(v)=>setState((){_delivery=v!;_quote=null;})),
        if (_delivery=='Home') ListTile(title:Text(_addressId>0?_address:'Choose saved address'),trailing:const Icon(Icons.chevron_right),onTap:_busy?null:(){
          SharedPreferenceHelper.setString('isWhere','MedicinePayment');
          Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>ShowLocation()));
        }),
        const Divider(),
        const Text('Prescription',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
        ListTile(
          leading: const Icon(Icons.picture_as_pdf_outlined),
          title: Text(_prescriptionPath == null ? 'Attach prescription PDF if required' : 'Prescription PDF selected'),
          subtitle: const Text('Private upload before payment. The assigned pharmacy reviews it.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy ? null : _choosePrescription,
        ),
        if (_prescriptionPath != null) TextButton(onPressed: _busy ? null : () => setState(() => _prescriptionPath = null), child: const Text('Remove selected PDF')),
        const Divider(),
        const Text('Payment',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
        if (_paystack) RadioListTile<String>(title:const Text('Paystack — card or transfer when available'),value:'PAYSTACK',groupValue:_method,onChanged:_busy?null:(v)=>setState(()=>_method=v!)),
        if (_cod) RadioListTile<String>(title:const Text('Cash on delivery / collection'),value:'COD',groupValue:_method,onChanged:_busy?null:(v)=>setState(()=>_method=v!)),
        const Text('Other medicine payment methods and discounts are temporarily unavailable until server integration is verified.'),
        if (_quote != null) ListTile(title:const Text('Latest quoted total'),subtitle:Text('${_quote!['currency']} ${_quote!['total']}')),
        const SizedBox(height:16),
        FilledButton(onPressed:_busy||_prescriptionSelectionNeedsReview||(!_cod&&!_paystack)?null:_reviewAndPay,child:const Text('Review verified total')),
      ],
    ]),
  );
}
