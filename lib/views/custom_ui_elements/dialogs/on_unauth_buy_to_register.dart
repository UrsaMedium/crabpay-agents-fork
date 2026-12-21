import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_events.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_states.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:flutter/services.dart' show TextInput;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<bool?> showOnUnauthBuyToRegister(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) => const _RegisterToBuyDialog(),
  );
}

class _RegisterToBuyDialog extends StatefulWidget {
  const _RegisterToBuyDialog();

  @override
  State<_RegisterToBuyDialog> createState() => _RegisterToBuyDialogState();
}

class _RegisterToBuyDialogState extends State<_RegisterToBuyDialog> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _emailError;
  String? _passwordError;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    if (_emailError != null || _passwordError != null) {
      setState(() {
        _emailError = null;
        _passwordError = null;
      });
    }
  }

  void _submit() {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _emailError = email.isEmpty ? context.l10n.fieldCannotBeEmpty : null;
        _passwordError = password.isEmpty ? context.l10n.fieldCannotBeEmpty : null;
      });
      return;
    }
    TextInput.finishAutofillContext();
    context.read<AuthBloc>().add(AuthEventRegister(email: email, password: password));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => previous != current,
      listener: (context, authState) {
        if (authState is AuthStateLoggedIn && !authState.currentUser.isAnonymous) {
          Navigator.of(context).pop(true);
          return;
        }
        if (authState is AuthStateLoggedOut && authState.bloodyAuthException != null) {
          showAppFeedback(context, context.l10n.registrationFailed, isError: true);
        }
      },
      builder: (context, authState) {
        final isSubmitting = authState is AuthStateLoading;
        final border = OutlineInputBorder(
          borderSide: BorderSide(color: context.appColorScheme.primaryFixed),
          borderRadius: const BorderRadius.all(Radius.circular(22)),
        );
        return AlertDialog(
          scrollable: true,
          insetPadding: const EdgeInsets.all(16),
          title: Text(
            context.l10n.registerToBuy,
            style: TextStyle(
              color: context.appColorScheme.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: .center,
          ),
          content: AutofillGroup(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                TextField(
                  controller: _email,
                  autocorrect: false,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  style: const TextStyle(fontSize: 16),
                  onChanged: (_) => _onFieldChanged(),
                  decoration: InputDecoration(
                    enabledBorder: border,
                    focusedBorder: border,
                    errorText: _emailError,
                    label: Text(context.l10n.email),
                    filled: true,
                  ),
                ),
                TextField(
                  controller: _password,
                  autocorrect: false,
                  obscureText: _obscurePassword,
                  keyboardType: TextInputType.visiblePassword,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  style: const TextStyle(fontSize: 16),
                  onSubmitted: (_) => isSubmitting ? null : _submit(),
                  onChanged: (_) => _onFieldChanged(),
                  decoration: InputDecoration(
                    enabledBorder: border,
                    focusedBorder: border,
                    errorText: _passwordError,
                    label: Text(context.l10n.password),
                    filled: true,
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword ? context.l10n.showPassword : context.l10n.hidePassword,
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
              onPressed: isSubmitting ? null : _submit,
              child: isSubmitting
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(context.l10n.register),
            ),
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
              onPressed: isSubmitting ? null : () => Navigator.of(context).pop(false),
              child: Text(context.l10n.dismiss),
            ),
          ],
          actionsAlignment: MainAxisAlignment.center,
        );
      },
    );
  }
}
