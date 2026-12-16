import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/data_models/chat_message_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/drivers/chat_bubble_cubit.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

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
          final materialAndroidView = MaterialChatBubble(
            content: widget.message.content,
            isMe: widget.message.senderId == widget.author.id,
            createdAt: widget.message.createdAt,
            sending: widget.message.sending ?? false,
            layout: layout,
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
    );
  }
}

class MaterialChatBubble extends StatelessWidget {
  final bool isMe;
  final String content;
  final DateTime createdAt;
  final bool sending;
  final ChatBubbleLayout layout;
  const MaterialChatBubble({
    super.key,
    required this.isMe,
    required this.content,
    required this.createdAt,
    required this.sending,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: layout.bottomMargin,
        right: isMe ? layout.nearHorizontalPadding : layout.farHorizontalPadding,
        left: isMe ? layout.farHorizontalPadding : layout.nearHorizontalPadding,
      ),
      child: Align(
        alignment: isMe ? AlignmentGeometry.centerRight : AlignmentGeometry.centerLeft,
        child: Container(
          decoration: BoxDecoration(
            color: isMe ? context.appColorScheme.primary : context.appColorScheme.secondary,
            borderRadius: .circular(layout.cornerRadius),
          ),
          child: Padding(
            padding: layout.contentPadding,
            child: Wrap(
              alignment: .end,
              crossAxisAlignment: .end,
              spacing: layout.wrapSpacing,
              runSpacing: layout.wrapRunSpacing,
              children: [
                Text(
                  content,
                  textAlign: .left,
                  style: TextStyle(
                    fontSize: layout.textFontSize,
                    color: isMe ? context.appColorScheme.onPrimary : context.appColorScheme.onSecondary,
                  ),
                ),
                Text(
                  '${createdAt.hour}:${createdAt.minute}',
                  style: TextStyle(
                    color: context.appColorScheme.onPrimary,
                    fontSize: layout.timestampFontSize,
                  ),
                ),
                if (sending)
                  Text(
                    '◴',
                    style: TextStyle(
                      color: context.appColorScheme.onPrimary,
                      fontSize: layout.sendingFontSize,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
