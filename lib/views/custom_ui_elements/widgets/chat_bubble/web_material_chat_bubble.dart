import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/chat_bubble/chat_bubble_driver.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialChatBubble extends StatelessWidget {
  final bool isMe;
  final String content;
  final DateTime createdAt;
  final bool sending;
  final ChatBubbleLayout layout;

  const WebMaterialChatBubble({
    super.key,
    required this.isMe,
    required this.content,
    required this.createdAt,
    required this.sending,
    required this.layout,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.appColorScheme;
    final Color foreground = isMe ? colors.onPrimary : colors.onSecondary;
    final String timestamp = '${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}';

    return Semantics(
      container: true,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: layout.bottomMargin,
          right: isMe ? layout.nearHorizontalPadding : layout.farHorizontalPadding,
          left: isMe ? layout.farHorizontalPadding : layout.nearHorizontalPadding,
        ),
        child: Align(
          alignment: isMe ? AlignmentGeometry.centerRight : AlignmentGeometry.centerLeft,
          child: Container(
            decoration: BoxDecoration(
              color: isMe ? colors.primary : colors.secondary,
              borderRadius: BorderRadius.circular(layout.cornerRadius),
            ),
            child: Padding(
              padding: layout.contentPadding,
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: layout.wrapSpacing,
                runSpacing: layout.wrapRunSpacing,
                children: [
                  SelectableText(
                    content,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: layout.textFontSize,
                      color: foreground,
                    ),
                  ),
                  Text(
                    timestamp,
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
      ),
    );
  }
}
