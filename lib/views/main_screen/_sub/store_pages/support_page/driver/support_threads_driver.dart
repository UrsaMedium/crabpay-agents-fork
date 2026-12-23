import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_events.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_bloc.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_event.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_state.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/driver/support_threads_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/view/material/material_support_threads_view.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/view/web_material/web_material_support_threads_view.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SupportThreadsDriver extends StatefulWidget {
  static final routeName = AppRoutes.support.name;
  const SupportThreadsDriver({super.key});

  @override
  State<SupportThreadsDriver> createState() => _SupportThreadsDriverState();
}

class _SupportThreadsDriverState extends State<SupportThreadsDriver> with AutomaticKeepAliveClientMixin {
  late final SupportThreadsCubit _supportThreadsCubit;
  late final ChatBloc _chatBloc;
  late final AuthBloc _authBloc;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    _chatBloc = context.read<ChatBloc>();
    _authBloc = context.read<AuthBloc>();
    _supportThreadsCubit = SupportThreadsCubit(
      chatBloc: _chatBloc,
      authBloc: _authBloc,
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    super.initState();
  }

  @override
  void dispose() {
    _supportThreadsCubit.close();
    super.dispose();
  }

  void _initializeThread() {
    if (!_authBloc.state.currentUser.hasActiveSession) return;
    if (_chatBloc.state.status == ChatStates.loading) return;
    _chatBloc.add(
      ChatEventInitializeThread(userId: _authBloc.state.currentUser.id),
    );
  }

  void _onThreadPressed(BuildContext context, SupportThreadItem thread) {
    if (!_authBloc.state.currentUser.hasActiveSession) return;
    _initializeThread();
    context.goNamed(AppRoutes.supportThread.name, extra: thread.title);
  }

  void _onStartChatPressed(BuildContext context) {
    if (!_authBloc.state.currentUser.hasActiveSession) return;
    _initializeThread();
    context.goNamed(AppRoutes.supportThread.name);
  }

  void _onRetry() {
    if (!_authBloc.state.currentUser.hasActiveSession) {
      _authBloc.add(const AuthEventInitialize());
      return;
    }
    _initializeThread();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider.value(
      value: _supportThreadsCubit,
      child: Builder(
        builder: (context) {
          if (kIsWeb) {
            return WebMaterialSupportThreadsView(
              onThreadPressed: (thread) => _onThreadPressed(context, thread),
              onStartChatPressed: () => _onStartChatPressed(context),
              onRetry: _onRetry,
            );
          }

          final materialAndroidView = MaterialSupportThreadsView(
            onThreadPressed: (thread) => _onThreadPressed(context, thread),
            onStartChatPressed: () => _onStartChatPressed(context),
            onRetry: _onRetry,
          );

          if (defaultTargetPlatform == TargetPlatform.iOS) {
            // TODO(platform-ui): iOS (Cupertino) UI
            return materialAndroidView;
          }
          // Material Android UI
          return materialAndroidView;
        },
      ),
    );
  }
}
