import 'package:crabpay/views/custom_ui_elements/utilities/custom_faster_page_scroll_physics.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/main_screen/driver/main_screen_cubit.dart';
import 'package:crabpay/views/main_screen/view/material/material_app_nav_bar.dart';
import 'package:crabpay/views/main_screen/view/material/material_main_screen_custom_app_bar.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MaterialMainScreenView extends StatefulWidget {
  final StatefulNavigationShell navigationShell;
  final VoidCallback onProfileIconPressed;
  final VoidCallback onOrdersPressed;
  final VoidCallback onSettingsPressed;
  final VoidCallback? onRefreshPressed;
  final Function(int) onPageSelected;
  final Function(int) onPageSwiped;
  final PageController pageController;
  final List<Widget> pages;
  const MaterialMainScreenView({
    super.key,
    required this.onProfileIconPressed,
    required this.onPageSelected,
    required this.pageController,
    required this.onPageSwiped,
    required this.pages,
    required this.onOrdersPressed,
    required this.onSettingsPressed,
    this.onRefreshPressed,
    required this.navigationShell,
  });

  @override
  State<MaterialMainScreenView> createState() => _MaterialMainScreenViewState();
}

class _MaterialMainScreenViewState extends State<MaterialMainScreenView> {
  /// Shared by the app bar and the nav bar so both persistent surfaces reuse a
  /// single blur pass. The [PageView] stays outside this group: tab content
  /// paints before the chrome and must not leak into the shared backdrop.
  final BackdropKey _shellBackdropKey = BackdropKey();

  @override
  Widget build(BuildContext context) {
    final appBarPreferredHeight = context.select<MainScreenCubit, double>(
      (cubit) => cubit.state.layout.appBarPreferredHeight,
    );
    return Scaffold(
      appBar: MaterialMainScreenCustomAppBar(
        height: appBarPreferredHeight,
        backdropKey: _shellBackdropKey,
        onRefreshPressed: widget.onRefreshPressed,
        onSettingsPressed: widget.onSettingsPressed,
        onOrdersPressed: widget.onOrdersPressed,
        onProfileIconPressed: widget.onProfileIconPressed,
      ),
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          PageView(
            controller: widget.pageController,
            onPageChanged: widget.onPageSwiped,
            physics: kIsWeb ? const NeverScrollableScrollPhysics() : const CustomFasterPageScrollPhysics(),
            children: widget.pages,
          ),
        ],
      ),
      bottomNavigationBar: FrostedBackdropGroup(
        backdropKey: _shellBackdropKey,
        child: MaterialAppNavBar(onTap: widget.onPageSelected),
      ),
    );
  }
}
