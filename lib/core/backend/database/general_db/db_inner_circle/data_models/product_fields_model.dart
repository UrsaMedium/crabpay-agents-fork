class ProductField {
  final String id;
  final String productId;
  final int orderToDisplay;
  final String fieldName;
  final String fieldNameRu;
  bool isPriceImage;
  final String handler;
  final String? fieldDescriptionRu;
  final String? fieldDescriptionEng;
  Map<String, double>? priceImages;
  final Map<String, String>? fieldInputList;

  ProductField({
    required this.id,
    required this.productId,
    required this.orderToDisplay,
    required this.fieldName,
    required this.fieldNameRu,
    required this.handler,
    this.fieldDescriptionRu,
    this.fieldDescriptionEng,
    this.priceImages,
    this.fieldInputList,
    required this.isPriceImage,
  });

  set makeThemImage(bool isItThough) => isPriceImage = isItThough;

  set giveImageToAttributes(Map<String, double> pricaImage) => priceImages = pricaImage;

  factory ProductField.intial() => ProductField(
    id: '',
    productId: '',
    orderToDisplay: 0,
    fieldName: '',
    fieldNameRu: '',
    handler: '',
    isPriceImage: false,
  );
}
