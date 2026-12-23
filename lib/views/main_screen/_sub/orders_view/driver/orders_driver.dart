import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_bloc.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_event.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_state.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc_event.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/crab_order_model.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/orders_dialogs.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/material/delivery_pages/material_delivered_orders_page.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/material/delivery_pages/material_not_delivered_orders_page.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/material/main_orders_view/material_orders_view.dart';
import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/material/search/material_searched_orders_page.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/delivery_pages/web_material_delivered_orders_page.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/delivery_pages/web_material_not_delivered_orders_page.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/main_orders_view/web_material_orders_view.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/view/web_material/search/web_material_searched_orders_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';

class OrdersViewDriver extends StatefulWidget {
  const OrdersViewDriver({super.key});

  @override
  State<OrdersViewDriver> createState() => _OrdersViewDriverState();
}

class _OrdersViewDriverState extends State<OrdersViewDriver> {
  late final OrdersViewCubit _ordersViewCubit;
  late final PageController _pageController;

  @override
  void initState() {
    _ordersViewCubit = OrdersViewCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
      chatBloc: context.read<ChatBloc>(),
      cartBloc: context.read<CartBloc>(),
      products: context.read<DatabaseBloc>().state.products ?? [],
    );
    context.read<CartBloc>().add(CartEventFlushOrders());
    context.read<CartBloc>().add(
      CartEventFetchNotDeliveredOrders(
        userId: context.read<AuthBloc>().state.currentUser.id,
        pageToken: context.read<CartBloc>().state.notDeliveredOrders?.nextPageToken,
      ),
    );
    context.read<CartBloc>().add(
      CartEventFetchDeliveredOrders(
        userId: context.read<AuthBloc>().state.currentUser.id,
        pageToken: context.read<CartBloc>().state.deliveredOrders?.nextPageToken,
      ),
    );
    _pageController = PageController(initialPage: 0);
    super.initState();
  }

  @override
  void dispose() {
    _ordersViewCubit.close();
    _pageController.dispose();
    super.dispose();
  }

  Widget _pageBuilder({
    required BuildContext context,
    required int index,
    required OrdersViewLayout layout,
  }) {
    Widget result;
    if (index == 0) {
      if (kIsWeb) {
        result = WebMaterialNotDeliveredOrdersPage(
          layout: layout,
          onLoadMoreNotDeliveredOrders: () => _onLoadMoreNotDeliveredOrders(context),
          onSupportSendMessagePressed: (message) => _onSupportSendMessagePressed(context, message),
          onOpenCardDetails: (p0) => _onOpenCardDetails(context, p0),
        );
      } else {
        final materialAndroidView = MaterialNotDeliveredOrdersPage(
          layout: layout,
          onLoadMoreNotDeliveredOrders: () => _onLoadMoreNotDeliveredOrders(context),
          onSupportSendMessagePressed: (message) => _onSupportSendMessagePressed(context, message),
          onOpenCardDetails: (p0) => _onOpenCardDetails(context, p0),
        );
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          // TODO(platform-ui): iOS (Cupertino) UI
          result = materialAndroidView;
        } else {
          // Material Android UI
          result = materialAndroidView;
        }
      }
    } else if (index == 1) {
      if (kIsWeb) {
        result = WebMaterialDeliveredOrdersPage(
          layout: layout,
          onLoadMoreDeliveredOrders: () => _onLoadMoreDeliveredOrders(context),
          onSupportSendMessagePressed: (message) => _onSupportSendMessagePressed(context, message),
          onOpenCardDetails: (p0) => _onOpenCardDetails(context, p0),
        );
      } else {
        final materialAndroidView = MaterialDeliveredOrdersPage(
          layout: layout,
          onLoadMoreDeliveredOrders: () => _onLoadMoreDeliveredOrders(context),
          onSupportSendMessagePressed: (message) => _onSupportSendMessagePressed(context, message),
          onOpenCardDetails: (p0) => _onOpenCardDetails(context, p0),
        );
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          // TODO(platform-ui): iOS (Cupertino) UI
          result = materialAndroidView;
        } else {
          // Material Android UI
          result = materialAndroidView;
        }
      }
    } else {
      if (kIsWeb) {
        result = WebMaterialSearchedOrdersPage(
          layout: layout,
          onLoadMoreSearchedOrders: (p0, p1, p2) => _onLoadMoreSearchedOrders(
            context: context,
            fromDate: p0,
            toDate: p1,
            orderId: p2,
          ),
          onSupportSendMessagePressed: (message) => _onSupportSendMessagePressed(context, message),
          onOpenCardDetails: (p0) => _onOpenCardDetails(context, p0),
        );
      } else {
        final materialAndroidView = MaterialSearchedOrdersPage(
          layout: layout,
          onLoadMoreSearchedOrders: (p0, p1, p2) => _onLoadMoreSearchedOrders(
            context: context,
            fromDate: p0,
            toDate: p1,
            orderId: p2,
          ),
          onSupportSendMessagePressed: (message) => _onSupportSendMessagePressed(context, message),
          onOpenCardDetails: (p0) => _onOpenCardDetails(context, p0),
        );
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          // TODO(platform-ui): iOS (Cupertino) UI
          result = materialAndroidView;
        } else {
          // Material Android UI
          result = materialAndroidView;
        }
      }
    }
    return result;
  }

  void _onPageSwiped(int index) {
    if (_ordersViewCubit.state.isSyncingPages) return;
    _ordersViewCubit.setPage(index);
  }

  void _onPageSelected(int index) async {
    _ordersViewCubit.setSyncingState(true);
    _ordersViewCubit.setPage(index);
    if (_pageController.hasClients) {
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
    if (mounted && !_ordersViewCubit.isClosed) {
      _ordersViewCubit.setSyncingState(false);
    }
  }

  void _onLoadMoreNotDeliveredOrders(BuildContext context) {
    _ordersViewCubit.setLoadingState(true);
    context.read<CartBloc>().add(
      CartEventFetchNotDeliveredOrders(
        userId: context.read<AuthBloc>().state.currentUser.id,
        pageToken: context.read<CartBloc>().state.notDeliveredOrders?.nextPageToken,
      ),
    );
  }

  void _onLoadMoreDeliveredOrders(BuildContext context) {
    _ordersViewCubit.setLoadingState(true);
    context.read<CartBloc>().add(
      CartEventFetchDeliveredOrders(
        userId: context.read<AuthBloc>().state.currentUser.id,
        pageToken: context.read<CartBloc>().state.deliveredOrders?.nextPageToken,
      ),
    );
  }

  void _onLoadMoreSearchedOrders({
    required BuildContext context,
    DateTime? fromDate,
    DateTime? toDate,
    String? orderId,
    bool resetPagination = false,
  }) {
    _ordersViewCubit.setLoadingState(true);
    context.read<CartBloc>().add(
      CartEventFetchSearchedOrders(
        userId: context.read<AuthBloc>().state.currentUser.id,
        pageToken: resetPagination ? null : context.read<CartBloc>().state.searchedOrders?.nextPageToken,
        fromDate: fromDate,
        toDate: toDate,
        orderId: orderId,
      ),
    );
  }

  void _onSearchBarPressed(BuildContext context) async {
    final dateRange = await showOrdersDateRangePickerDialog(
      context: context,
      layout: _ordersViewCubit.state.layout,
    );
    if (dateRange?.startDate != null && dateRange?.endDate != null && context.mounted) {
      _ordersViewCubit.setSearchFilterParameters(
        dateRange?.startDate,
        dateRange?.endDate,
      );
      context.read<CartBloc>().add(CartEventFlushSearchedOrders());
      _onLoadMoreSearchedOrders(
        context: context,
        fromDate: dateRange?.startDate,
        toDate: dateRange?.endDate,
        resetPagination: true,
      );
    }
  }

  void _changeSearchState(BuildContext context) {
    _ordersViewCubit.setSearchingState(!_ordersViewCubit.state.isSerchOpen);
    context.read<CartBloc>().add(CartEventFlushSearchedOrders());
  }

  void _onBackButtonPressed(BuildContext context) {
    context.read<CartBloc>().add(CartEventFlushOrders());
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home.path);
    }
  }

  void _onSupportSendMessagePressed(BuildContext context, String message) {
    _ordersViewCubit.setSupportMessageStateTrue();
    context.read<ChatBloc>().add(
      ChatEventSendShadowMessage(
        content: '',
        senderId: context.read<AuthBloc>().state.currentUser.id,
        shadowContent: message,
      ),
    );
  }

  void _onOpenCardDetails(BuildContext context, CrabOrder order) async {
    await showOrdersOrderDetailsDialog(
      context: context,
      order: order,
      layout: _ordersViewCubit.state.layout,
      onSupportSendMessagePressed: (message) => _onSupportSendMessagePressed(context, message),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        !Navigator.of(context).canPop() ? context.go(AppRoutes.home.path) : context.pop();
      },
      child: BlocProvider.value(
        value: _ordersViewCubit,
        child: BlocListener<ChatBloc, ChatState>(
          listenWhen: (previous, current) => current.status == ChatStates.shadowMessageSent,
          listener: (context, state) {
            context.go(AppRoutes.support.path);
          },
          child: Builder(
            builder: (context) {
              final layout = context.select<OrdersViewCubit, OrdersViewLayout>(
                (cubit) => cubit.state.layout,
              );

              if (kIsWeb) {
                return WebMaterialOrdersView(
                  layout: layout,
                  onBackButtonPressed: () => _onBackButtonPressed(context),
                  pageBuilder: (context, index) => _pageBuilder(
                    context: context,
                    index: index,
                    layout: layout,
                  ),
                  onPageSwiped: (index) => _onPageSwiped(index),
                  pageController: _pageController,
                  onPageSelected: (index) => _onPageSelected(index),
                  changeSearchState: () => _changeSearchState(context),
                  onSearchBarPressed: () => _onSearchBarPressed(context),
                );
              }

              final materialAndroidView = MaterialOrdersView(
                layout: layout,
                onBackButtonPressed: () => _onBackButtonPressed(context),
                pageBuilder: (context, index) => _pageBuilder(
                  context: context,
                  index: index,
                  layout: layout,
                ),
                onPageSwiped: (index) => _onPageSwiped(index),
                pageController: _pageController,
                onPageSelected: (index) => _onPageSelected(index),
                changeSearchState: () => _changeSearchState(context),
                onSearchBarPressed: () => _onSearchBarPressed(context),
              );

              if (defaultTargetPlatform == TargetPlatform.iOS) {
                // TODO(platform-ui): iOS (Cupertino) UI
                return materialAndroidView;
              }
              // Material Android UI
              return materialAndroidView;
            },
          ),
        ),
      ),
    );
  }
}
