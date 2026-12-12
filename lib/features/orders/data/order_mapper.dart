import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import 'order_models.dart';
import 'order_status.dart';

class OrderMapper {
  OrderMapper._();

  static Map<String, dynamic> toMap(Order o) => {
    'code': o.code,
    'status': o.status.key,
    'cod': o.cod,
    'weightKg': o.weightKg,
    'createdAt': Timestamp.fromDate(o.createdAt),
    'merchant': {
      'name': o.merchant.name,
      'code': o.merchant.code,
      'pickupAddress': o.merchant.pickupAddress,
      'originCity': o.merchant.originCity,
      'originWarehouse': o.merchant.originWarehouse,
    },
    'customer': {
      'name': o.customer.name,
      'address': o.customer.address,
      'email': o.customer.email,
      'phone': o.customer.phone,
      'destinationCity': o.customer.destinationCity,
      'destinationWarehouse': o.customer.destinationWarehouse,
    },
    'history': [
      for (final h in o.history)
        {
          'title': h.title,
          'note': h.note,
          'actorName': h.actorName,
          'actorRole': h.actorRole,
        },
    ],
    'invoices': [
      for (final i in o.invoices)
        {
          'status': i.status,
          'amount': i.amount,
          'actorName': i.actorName,
          'actorRole': i.actorRole,
        },
    ],
    'remarks': [for (final r in o.remarks) remarkToMap(r)],
  };

  static Map<String, dynamic> remarkToMap(Remark r) => {
    'remarkedBy': r.remarkedBy,
    'text': r.text,
    'tags': r.tags,
    'date': Timestamp.fromDate(r.date),
    'readBy': r.readBy,
  };

  static Order fromMap(Map<String, dynamic> m) {
    final merchant = _map(m['merchant']);
    final customer = _map(m['customer']);

    return Order(
      code: m['code'] as String,
      status: OrderStatus.fromKey(m['status'] as String),
      cod: (m['cod'] as num).toDouble(),
      weightKg: (m['weightKg'] as num).toDouble(),
      createdAt: (m['createdAt'] as Timestamp).toDate(),
      merchant: MerchantInfo(
        name: merchant['name'] as String,
        code: merchant['code'] as String,
        pickupAddress: merchant['pickupAddress'] as String,
        originCity: merchant['originCity'] as String,
        originWarehouse: merchant['originWarehouse'] as String,
      ),
      customer: CustomerInfo(
        name: customer['name'] as String,
        address: customer['address'] as String,
        email: customer['email'] as String,
        phone: customer['phone'] as String,
        destinationCity: customer['destinationCity'] as String,
        destinationWarehouse: customer['destinationWarehouse'] as String,
      ),
      history: [
        for (final h in _list(m['history']))
          HistoryEvent(
            title: h['title'] as String,
            note: h['note'] as String,
            actorName: h['actorName'] as String,
            actorRole: h['actorRole'] as String,
          ),
      ],
      invoices: [
        for (final i in _list(m['invoices']))
          InvoiceEvent(
            status: i['status'] as String,
            amount: (i['amount'] as num).toDouble(),
            actorName: i['actorName'] as String,
            actorRole: i['actorRole'] as String,
          ),
      ],
      remarks: [
        for (final r in _list(m['remarks']))
          Remark(
            remarkedBy: r['remarkedBy'] as String,
            text: r['text'] as String,
            tags: List<String>.from(r['tags'] as List<dynamic>? ?? const []),
            date: (r['date'] as Timestamp).toDate(),
            readBy: (r['readBy'] as num?)?.toInt() ?? 0,
          ),
      ],
    );
  }

  static Map<String, dynamic> _map(Object? value) =>
      Map<String, dynamic>.from(value as Map);

  static List<Map<String, dynamic>> _list(Object? value) => [
    for (final item in (value as List<dynamic>? ?? const [])) _map(item),
  ];
}
