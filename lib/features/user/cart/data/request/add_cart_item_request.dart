class AddCartItemRequest {
  final String productId;
  final String variantId;
  final int quantity;
  final Map<String, double>? customMeasurements;

  const AddCartItemRequest({
    required this.productId,
    required this.variantId,
    required this.quantity,
    this.customMeasurements,
  });

  Map<String, dynamic> toBody() {
    final body = <String, dynamic>{
      'productId': productId,
      'variantId': variantId,
      'quantity': quantity,
    };
    if (customMeasurements != null && customMeasurements!.isNotEmpty) {
      body['customMeasurements'] = customMeasurements;
    }
    return body;
  }
}
