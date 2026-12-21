import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/data_models/chat_message_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/drivers/chat_bubble_cubit.dart';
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
          return MaterialChatBubble(
            content: widget.message.content,
            isMe: widget.message.senderId == widget.author.id,
            createdAt: widget.message.createdAt,
            sending: widget.message.sending ?? false,
            layout: layout,
          );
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
    final ColorScheme scheme = context.appColorScheme;
    final Color foreground = isMe ? scheme.onPrimary : scheme.onSecondary;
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
            color: isMe ? scheme.primary : scheme.secondary,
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
                SelectableText(
                  content,
                  textAlign: .left,
                  style: TextStyle(
                    fontSize: layout.textFontSize,
                    color: foreground,
                  ),
                ),
                Text(
                  '${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: foreground,
                    fontSize: layout.timestampFontSize,
                  ),
                ),
                if (sending)
                  Text(
                    '◴',
                    style: TextStyle(
                      color: foreground,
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
