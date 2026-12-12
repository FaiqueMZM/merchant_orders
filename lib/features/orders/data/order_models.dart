import 'order_status.dart';

class MerchantInfo {
  const MerchantInfo({
    required this.name,
    required this.code,
    required this.pickupAddress,
    required this.originCity,
    required this.originWarehouse,
  });

  final String name;
  final String code;
  final String pickupAddress;
  final String originCity;
  final String originWarehouse;
}

class CustomerInfo {
  const CustomerInfo({
    required this.name,
    required this.address,
    required this.email,
    required this.phone,
    required this.destinationCity,
    required this.destinationWarehouse,
  });

  final String name;
  final String address;
  final String email;
  final String phone;
  final String destinationCity;
  final String destinationWarehouse;
}

class HistoryEvent {
  const HistoryEvent({
    required this.title,
    required this.note,
    required this.actorName,
    required this.actorRole,
  });

  final String title;
  final String note;
  final String actorName;
  final String actorRole;
}

class InvoiceEvent {
  const InvoiceEvent({
    required this.status,
    required this.amount,
    required this.actorName,
    required this.actorRole,
  });

  final String status;
  final double amount;
  final String actorName;
  final String actorRole;
}

class Remark {
  const Remark({
    required this.remarkedBy,
    required this.text,
    required this.tags,
    required this.date,
    required this.readBy,
  });

  final String remarkedBy;
  final String text;
  final List<String> tags;
  final DateTime date;
  final int readBy;
}

class Order {
  const Order({
    required this.code,
    required this.status,
    required this.cod,
    required this.weightKg,
    required this.createdAt,
    required this.merchant,
    required this.customer,
    required this.history,
    required this.invoices,
    required this.remarks,
  });

  final String code;
  final OrderStatus status;
  final double cod;
  final double weightKg;
  final DateTime createdAt;
  final MerchantInfo merchant;
  final CustomerInfo customer;
  final List<HistoryEvent> history; 
  final List<InvoiceEvent> invoices; 
  final List<Remark> remarks;

  Order copyWith({OrderStatus? status, List<Remark>? remarks}) => Order(
    code: code,
    status: status ?? this.status,
    cod: cod,
    weightKg: weightKg,
    createdAt: createdAt,
    merchant: merchant,
    customer: customer,
    history: history,
    invoices: invoices,
    remarks: remarks ?? this.remarks,
  );
}
