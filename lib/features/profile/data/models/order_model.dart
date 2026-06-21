class OrderModel {
  final String orderNumber;
  final int itemCount;
  final double totalPrice;
  final String expectedDeliveryDate;

  OrderModel({
    required this.orderNumber,
    required this.itemCount,
    required this.totalPrice,
    required this.expectedDeliveryDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'orderNumber': orderNumber,
      'itemCount': itemCount,
      'totalPrice': totalPrice,
      'expectedDeliveryDate': expectedDeliveryDate,
    };
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      orderNumber: json['orderNumber'] as String,
      itemCount: json['itemCount'] as int,
      totalPrice: (json['totalPrice'] as num).toDouble(),
      expectedDeliveryDate: json['expectedDeliveryDate'] as String,
    );
  }
}
