import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/chat_bubble/chat_bubble_driver.dart';
import 'package:material_ui/material_ui.dart';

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
