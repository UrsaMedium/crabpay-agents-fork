/// Centralized image references used across the app.
abstract final class ImageUrl {
  static const String _productLargeUrl = 'https://deviantakuma.com/crabpay/images/products/large/';
  static const String _productSmallUrl = 'https://deviantakuma.com/crabpay/images/products/small/';
  static const String _productTinyUrl = 'https://deviantakuma.com/crabpay/images/products/tiny/';

  /// Full remote URL for a product image, given its bare name (e.g. `pubg` → `.../products/pubg.png`).
  static String productLarge(String imageName) => '$_productLargeUrl$imageName.webp';
  static String productSmall(String imageName) => '$_productSmallUrl$imageName.webp';
  static String productTiny(String imageName) => '$_productTinyUrl$imageName.webp';

  /// Local placeholder asset used by the admin product-creation flow.
  static const String placeholderAssetPath = 'lib/assets/images/gas-gas-gas.jpg';
}
