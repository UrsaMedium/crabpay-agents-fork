import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/auth_views/password_forgot_view/driver/password_forgot_view_cubit.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialPasswordForgotView extends StatelessWidget {
  final PasswordForgotViewLayout layout;
  final TextEditingController emailController;
  final String? emailError;
  final bool isSubmitting;
  final VoidCallback onSendResetLinkPressed;
  final VoidCallback onBackButtonPressed;
  final VoidCallback onCorrectingCredentials;

  const WebMaterialPasswordForgotView({
    super.key,
    required this.layout,
    required this.emailController,
    this.emailError,
    required this.isSubmitting,
    required this.onSendResetLinkPressed,
    required this.onBackButtonPressed,
    required this.onCorrectingCredentials,
  });

  @override
  Widget build(BuildContext context) {
    final BorderRadius inputBorderRadius = BorderRadius.all(
      Radius.circular(layout.inputCornerRadius),
    );
    final Color emailBorderColor = emailError != null ? context.appColorScheme.error : context.appColorScheme.primaryFixed;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: onBackButtonPressed,
          tooltip: context.l10n.back,
          constraints: const BoxConstraints(minWidth: 48.0, minHeight: 48.0),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: layout.contentPadding,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: layout.contentWidth),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.l10n.resetPassword,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: layout.titleFontSize,
                        fontWeight: FontWeight.w900,
                        color: context.appColorScheme.primary,
                      ),
                    ),
                    SizedBox(height: layout.titleSpacing),
                    Text(
                      context.l10n.resetInstructionsEmail,
                      textAlign: TextAlign.left,
                      style: TextStyle(fontSize: layout.subtitleFontSize),
                    ),
                    SizedBox(height: layout.sectionSpacing),
                    TextField(
                      controller: emailController,
                      autocorrect: false,
                      enableSuggestions: false,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.email],
                      onChanged: (_) => onCorrectingCredentials(),
                      onSubmitted: (_) {
                        if (!isSubmitting) {
                          onSendResetLinkPressed();
                        }
                      },
                      decoration: InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: emailBorderColor),
                          borderRadius: inputBorderRadius,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: emailBorderColor),
                          borderRadius: inputBorderRadius,
                        ),
                        errorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: context.appColorScheme.error),
                          borderRadius: inputBorderRadius,
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: context.appColorScheme.error),
                          borderRadius: inputBorderRadius,
                        ),
                        errorText: emailError,
                        labelText: context.l10n.email,
                        labelStyle: TextStyle(fontSize: layout.subtitleFontSize),
                        filled: true,
                      ),
                    ),
                    SizedBox(height: layout.sectionSpacing),
                    ElevatedButton(
                      onPressed: isSubmitting ? null : onSendResetLinkPressed,
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, layout.buttonMinHeight),
                        padding: layout.buttonPadding,
                        backgroundColor: context.appColorScheme.primary,
                        foregroundColor: context.appColorScheme.onPrimary,
                      ),
                      child: isSubmitting
                          ? SizedBox(
                              width: layout.loadingIndicatorSize,
                              height: layout.loadingIndicatorSize,
                              child: CircularProgressIndicator(
                                strokeWidth: layout.loadingIndicatorStrokeWidth,
                              ),
                            )
                          : Text(
                              context.l10n.sendResetLink,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: layout.buttonFontSize,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
