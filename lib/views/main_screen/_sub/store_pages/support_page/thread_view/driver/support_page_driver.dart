import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_states.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_bloc.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_event.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_state.dart';
import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/core/app_routes/navigation_helpers.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/bottom_inset_watcher/bottom_inset_watcher_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/thread_view/material_support_page_view.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SupportPageDriver extends StatefulWidget {
  static final routeName = AppRoutes.supportThread.name;
  final String threadId;
  final String? threadTitle;
  const SupportPageDriver({super.key, this.threadId = '', this.threadTitle});

  @override
  State<SupportPageDriver> createState() => _SupportPageDriverState();
}

class _SupportPageDriverState extends State<SupportPageDriver> {
  late final SupportPageCubit _supportPageCubit;
  late final ChatBloc _chatBloc;
  late final ScrollController _scrollController;
  late final TextEditingController _messageInputController;
  bool _canPop = false;
  bool _hasClosedThread = false;

  @override
  void initState() {
    _chatBloc = context.read<ChatBloc>();
    _scrollController = ScrollController();
    _messageInputController = TextEditingController();
    final authBloc = context.read<AuthBloc>();
    _supportPageCubit = SupportPageCubit(
      user: authBloc.state.currentUser,
      authBloc: authBloc,
      chatBloc: _chatBloc,
      scrollController: _scrollController,
      textEdditingController: _messageInputController,
      layoutCubit: context.read<AppLayoutCubit>(),
      bottomInsetWatcher: context.read<BottomInsetWatcherCubit>(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _openThreadIfNeeded());
    super.initState();
  }

  void _openThreadIfNeeded() {
    if (!mounted) return;
    final currentUser = context.read<AuthBloc>().state.currentUser;
    if (!currentUser.hasActiveSession) return;

    final chatState = _chatBloc.state;
    if (chatState.status == ChatStates.loading) return;

    final requestedThreadId = widget.threadId;
    if (requestedThreadId.isNotEmpty && requestedThreadId != 'new' && requestedThreadId != 'support') {
      if (chatState.activeThread?.id == requestedThreadId && chatState.isSubscribed) return;
      _chatBloc.add(
        ChatEventOpenThread(
          threadId: requestedThreadId,
          userId: currentUser.id,
        ),
      );
      return;
    }

    if (chatState.activeThread != null) {
      if (!chatState.isSubscribed) {
        _chatBloc.add(ChatEventSubscribeToMessages(threadId: chatState.activeThread!.id));
      }
      return;
    }

    _chatBloc.add(ChatEventInitializeThread(userId: currentUser.id));
  }

  void _closeThread() {
    if (_hasClosedThread) return;
    _hasClosedThread = true;
    _chatBloc.add(ChatEventUnsubscribe());
  }

  @override
  void dispose() {
    _closeThread();
    _supportPageCubit.close();
    _scrollController.dispose();
    _messageInputController.dispose();
    super.dispose();
  }

  void _popToThreads() {
    FocusManager.instance.primaryFocus?.unfocus();
    _closeThread();
    setState(() {
      _canPop = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      safePopOrGo(context, AppRoutes.support.path);
    });
  }

  void _onSendPressed(BuildContext context) {
    final trimmed = _supportPageCubit.state.messageInputController.text.trim();
    if (trimmed.isEmpty) return;

    final currentUser = _supportPageCubit.state.currentUser;
    final activeThread = context.read<ChatBloc>().state.activeThread;
    if (!currentUser.hasActiveSession || activeThread == null) {
      Fluttertoast.showToast(msg: context.l10n.oopsNoChatThread);
      return;
    }

    _supportPageCubit.setSendingMessageState(true, trimmed);
    context.read<ChatBloc>().add(
      ChatEventSendMessage(
        threadId: activeThread.id,
        content: trimmed,
        senderId: currentUser.id,
      ),
    );
    _supportPageCubit.state.messageInputController.clear();
  }

  void _onDownArrowPressed(BuildContext context) {
    _supportPageCubit.onDonwArrowPressed();
  }

  void _onStartChatPressed(BuildContext context) {
    final currentUser = _supportPageCubit.state.currentUser;
    if (!currentUser.hasActiveSession || _supportPageCubit.state.isGettingThread) return;
    _supportPageCubit.setGettingThreadState(true);
    context.read<ChatBloc>().add(
      ChatEventInitializeThread(userId: currentUser.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) => !previous.currentUser.hasActiveSession && current.currentUser.hasActiveSession,
      listener: (context, state) => _openThreadIfNeeded(),
      child: PopScope(
        canPop: _canPop,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _popToThreads();
        },
        child: BlocProvider.value(
          value: _supportPageCubit,
          child: Builder(
            builder: (context) {
              final materialAndroidView = MaterialSupportPageView(
                threadTitle: widget.threadTitle,
                onBackPressed: _popToThreads,
                onDonwArrowPressed: () => _onDownArrowPressed(context),
                onSendPressed: () => _onSendPressed(context),
                onStartChatPressed: () => _onStartChatPressed(context),
              );

              if (kIsWeb) {
                // TODO(platform-ui): Material Web UI
                return materialAndroidView;
              }
              if (defaultTargetPlatform == TargetPlatform.iOS) {
                // TODO(platform-ui): iOS (Cupertino) UI
                return materialAndroidView;
              }
              // Material Android UI
              return materialAndroidView;
            },
          ),
        ),
      ),
    );
  }
}
