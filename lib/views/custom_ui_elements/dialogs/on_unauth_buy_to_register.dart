import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/dialogs/web_material_on_unauth_buy_to_register.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_events.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_states.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crabpay/core/app_services/app_toast.dart';

Future<bool?> showOnUnauthBuyToRegister(BuildContext context) {
  if (kIsWeb) {
    return showWebMaterialOnUnauthBuyToRegister(context);
  }
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    // TODO(platform-ui): iOS (Cupertino) UI
    return _showMaterialOnUnauthBuyToRegister(context);
  }
  // Material Android UI
  return _showMaterialOnUnauthBuyToRegister(context);
}

Future<bool?> _showMaterialOnUnauthBuyToRegister(BuildContext context) {
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  return showDialog<bool>(
    context: context,
    builder: (context) {
      return BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          if (authState is AuthStateLoggedIn && !authState.currentUser.isAnonymous) {
            return Navigator.pop(context, true);
          }
          if (authState is AuthStateLoggedOut || authState.currentUser.isAnonymous) {
            AppToast.show(
              msg: context.l10n.registrationFailed,
              duration: AppToastDuration.long,
            );
          }
        },
        child: AlertDialog(
          title: Text(
            context.l10n.registerToBuy,
            style: TextStyle(
              color: context.appColorScheme.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: .center,
          ),
          content: SizedBox(
            height: 120,
            child: Column(
              spacing: 8,
              children: [
                TextField(
                  controller: email,
                  autocorrect: false,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: context.appColorScheme.primaryFixed,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(22)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: context.appColorScheme.primaryFixed,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(22)),
                    ),
                    label: Text(context.l10n.email),
                    filled: true,
                  ),
                ),
                TextField(
                  controller: password,
                  autocorrect: false,
                  obscureText: true,
                  keyboardType: TextInputType.visiblePassword,
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: context.appColorScheme.primaryFixed,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(22)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: context.appColorScheme.primaryFixed,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(22)),
                    ),
                    label: Text(context.l10n.password),
                    filled: true,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            SizedBox(
              width: 100.0,
              child: TextButton(
                onPressed: () {
                  context.read<AuthBloc>().add(
                    AuthEventRegister(
                      email: email.text,
                      password: password.text,
                    ),
                  );
                },
                child: Text(context.l10n.register),
              ),
            ),
            SizedBox(
              width: 100.0,
              child: TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(context.l10n.dismiss),
              ),
            ),
          ],
          actionsAlignment: MainAxisAlignment.center,
        ),
      );
    },
  );
}
