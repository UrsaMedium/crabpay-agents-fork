/// Centralized image references used across the app.
abstract final class ImageUrl {
  static const String _productBaseUrl = 'https://deviantakuma.com/crabpay/images/products/';

  /// Full remote URL for a product image, given its bare name (e.g. `pubg` → `.../products/pubg.png`).
  static String product(String imageName) => '$_productBaseUrl$imageName.png';

  /// Local placeholder asset used by the admin product-creation flow.
  static const String placeholderAssetPath = 'lib/assets/images/gas-gas-gas.jpg';
}
