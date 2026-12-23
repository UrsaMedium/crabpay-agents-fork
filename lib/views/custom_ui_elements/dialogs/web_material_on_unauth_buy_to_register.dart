import 'dart:math' as math;

import 'package:crabpay/core/app_services/app_toast.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_events.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_states.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

const double _dialogActionMinWidth = 100.0;
const double _dialogActionMinHeight = 48.0;

Future<bool?> showWebMaterialOnUnauthBuyToRegister(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) => const _WebMaterialOnUnauthBuyToRegisterDialog(),
  );
}

class _WebMaterialOnUnauthBuyToRegisterDialog extends StatefulWidget {
  const _WebMaterialOnUnauthBuyToRegisterDialog();

  @override
  State<_WebMaterialOnUnauthBuyToRegisterDialog> createState() => _WebMaterialOnUnauthBuyToRegisterDialogState();
}

class _WebMaterialOnUnauthBuyToRegisterDialogState extends State<_WebMaterialOnUnauthBuyToRegisterDialog> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocusNode = FocusNode();

  bool _isSubmitting = false;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _submit() {
    if (_isSubmitting) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final emailError = email.isEmpty || !email.contains('@') ? context.l10n.invalidEmail : null;
    final passwordError = password.isEmpty ? context.l10n.invalidPassword : null;

    if (emailError != null || passwordError != null) {
      setState(() {
        _emailError = emailError;
        _passwordError = passwordError;
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _emailError = null;
      _passwordError = null;
    });
    context.read<AuthBloc>().add(AuthEventRegister(email: email, password: password));
  }

  void _handleAuthState(BuildContext context, AuthState authState) {
    if (authState is AuthStateLoading) {
      return;
    }
    if (authState is AuthStateLoggedIn && !authState.currentUser.isAnonymous) {
      Navigator.of(context).pop(true);
      return;
    }
    if (!mounted) {
      return;
    }
    if (_isSubmitting) {
      setState(() {
        _isSubmitting = false;
      });
    }
    AppToast.show(
      msg: context.l10n.registrationFailed,
      duration: AppToastDuration.long,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final maxWidth = math.min(AppLayoutConfig().maxWidth - 32.0, 460.0);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return BlocListener<AuthBloc, AuthState>(
      listener: _handleAuthState,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        backgroundColor: colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(globalCornerRadius),
          side: BorderSide(color: colorScheme.outline.withValues(alpha: .1)),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: AutofillGroup(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const SizedBox(width: _dialogActionMinHeight),
                      Expanded(
                        child: Text(
                          context.l10n.registerToBuy,
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
                        tooltip: context.l10n.close,
                        constraints: const BoxConstraints(
                          minWidth: _dialogActionMinHeight,
                          minHeight: _dialogActionMinHeight,
                        ),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _emailController,
                    enabled: !_isSubmitting,
                    autocorrect: false,
                    enableSuggestions: false,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    onChanged: (_) {
                      if (_emailError != null) {
                        setState(() {
                          _emailError = null;
                        });
                      }
                    },
                    onSubmitted: (_) => _passwordFocusNode.requestFocus(),
                    decoration: InputDecoration(
                      labelText: context.l10n.email,
                      errorText: _emailError,
                      filled: true,
                      fillColor: colorScheme.surfaceContainerLowest,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      enabledBorder: _inputBorder(
                        colorScheme,
                        hasError: _emailError != null,
                      ),
                      focusedBorder: _inputBorder(
                        colorScheme,
                        hasError: _emailError != null,
                      ),
                      errorBorder: _inputBorder(colorScheme, hasError: true),
                      focusedErrorBorder: _inputBorder(colorScheme, hasError: true),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordController,
                    focusNode: _passwordFocusNode,
                    enabled: !_isSubmitting,
                    autocorrect: false,
                    enableSuggestions: false,
                    obscureText: true,
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    onChanged: (_) {
                      if (_passwordError != null) {
                        setState(() {
                          _passwordError = null;
                        });
                      }
                    },
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: context.l10n.password,
                      errorText: _passwordError,
                      filled: true,
                      fillColor: colorScheme.surfaceContainerLowest,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      enabledBorder: _inputBorder(
                        colorScheme,
                        hasError: _passwordError != null,
                      ),
                      focusedBorder: _inputBorder(
                        colorScheme,
                        hasError: _passwordError != null,
                      ),
                      errorBorder: _inputBorder(colorScheme, hasError: true),
                      focusedErrorBorder: _inputBorder(colorScheme, hasError: true),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: _isSubmitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          disabledBackgroundColor: colorScheme.onSurface.withValues(alpha: .12),
                          disabledForegroundColor: colorScheme.onSurface.withValues(alpha: .38),
                          minimumSize: const Size(_dialogActionMinWidth, _dialogActionMinHeight),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(inRadius)),
                        ),
                        child: _isSubmitting
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.0,
                                  color: colorScheme.primary,
                                ),
                              )
                            : Text(
                                context.l10n.register,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                      ),
                      TextButton(
                        onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
                        style: TextButton.styleFrom(
                          foregroundColor: colorScheme.primary,
                          minimumSize: const Size(_dialogActionMinWidth, _dialogActionMinHeight),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(inRadius)),
                        ),
                        child: Text(context.l10n.dismiss),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _inputBorder(ColorScheme colorScheme, {required bool hasError}) {
    return OutlineInputBorder(
      borderSide: BorderSide(
        color: hasError ? colorScheme.error : colorScheme.primaryFixed,
      ),
      borderRadius: BorderRadius.circular(inRadius),
    );
  }
}
