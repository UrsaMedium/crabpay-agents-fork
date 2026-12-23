import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/connection_monitoring/inner_monitor/connection_monitor_cubit.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc.dart';
import 'package:crabpay/core/backend/database/product_cart/cart_inner_circle/cart_bloc/cart_bloc_event.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/main_screen/driver/main_screen_cubit.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/views/main_screen/view/material/material_main_screen_view.dart';
import 'package:crabpay/views/main_screen/view/web_material/web_material_main_screen_view.dart';
import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crabpay/core/app_services/app_toast.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class MainScreenDriver extends StatefulWidget {
  final StatefulNavigationShell navigationShell;
  final List<Widget> children;
  const MainScreenDriver({
    super.key,
    required this.navigationShell,
    required this.children,
  });

  @override
  State<MainScreenDriver> createState() => _MainScreenDriverState();
}

class _MainScreenDriverState extends State<MainScreenDriver> {
  late final PageController _pageController;
  late final MainScreenCubit _mainScreenCubit;

  @override
  void initState() {
    _pageController = PageController(
      initialPage: widget.navigationShell.currentIndex,
    );
    _mainScreenCubit = MainScreenCubit(
      globalKey: GlobalKey(),
      authBloc: context.read<AuthBloc>(),
      cartBloc: context.read<CartBloc>(),
      layoutCubit: context.read<AppLayoutCubit>(),
      connectionMonitorCubit: context.read<ConnectionMonitorCubit>(),
      initialPage: widget.navigationShell.currentIndex,
    );
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _mainScreenCubit.close();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MainScreenDriver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_pageController.hasClients &&
        _pageController.page?.round() != widget.navigationShell.currentIndex &&
        !_mainScreenCubit.state.isSyncingByNavBarTap) {
      _mainScreenCubit.onPageSwipe(widget.navigationShell.currentIndex);
      _pageController.animateToPage(
        widget.navigationShell.currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onPageSwiped(int index) {
    if (_mainScreenCubit.state.isSyncingByNavBarTap) return;
    widget.navigationShell.goBranch(index);
    _mainScreenCubit.onPageSwipe(index);
  }

  void _onPageSelected(int index) async {
    if (index == widget.navigationShell.currentIndex) {
      widget.navigationShell.goBranch(index, initialLocation: true);
      return;
    }
    _mainScreenCubit.setSyncByNavBarState(true);
    widget.navigationShell.goBranch(index);
    _mainScreenCubit.onPageSwipe(index);
    if (_pageController.hasClients) {
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
    if (mounted && !_mainScreenCubit.isClosed) {
      _mainScreenCubit.setSyncByNavBarState(false);
    }
  }

  void _onProfileIconPressed({required BuildContext context}) {
    if (_mainScreenCubit.state.isLoggedIn) {
      context.push(AppRoutes.profileSheet.path);
    } else {
      final renderBox = _mainScreenCubit.state.profileIconButtonKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox == null) {
        if (kIsWeb) {
          context.push(AppRoutes.login.path);
        } else {
          AppToast.show(msg: context.l10n.loginButtonError);
        }
        return;
      }
      final position = renderBox.localToGlobal(Offset.zero);
      final centerOffset = Offset(
        position.dx + (renderBox.size.width / 2),
        position.dy + (renderBox.size.height / 2),
      );
      context.push(AppRoutes.login.path, extra: centerOffset);
    }
  }

  void _onOrdersPressed(BuildContext context) {
    context.push(AppRoutes.orders.path);
  }

  void _onSettingsPressed(BuildContext context) {
    context.push(AppRoutes.settingsSheet.path);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _mainScreenCubit,
      child: BlocListener<MainScreenCubit, MainScreenState>(
        listenWhen: (previous, current) => current.page != previous.page,
        listener: (context, state) {
          if (state.currentUser != null) {
            switch (state.page) {
              case 0:
                break;
              case 1:
                break;
              case 2:
                context.read<CartBloc>().add(
                  CartEventFetchCartItems(
                    userId: context.read<AuthBloc>().state.currentUser.id,
                  ),
                );
                break;
              case 3:
                break;
              default:
            }
          }
        },
        child: Builder(
          builder: (context) {
            if (kIsWeb) {
              return WebMaterialMainScreenView(
                navigationShell: widget.navigationShell,
                onPageSelected: (index) => _onPageSelected(index),
                onPageSwiped: (index) => _onPageSwiped(index),
                onProfileIconPressed: () => _onProfileIconPressed(context: context),
                pageController: _pageController,
                pages: widget.children,
                onOrdersPressed: () => _onOrdersPressed(context),
                onSettingsPressed: () => _onSettingsPressed(context),
              );
            }

            final materialAndroidView = MaterialMainScreenView(
              navigationShell: widget.navigationShell,
              onPageSelected: (index) => _onPageSelected(index),
              onPageSwiped: (index) => _onPageSwiped(index),
              onProfileIconPressed: () => _onProfileIconPressed(context: context),
              pageController: _pageController,
              pages: widget.children,
              onOrdersPressed: () => _onOrdersPressed(context),
              onSettingsPressed: () => _onSettingsPressed(context),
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
    );
  }
}
