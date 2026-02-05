class Sale {
  final int? id;
  final DateTime date;
  final String saleType; // Course / Physical / File
  final String customer;
  final String product;
  final String channel; // Etsy / Selly / Shopify
  final double revenue;
  final int quantity;

  const Sale({
    this.id,
    required this.date,
    required this.saleType,
    required this.customer,
    required this.product,
    required this.channel,
    required this.revenue,
    required this.quantity,
  });

  String get yyyyMmDd =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
