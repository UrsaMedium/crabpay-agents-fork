import 'dart:math' as math;

import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/data_models/chat_message_model.dart';
import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/chat_bubble/chat_bubble_driver.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/view/shared/support_banner_hero.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialSupportPageView extends StatelessWidget {
  final String? threadTitle;
  final VoidCallback onBackPressed;
  final VoidCallback onSendPressed;
  final VoidCallback onDonwArrowPressed;
  final VoidCallback onStartChatPressed;

  const WebMaterialSupportPageView({
    super.key,
    this.threadTitle,
    required this.onBackPressed,
    required this.onSendPressed,
    required this.onDonwArrowPressed,
    required this.onStartChatPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final layout = context.select<SupportPageCubit, SupportPageLayout>(
      (cubit) => cubit.state.layout,
    );
    final messages = context.select<SupportPageCubit, List<ChatMessage>>(
      (cubit) => cubit.state.messages ?? const [],
    );
    final currentUser = context.select<SupportPageCubit, AppAuthUser>(
      (cubit) => cubit.state.currentUser,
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
    final hasSession = currentUser.hasActiveSession;
    final scrollController = context.read<SupportPageCubit>().state.scrollController;
    final messageInputController = context.read<SupportPageCubit>().state.messageInputController;
    final resolvedTitle = threadTitle?.trim().isNotEmpty == true ? threadTitle!.trim() : context.l10n.supportThreadTitle;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.pageWidth),
        child: Scaffold(
          body: Padding(
            padding: layout.pageHorizontalPadding,
            child: FrostedBackdropGroup(
              child: Builder(
                builder: (context) {
                  final cubitKeyboardInset = context.select<SupportPageCubit, double>(
                    (cubit) => cubit.state.keyboardInset,
                  );
                  final mediaViewInset = MediaQuery.viewInsetsOf(context).bottom;
                  final effectiveKeyboardInset = math.max(cubitKeyboardInset, mediaViewInset);
                  final bodyLift = effectiveKeyboardInset > layout.bottomPadding ? effectiveKeyboardInset : 0.0;
                  final inputBarBottom = math.max(
                    layout.padding,
                    layout.inputBarBottomOffset - bodyLift,
                  );
                  final listBottomPadding = inputBarBottom + layout.inputBarMinHeight + layout.padding;
                  final downArrowBottom = inputBarBottom + layout.inputBarMinHeight + layout.padding * 1.5;

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      ListView.builder(
                        controller: scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        reverse: true,
                        itemCount: messages.length,
                        padding: EdgeInsets.only(
                          top: layout.messagesListPadding.top,
                          bottom: listBottomPadding,
                        ),
                        itemBuilder: (context, index) {
                          return ChatBubbleDriver(
                            message: messages[messages.length - 1 - index],
                            author: currentUser,
                          );
                        },
                      ),
                      if (!hasSession && !isGettingThread)
                        Padding(
                          padding: EdgeInsets.only(
                            top: layout.messagesListPadding.top,
                            bottom: listBottomPadding,
                            left: layout.screenEdgePadding,
                            right: layout.screenEdgePadding,
                          ),
                          child: Center(
                            child: Text(
                              context.l10n.failedToGetOrCreate,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: layout.promptFontSize,
                                color: colorScheme.error,
                              ),
                            ),
                          ),
                        ),
                      if (!isChatStarted && !isGettingThread && hasSession)
                        Padding(
                          padding: EdgeInsets.only(
                            top: layout.messagesListPadding.top,
                            bottom: listBottomPadding,
                          ),
                          child: Center(
                            child: ElevatedButton.icon(
                              onPressed: onStartChatPressed,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorScheme.primary,
                                foregroundColor: colorScheme.onPrimary,
                                minimumSize: const Size(48, 48),
                                padding: EdgeInsets.symmetric(
                                  horizontal: layout.screenEdgePadding * 1.5,
                                  vertical: layout.padding,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(layout.outerCornerRadius),
                                ),
                              ),
                              icon: Icon(
                                Icons.chat_bubble_rounded,
                                size: layout.actionIconSize * 0.8,
                              ),
                              label: Text(
                                context.l10n.startTheChat,
                                style: TextStyle(
                                  fontSize: layout.promptFontSize,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (isGettingThread)
                        Padding(
                          padding: EdgeInsets.only(
                            top: layout.messagesListPadding.top,
                            bottom: listBottomPadding,
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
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
                            color: colorScheme.surfaceContainer,
                            child: content,
                          ),
                          content: _WebSupportThreadHeaderBarContent(
                            title: resolvedTitle,
                            layout: layout,
                            onBackPressed: onBackPressed,
                          ),
                        ),
                      ),
                      if (showDownArrow)
                        Positioned(
                          bottom: downArrowBottom,
                          right: layout.downArrowRightInset,
                          child: _WebSupportScrollToBottomButton(
                            layout: layout,
                            onPressed: onDonwArrowPressed,
                          ),
                        ),
                      Positioned(
                        bottom: inputBarBottom,
                        right: layout.inputBarHorizontalInset,
                        left: layout.inputBarHorizontalInset,
                        child: _WebSupportComposerBar(
                          layout: layout,
                          isChatStarted: isChatStarted,
                          controller: messageInputController,
                          onSendPressed: onSendPressed,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WebSupportThreadHeaderBarContent extends StatelessWidget {
  final String title;
  final SupportPageLayout layout;
  final VoidCallback onBackPressed;

  const _WebSupportThreadHeaderBarContent({
    required this.title,
    required this.layout,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final buttonSize = math.max(48.0, layout.headerBarHeight);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          onPressed: onBackPressed,
          iconSize: layout.headerBarBackIconSize,
          tooltip: context.l10n.back,
          constraints: BoxConstraints.tightFor(
            width: buttonSize,
            height: buttonSize,
          ),
          style: IconButton.styleFrom(
            hoverColor: colorScheme.onSurface.withValues(alpha: 0.08),
            focusColor: colorScheme.onSurface.withValues(alpha: 0.12),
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
            child: Semantics(
              header: true,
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
        ),
      ],
    );
  }
}

class _WebSupportScrollToBottomButton extends StatelessWidget {
  final SupportPageLayout layout;
  final VoidCallback onPressed;

  const _WebSupportScrollToBottomButton({
    required this.layout,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;

    return Badge(
      isLabelVisible: true,
      smallSize: layout.downArrowBadgeSize,
      child: Material(
        color: colorScheme.surfaceContainerHigh,
        elevation: 2,
        borderRadius: BorderRadius.circular(layout.downArrowCornerRadius),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          onPressed: onPressed,
          iconSize: layout.actionIconSize,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          style: IconButton.styleFrom(
            hoverColor: colorScheme.onSurface.withValues(alpha: 0.08),
            focusColor: colorScheme.onSurface.withValues(alpha: 0.12),
          ),
          icon: Icon(
            Icons.arrow_downward_rounded,
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _WebSupportComposerBar extends StatelessWidget {
  final SupportPageLayout layout;
  final bool isChatStarted;
  final TextEditingController controller;
  final VoidCallback onSendPressed;

  const _WebSupportComposerBar({
    required this.layout,
    required this.isChatStarted,
    required this.controller,
    required this.onSendPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;

    return FrostedContainer(
      constraints: BoxConstraints(
        minHeight: math.max(48.0, layout.inputBarMinHeight),
      ),
      borderRadius: BorderRadius.circular(layout.inputBarCornerRadius),
      color: colorScheme.primaryContainer,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TextField(
              enabled: isChatStarted,
              controller: controller,
              style: TextStyle(
                fontSize: layout.inputFontSize,
                color: colorScheme.onPrimaryContainer,
              ),
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              maxLines: 4,
              minLines: 1,
              textAlignVertical: TextAlignVertical.top,
              decoration: InputDecoration(
                fillColor: Colors.transparent,
                filled: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: layout.screenEdgePadding,
                  vertical: layout.padding * 0.75,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                hint: Text(
                  context.l10n.typeYourQuestion,
                  style: TextStyle(
                    fontSize: layout.inputFontSize,
                    color: colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ),
          Builder(
            builder: (context) {
              final isSendingMessage = context.select<SupportPageCubit, bool>(
                (cubit) => cubit.state.isSenndingMessage,
              );
              final spinnerSize = (layout.actionIconSize * 0.85).clamp(18.0, 24.0);

              return Padding(
                padding: EdgeInsets.only(right: layout.padding / 2),
                child: IconButton(
                  tooltip: context.l10n.sendMessage,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  style: IconButton.styleFrom(
                    hoverColor: colorScheme.onPrimaryContainer.withValues(alpha: 0.08),
                    focusColor: colorScheme.onPrimaryContainer.withValues(alpha: 0.12),
                  ),
                  onPressed: (!isChatStarted || isSendingMessage) ? null : onSendPressed,
                  icon: isSendingMessage
                      ? SizedBox(
                          width: spinnerSize,
                          height: spinnerSize,
                          child: const CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Icon(
                          Icons.send_rounded,
                          size: layout.actionIconSize,
                          color: isChatStarted
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onPrimaryContainer.withValues(alpha: 0.45),
                        ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
