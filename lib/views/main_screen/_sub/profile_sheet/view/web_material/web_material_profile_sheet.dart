import 'dart:math' as math;

import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/profile_sheet/driver/profile_sheet_cubit.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialProfileSheet extends StatelessWidget {
  final ProfileSheetLayout layout;
  final AppAuthUser user;
  final VoidCallback onSignOutPressed;

  const WebMaterialProfileSheet({
    super.key,
    required this.layout,
    required this.user,
    required this.onSignOutPressed,
  });

  @override
  Widget build(BuildContext context) {
    final safeBottom = math.max(
      layout.contentPadding.bottom,
      MediaQuery.paddingOf(context).bottom + layout.contentPadding.top,
    );
    final resolvedPadding = layout.contentPadding.copyWith(bottom: safeBottom);
    final email = user.email ?? '';

    final emailText = Text(
      email,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      softWrap: true,
      style: TextStyle(fontSize: layout.emailFontSize),
    );

    return Center(
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.sheetWidth),
        child: FrostedContainer(
          width: double.infinity,
          borderRadius: BorderRadius.vertical(top: Radius.circular(layout.topCornerRadius)),
          color: context.appColorScheme.surfaceContainer,
          constraints: BoxConstraints(minHeight: layout.sheetMinHeight),
          padding: resolvedPadding,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.yourProfile,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: layout.titleFontSize,
                              fontWeight: FontWeight.bold,
                              color: context.appColorScheme.primary,
                            ),
                          ),
                          if (email.isNotEmpty)
                            Tooltip(
                              message: email,
                              child: emailText,
                            )
                          else
                            emailText,
                        ],
                      ),
                    ),
                    SizedBox(width: layout.rowSpacing),
                    ElevatedButton(
                      onPressed: onSignOutPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.appColorScheme.primary,
                        foregroundColor: context.appColorScheme.onPrimary,
                        minimumSize: Size(48.0, math.max(48.0, layout.signOutButtonMinHeight)),
                        tapTargetSize: MaterialTapTargetSize.padded,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.logout_outlined),
                          SizedBox(width: layout.buttonIconSpacing),
                          Text(
                            context.l10n.signOut.trim(),
                            style: TextStyle(
                              fontSize: layout.buttonFontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Divider(
                  height: layout.dividerHeight,
                  thickness: layout.dividerThickness,
                  color: context.appColorScheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
