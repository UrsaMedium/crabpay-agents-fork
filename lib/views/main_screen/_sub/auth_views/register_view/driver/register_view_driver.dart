import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_events.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_states.dart';
import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/main_screen/_sub/auth_views/register_view/driver/register_view_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/auth_views/register_view/view/material_register_view.dart';
import 'package:crabpay/views/main_screen/_sub/auth_views/register_view/view/web_material_register_view.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crabpay/core/app_services/app_toast.dart';
import 'package:go_router/go_router.dart';

class RegisterViewDriver extends StatefulWidget {
  static final routeName = AppRoutes.register.name;
  const RegisterViewDriver({super.key});

  @override
  State<RegisterViewDriver> createState() => _RegisterViewDriverState();
}

class _RegisterViewDriverState extends State<RegisterViewDriver> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final RegisterViewCubit _registerViewCubit;

  @override
  void initState() {
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _registerViewCubit = RegisterViewCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    super.initState();
  }

  @override
  void dispose() {
    _registerViewCubit.close();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _registerViewCubit,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          if (authState is AuthStateLoggedIn) {
            context.go(AppRoutes.home.path);
          }
          if (authState is AuthStateLoggedOut) {
            AppToast.show(
              msg: context.l10n.registrationFailedDetailed(authState.bloodyAuthException.toString()),
              duration: AppToastDuration.long,
            );
            context.read<RegisterViewCubit>().setErrors(
              emailError: context.l10n.invalidEmailOrPassword,
              passwordError: context.l10n.invalidEmailOrPassword,
            );
          }
        },
        child: Builder(
          builder: (context) {
            final layout = context.select<RegisterViewCubit, RegisterViewLayout>(
              (cubit) => cubit.state.layout,
            );
            final isSubmitting = context.select<RegisterViewCubit, bool>(
              (cubit) => cubit.state.isSubmitting,
            );
            final emailError = context.select<RegisterViewCubit, String?>(
              (cubit) => cubit.state.emailError,
            );
            final passwordError = context.select<RegisterViewCubit, String?>(
              (cubit) => cubit.state.passwordError,
            );

            void onRegistering() {
              context.read<RegisterViewCubit>().validateAndSubmit(
                email: _emailController.text,
                password: _passwordController.text,
                invalidEmailMessage: context.l10n.invalidEmail,
                invalidPasswordMessage: context.l10n.invalidPassword,
                onValid: ((email, password) {
                  context.read<AuthBloc>().add(
                    AuthEventRegister(email: email, password: password),
                  );
                }),
              );
            }

            void onBackButtonPressed() {
              if (GoRouter.of(context).canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.login.path);
              }
            }

            void onCorrectingCredentials() {
              context.read<RegisterViewCubit>().clearErrors();
            }

            if (kIsWeb) {
              return WebMaterialRegisterView(
                layout: layout,
                emailController: _emailController,
                passwordController: _passwordController,
                isSubmitting: isSubmitting,
                emailError: emailError,
                passwordError: passwordError,
                onBackButtonPressed: onBackButtonPressed,
                onCorrectingCredentials: onCorrectingCredentials,
                onRegistering: onRegistering,
              );
            }

            final materialAndroidView = MaterialRegisterView(
              layout: layout,
              emailController: _emailController,
              passwordController: _passwordController,
              isSubmitting: isSubmitting,
              emailError: emailError,
              passwordError: passwordError,
              onBackButtonPressed: onBackButtonPressed,
              onCorrectingCredentials: onCorrectingCredentials,
              onRegistering: onRegistering,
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
