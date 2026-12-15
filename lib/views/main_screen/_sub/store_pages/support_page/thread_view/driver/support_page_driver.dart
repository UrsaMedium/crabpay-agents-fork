import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_states.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_bloc.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_event.dart';
import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/bottom_inset_watcher/bottom_inset_watcher_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/driver/support_threads_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/thread_view/material_support_page_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';

class SupportPageDriver extends StatefulWidget {
  static final routeName = AppRoutes.supportThread.name;
  final String heroTag;
  const SupportPageDriver({super.key, this.heroTag = kDefaultSupportThreadHeroTag});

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
    _supportPageCubit = SupportPageCubit(
      user: context.read<AuthBloc>().state.currentUser,
      chatBloc: _chatBloc,
      scrollController: _scrollController,
      textEdditingController: _messageInputController,
      layoutCubit: context.read<AppLayoutCubit>(),
      bottomInsetWatcher: context.read<BottomInsetWatcherCubit>(),
    );
    super.initState();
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
      if (context.canPop()) {
        context.pop();
      } else {
        context.goNamed(AppRoutes.support.name);
      }
    });
  }

  void _onSendPressed(BuildContext context) {
    if (_supportPageCubit.state.messageInputController.text.trim().isNotEmpty) {
      _supportPageCubit.setSendingMessageState(
        true,
        _supportPageCubit.state.messageInputController.text.trim(),
      );
      if (context.read<ChatBloc>().state.activeThread != null) {
        context.read<ChatBloc>().add(
          ChatEventSendMessage(
            threadId: context.read<ChatBloc>().state.activeThread!.id,
            content: _supportPageCubit.state.messageInputController.text.trim(),
            senderId: _supportPageCubit.state.currentUser.id,
          ),
        );
        _supportPageCubit.state.messageInputController.clear();
      } else {
        Fluttertoast.showToast(msg: context.l10n.oopsNoChatThread);
      }
    }
  }

  void _onDownArrowPressed(BuildContext context) {
    _supportPageCubit.onDonwArrowPressed();
  }

  void _onStartChatPressed(BuildContext context) {
    _supportPageCubit.setGettingThreadState(true);
    context.read<ChatBloc>().add(
      ChatEventInitializeThread(userId: _supportPageCubit.state.currentUser.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _canPop,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _popToThreads();
      },
      child: BlocProvider.value(
        value: _supportPageCubit,
        child: Builder(
          builder: (context) {
            return MaterialSupportPageView(
              heroTag: widget.heroTag,
              isAuth: context.read<AuthBloc>().state is! AuthStateLoggedOut,
              onBackPressed: _popToThreads,
              onDonwArrowPressed: () => _onDownArrowPressed(context),
              onSendPressed: () => _onSendPressed(context),
              onStartChatPressed: () => _onStartChatPressed(context),
            );
          },
        ),
      ),
    );
  }
}
