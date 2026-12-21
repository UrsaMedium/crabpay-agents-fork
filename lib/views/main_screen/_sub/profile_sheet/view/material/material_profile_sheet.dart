import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/profile_sheet/driver/profile_sheet_cubit.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class MaterialProfileSheet extends StatelessWidget {
  final ProfileSheetLayout layout;
  final VoidCallback onSignOutPressed;
  final AppAuthUser user;
  const MaterialProfileSheet({
    super.key,
    required this.layout,
    required this.user,
    required this.onSignOutPressed,
  });

  @override
  Widget build(BuildContext context) {
    final email = user.email ?? '';
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    return Center(
      heightFactor: 1.0,
      child: SizedBox(
        width: layout.sheetWidth,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: FrostedContainer(
            borderRadius: BorderRadius.vertical(top: Radius.circular(layout.topCornerRadius)),
            color: context.appColorScheme.surfaceContainer,
            constraints: BoxConstraints(minHeight: layout.sheetMinHeight),
            padding: layout.contentPadding,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: .min,
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    margin: EdgeInsets.only(bottom: layout.rowSpacing),
                    decoration: BoxDecoration(
                      color: context.appColorScheme.onSurfaceVariant.withValues(alpha: .4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.yourProfile,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: layout.titleFontSize,
                                fontWeight: FontWeight.bold,
                                color: context.appColorScheme.primary,
                              ),
                            ),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: layout.emailFontSize),
                                  ),
                                ),
                                if (email.isNotEmpty)
                                  IconButton(
                                    tooltip: context.l10n.copy,
                                    visualDensity: VisualDensity.compact,
                                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                                    iconSize: 18,
                                    onPressed: () async {
                                      await Clipboard.setData(ClipboardData(text: email));
                                      if (context.mounted) {
                                        showAppFeedback(context, context.l10n.copied);
                                      }
                                    },
                                    icon: const Icon(Icons.copy_rounded),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: layout.rowSpacing),
                      ElevatedButton(
                        onPressed: onSignOutPressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.appColorScheme.primary,
                          foregroundColor: context.appColorScheme.onPrimary,
                          minimumSize: Size(0, layout.signOutButtonMinHeight),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.logout_outlined),
                            SizedBox(width: layout.buttonIconSpacing),
                            Text(
                              context.l10n.signOut.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: layout.buttonFontSize,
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
      ),
    );
  }
}
