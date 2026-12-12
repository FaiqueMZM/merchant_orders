class OrderStats {
  const OrderStats({required this.count, required this.totalDeliveryCharge});

  final int count;
  final double totalDeliveryCharge;

  factory OrderStats.fromJson(Map<String, dynamic> json) => OrderStats(
    count: (json['count'] as num).toInt(),
    totalDeliveryCharge: (json['totalDeliveryCharge'] as num).toDouble(),
  );
}

class FinanceStats {
  const FinanceStats({
    required this.invoiceValue,
    required this.pendingInvoice,
    required this.paidInvoiceValue,
    required this.approvedInvoice,
  });

  final double invoiceValue;
  final double pendingInvoice;
  final double paidInvoiceValue;
  final double approvedInvoice;

  factory FinanceStats.fromJson(Map<String, dynamic> json) => FinanceStats(
    invoiceValue: (json['invoiceValue'] as num).toDouble(),
    pendingInvoice: (json['pendingInvoice'] as num).toDouble(),
    paidInvoiceValue: (json['paidInvoiceValue'] as num).toDouble(),
    approvedInvoice: (json['approvedInvoice'] as num).toDouble(),
  );
}

class StatusStat {
  const StatusStat({
    required this.key,
    required this.label,
    required this.orders,
    required this.deliveryCharge,
    required this.ratio,
  });

  final String key;
  final String label;
  final int orders;
  final double deliveryCharge;
  final double ratio;

  factory StatusStat.fromJson(Map<String, dynamic> json) => StatusStat(
    key: json['key'] as String,
    label: json['label'] as String,
    orders: (json['orders'] as num).toInt(),
    deliveryCharge: (json['deliveryCharge'] as num).toDouble(),
    ratio: (json['ratio'] as num).toDouble(),
  );
}

class DashboardSummary {
  const DashboardSummary({
    required this.orders,
    required this.finance,
    required this.statuses,
  });

  final OrderStats orders;
  final FinanceStats finance;
  final List<StatusStat> statuses;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) =>
      DashboardSummary(
        orders: OrderStats.fromJson(json['orders'] as Map<String, dynamic>),
        finance: FinanceStats.fromJson(json['finance'] as Map<String, dynamic>),
        statuses: (json['statuses'] as List<dynamic>)
            .map((e) => StatusStat.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
