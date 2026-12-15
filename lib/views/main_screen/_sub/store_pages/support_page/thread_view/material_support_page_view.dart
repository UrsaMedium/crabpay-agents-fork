import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/data_models/chat_message_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_chat_bubble.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/thread_view/driver/support_page_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialSupportPageView extends StatelessWidget {
  final bool isAuth;
  final String heroTag;
  final VoidCallback onBackPressed;
  final VoidCallback onSendPressed;
  final VoidCallback onDonwArrowPressed;
  final VoidCallback onStartChatPressed;
  const MaterialSupportPageView({
    super.key,
    required this.heroTag,
    required this.onBackPressed,
    required this.onSendPressed,
    required this.onDonwArrowPressed,
    required this.onStartChatPressed,
    required this.isAuth,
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
    final keyboardVisible = context.select<SupportPageCubit, double>(
      (cubit) => cubit.state.keyboardInset,
    );
    final keyboardOpen = keyboardVisible > layout.bottomPadding;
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
                  if (!isAuth)
                    Center(
                      child: TextButton(
                        onPressed: null,
                        child: Text(
                          'Login first (placeholder)',
                          style: TextStyle(fontSize: layout.bannerFontSize),
                        ),
                      ),
                    ),
                  if (!isChatStarted && !isGettingThread && isAuth)
                    Center(
                      child: TextButton(
                        onPressed: () => onStartChatPressed(),
                        child: Text(
                          context.l10n.startTheChat,
                          style: TextStyle(fontSize: layout.bannerFontSize),
                        ),
                      ),
                    ),
                  if (isGettingThread) Center(child: CircularProgressIndicator()),
                  Positioned(
                    top: layout.bannerTopOffset,
                    right: layout.bannerHorizontalInset,
                    left: layout.bannerHorizontalInset,
                    child: FrostedContainer(
                      constraints: BoxConstraints(minHeight: layout.bannerMinHeight),
                      padding: layout.bannerContentPadding,
                      alignment: Alignment.center,
                      borderRadius: BorderRadius.circular(layout.bannerCornerRadius),
                      color: context.appColorScheme.surfaceContainer,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.support_agent_rounded,
                            size: layout.bannerIconSize,
                          ),
                          Text(
                            context.l10n.contctOurSupportTeamFoAssistance,
                            textAlign: .center,
                            style: TextStyle(
                              fontSize: layout.bannerFontSize,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!keyboardOpen)
                    Positioned(
                      right: layout.backButtonRightInset,
                      bottom: layout.backButtonBottomOffset,
                      child: Hero(
                        tag: heroTag,
                        createRectTween: (begin, end) => MaterialRectArcTween(begin: begin, end: end),
                        child: _SupportThreadBackButton(
                          size: layout.backButtonSize,
                          iconSize: layout.backButtonIconSize,
                          boxShadow: [
                            BoxShadow(
                              color: context.appColorScheme.surfaceContainerLowest,
                              blurRadius: 16,
                              spreadRadius: 2,
                              offset: const Offset(0, 2),
                            ),
                          ],
                          onPressed: onBackPressed,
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

/// Circular, transparent back button matching the app glass style.
class _SupportThreadBackButton extends StatelessWidget {
  final double size;
  final double iconSize;
  final List<BoxShadow>? boxShadow;
  final VoidCallback onPressed;
  const _SupportThreadBackButton({
    required this.size,
    required this.iconSize,
    required this.boxShadow,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FrostedContainer(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(size / 2),
      color: context.appColorScheme.primaryContainer,
      boxShadow: boxShadow,
      child: Material(
        type: MaterialType.transparency,
        child: IconButton(
          iconSize: iconSize,
          onPressed: onPressed,
          icon: Icon(
            Icons.arrow_back_rounded,
            color: context.appColorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
