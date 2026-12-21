enum AppRoutes {
  //root
  root('/', 'root'),
  //
  //User UI
  // Main screen and pages
  home('/home', 'home'),
  store('/store', 'store'),
  storeCategoryView('category/:tag', 'category'),
  cart('/cart', 'cart'),
  support('/support', 'support'),
  supportThread('thread/:threadId', 'supportThread'),
  profileSheet('/profile_sheet', 'profileSheet'),
  settingsSheet('/settings_sheet', 'settingsSheet'),
  itemsOnPaymentSheet('/items_on_payment_sheet', 'itemsOnPaymentSheet'),
  orders('/orders_view', 'orders'),

  // Product View
  productCard('/card_view/:productId/:tag', 'card_view'),

  // Auth
  login('/login_view', 'login'),
  register('register_view', 'register'),
  resetPassword('reset_password_view', 'reset_password');

  final String path;
  final String name;
  const AppRoutes(this.path, this.name);
}
