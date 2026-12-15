import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/data_models/chat_message_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_chat_bubble.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/view/material/support_banner_hero.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialSupportPageView extends StatelessWidget {
  final String? threadTitle;
  final VoidCallback onBackPressed;
  final VoidCallback onSendPressed;
  final VoidCallback onDonwArrowPressed;
  final VoidCallback onStartChatPressed;
  const MaterialSupportPageView({
    super.key,
    this.threadTitle,
    required this.onBackPressed,
    required this.onSendPressed,
    required this.onDonwArrowPressed,
    required this.onStartChatPressed,
  });

  @override
  Widget build(BuildContext context) {
    final layout = context.select<SupportPageCubit, SupportPageLayout>(
      (cubit) => cubit.state.layout,
    );
    final messages = context.select<SupportPageCubit, List<ChatMessage>>(
      (cubit) => cubit.state.messages ?? [],
    );
    final isChatStarted = context.select<SupportPageCubit, bool>(
      (cubit) => cubit.state.isSubscribed,
    );
    final showDownArrow = context.select<SupportPageCubit, bool>(
      (cubit) => cubit.state.showDownScrollArrow,
    );
    final isGettingThread = context.select<SupportPageCubit, bool>(
      (cubit) => cubit.state.isGettingThread,
    );
    final hasSession = context.select<SupportPageCubit, bool>(
      (cubit) => cubit.state.currentUser.hasActiveSession,
    );
    final resolvedTitle = threadTitle?.trim().isNotEmpty == true ? threadTitle!.trim() : context.l10n.supportThreadTitle;
    return Center(
      child: SizedBox(
        width: layout.pageWidth,
        child: Scaffold(
          body: Padding(
            padding: layout.pageHorizontalPadding,
            child: FrostedBackdropGroup(
              child: Stack(
                children: [
                  ListView.builder(
                    controller: context.read<SupportPageCubit>().state.scrollController,
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    // addAutomaticKeepAlives: true,
                    reverse: true,
                    itemCount: messages.length,
                    padding: layout.messagesListPadding,
                    itemBuilder: (context, index) {
                      return ChatBubbleDriver(
                        message: messages[messages.length - 1 - index],
                        author: context.read<SupportPageCubit>().state.currentUser,
                      );
                    },
                  ),
                  if (!hasSession && !isGettingThread)
                    Center(
                      child: Text(
                        context.l10n.failedToGetOrCreate,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: layout.promptFontSize,
                          color: context.appColorScheme.error,
                        ),
                      ),
                    ),
                  if (!isChatStarted && !isGettingThread && hasSession)
                    Center(
                      child: TextButton(
                        onPressed: () => onStartChatPressed(),
                        child: Text(
                          context.l10n.startTheChat,
                          style: TextStyle(fontSize: layout.promptFontSize),
                        ),
                      ),
                    ),
                  if (isGettingThread) Center(child: CircularProgressIndicator()),
                  Positioned(
                    top: layout.headerBarTopOffset,
                    left: layout.headerBarHorizontalInset,
                    right: layout.headerBarHorizontalInset,
                    child: SupportBannerHero(
                      cornerRadius: layout.headerBarCornerRadius,
                      revealOnInitialMount: true,
                      containerBuilder: (context, content) => FrostedContainer(
                        height: layout.headerBarHeight,
                        borderRadius: BorderRadius.circular(layout.headerBarCornerRadius),
                        color: context.appColorScheme.surfaceContainer,
                        child: content,
                      ),
                      content: _SupportThreadHeaderBarContent(
                        title: resolvedTitle,
                        layout: layout,
                        onBackPressed: onBackPressed,
                      ),
                    ),
                  ),
                  if (showDownArrow)
                    Positioned(
                      bottom: layout.downArrowBottomOffset,
                      right: layout.downArrowRightInset,
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.appColorScheme.surface,
                          borderRadius: .circular(layout.downArrowCornerRadius),
                        ),
                        child: Badge(
                          isLabelVisible: true,
                          smallSize: layout.downArrowBadgeSize,
                          child: IconButton(
                            onPressed: onDonwArrowPressed,
                            iconSize: layout.actionIconSize,
                            icon: Icon(Icons.arrow_downward_rounded),
                          ),
                        ),
                      ),
                    ),
                  Builder(
                    builder: (context) {
                      final keyboardInset = context.select<SupportPageCubit, double>(
                        (bloc) => bloc.state.keyboardInset,
                      );
                      final bodyLift = keyboardInset > layout.bottomPadding ? keyboardInset : 0.0;
                      final inputBarBottom = math.max(
                        layout.padding,
                        layout.inputBarBottomOffset - bodyLift,
                      );
                      return Positioned(
                        bottom: inputBarBottom,
                        right: layout.inputBarHorizontalInset,
                        left: layout.inputBarHorizontalInset,
                        child: FrostedContainer(
                          constraints: BoxConstraints(minHeight: layout.inputBarMinHeight),
                          borderRadius: BorderRadius.circular(layout.inputBarCornerRadius),
                          color: context.appColorScheme.primaryContainer,
                          child: Row(
                            crossAxisAlignment: .center,
                            children: [
                              Expanded(
                                child: TextField(
                                  enabled: isChatStarted,
                                  controller: context.read<SupportPageCubit>().state.messageInputController,
                                  style: TextStyle(fontSize: layout.inputFontSize),
                                  keyboardType: TextInputType.multiline,
                                  maxLines: 4,
                                  minLines: 1,
                                  textAlignVertical: TextAlignVertical.top,
                                  decoration: InputDecoration(
                                    fillColor: Colors.transparent,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    errorBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    hint: Text(
                                      context.l10n.typeYourQuestion,
                                      style: TextStyle(fontSize: layout.inputFontSize),
                                    ),
                                    filled: true,
                                  ),
                                ),
                              ),
                              Builder(
                                builder: (context) {
                                  final isSendingMessage = context.select<SupportPageCubit, bool>(
                                    (cubit) => cubit.state.isSenndingMessage,
                                  );
                                  return Padding(
                                    padding: .only(right: layout.padding),
                                    child: IconButton(
                                      onPressed: !isChatStarted
                                          ? null
                                          : isSendingMessage
                                          ? null
                                          : onSendPressed,
                                      icon: isSendingMessage
                                          ? CircularProgressIndicator()
                                          : Icon(Icons.send, size: layout.actionIconSize),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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

class _SupportThreadHeaderBarContent extends StatelessWidget {
  final String title;
  final SupportPageLayout layout;
  final VoidCallback onBackPressed;

  const _SupportThreadHeaderBarContent({
    required this.title,
    required this.layout,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          onPressed: onBackPressed,
          iconSize: layout.headerBarBackIconSize,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          constraints: BoxConstraints.tightFor(
            width: layout.headerBarHeight,
            height: layout.headerBarHeight,
          ),
          icon: Icon(
            Icons.arrow_back_rounded,
            color: colorScheme.onSurface,
          ),
        ),
        SizedBox(width: layout.padding),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: layout.headerBarTitleRightPadding),
            child: Text(
              title,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: layout.headerBarTitleFontSize,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
