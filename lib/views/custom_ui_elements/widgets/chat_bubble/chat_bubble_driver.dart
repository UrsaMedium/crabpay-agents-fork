import 'dart:async';
import 'dart:math' as math;

import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/data_models/chat_message_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/chat_bubble/material_chat_bubble.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/chat_bubble/web_material_chat_bubble.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Every layout value a chat bubble needs, derived once per layout sync.
@immutable
class ChatBubbleLayout extends Equatable {
  final double cornerRadius;

  /// Gap below each bubble.
  final double bottomMargin;

  /// Horizontal gap on the side the bubble is aligned to.
  final double nearHorizontalPadding;

  /// Horizontal gap on the opposite side; keeps bubbles from spanning the row.
  final double farHorizontalPadding;

  final EdgeInsets contentPadding;
  final double textFontSize;
  final double timestampFontSize;

  /// Font size of the "sending" glyph.
  final double sendingFontSize;

  /// Gaps between the message, the timestamp and the sending glyph.
  final double wrapSpacing;
  final double wrapRunSpacing;

  const ChatBubbleLayout({
    required this.cornerRadius,
    required this.bottomMargin,
    required this.nearHorizontalPadding,
    required this.farHorizontalPadding,
    required this.contentPadding,
    required this.textFontSize,
    required this.timestampFontSize,
    required this.sendingFontSize,
    required this.wrapSpacing,
    required this.wrapRunSpacing,
  });

  factory ChatBubbleLayout.fromAppLayout(AppLayoutState layout) {
    final double padding = math.max(0.0, layout.standardPadding);
    final double screenEdgePadding = math.max(0.0, layout.screenEdgePadding);

    return ChatBubbleLayout(
      cornerRadius: math.max(0.0, layout.cornerRadius),
      bottomMargin: padding / 2,
      nearHorizontalPadding: padding,
      farHorizontalPadding: math.max(0.0, layout.width * 0.16),
      contentPadding: EdgeInsets.symmetric(horizontal: screenEdgePadding, vertical: padding * 1.25),
      textFontSize: layout.mediumFontSize,
      timestampFontSize: layout.tinyFontSize,
      sendingFontSize: layout.smallFontSize,
      wrapSpacing: padding,
      wrapRunSpacing: padding / 2,
    );
  }

  @override
  List<Object?> get props => [
    cornerRadius,
    bottomMargin,
    nearHorizontalPadding,
    farHorizontalPadding,
    contentPadding,
    textFontSize,
    timestampFontSize,
    sendingFontSize,
    wrapSpacing,
    wrapRunSpacing,
  ];
}

@immutable
class ChatBubbleState extends Equatable {
  final ChatBubbleLayout layout;

  const ChatBubbleState({required this.layout});

  factory ChatBubbleState.fromLayout(AppLayoutState layout) => ChatBubbleState(layout: ChatBubbleLayout.fromAppLayout(layout));

  ChatBubbleState copyWith({ChatBubbleLayout? layout}) => ChatBubbleState(layout: layout ?? this.layout);

  @override
  List<Object?> get props => [layout];
}

class ChatBubbleCubit extends Cubit<ChatBubbleState> {
  final AppLayoutCubit _appLayoutCubit;
  late final StreamSubscription _layoutSubscription;

  ChatBubbleCubit({required AppLayoutCubit layoutCubit})
    : _appLayoutCubit = layoutCubit,
      super(ChatBubbleState.fromLayout(layoutCubit.state)) {
    _layoutSubscription = _appLayoutCubit.stream.listen(
      (layoutState) => _syncLayout(layoutState),
    );
  }

  void _syncLayout(AppLayoutState layout) => emit(
    state.copyWith(layout: ChatBubbleLayout.fromAppLayout(layout)),
  );

  @override
  Future<void> close() {
    _layoutSubscription.cancel();
    return super.close();
  }
}

class ChatBubbleDriver extends StatefulWidget {
  final ChatMessage message;
  final AppAuthUser author;
  const ChatBubbleDriver({
    super.key,
    required this.message,
    required this.author,
  });

  @override
  State<ChatBubbleDriver> createState() => _ChatBubbleDriverState();
}

class _ChatBubbleDriverState extends State<ChatBubbleDriver> {
  late final ChatBubbleCubit _chatBubbleCubit;

  @override
  void initState() {
    _chatBubbleCubit = ChatBubbleCubit(
      layoutCubit: context.read<AppLayoutCubit>(),
    );
    super.initState();
  }

  @override
  void dispose() {
    _chatBubbleCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _chatBubbleCubit,
      child: Builder(
        builder: (context) {
          final layout = context.select<ChatBubbleCubit, ChatBubbleLayout>(
            (cubit) => cubit.state.layout,
          );
          if (kIsWeb) {
            return WebMaterialChatBubble(
              content: widget.message.content,
              isMe: widget.message.senderId == widget.author.id,
              createdAt: widget.message.createdAt,
              sending: widget.message.sending ?? false,
              layout: layout,
            );
          }
          final materialAndroidView = MaterialChatBubble(
            content: widget.message.content,
            isMe: widget.message.senderId == widget.author.id,
            createdAt: widget.message.createdAt,
            sending: widget.message.sending ?? false,
            layout: layout,
          );
          if (defaultTargetPlatform == TargetPlatform.iOS) {
            // TODO(platform-ui): iOS (Cupertino) UI
            return materialAndroidView;
          }
          return materialAndroidView;
        },
      ),
    );
  }
}
