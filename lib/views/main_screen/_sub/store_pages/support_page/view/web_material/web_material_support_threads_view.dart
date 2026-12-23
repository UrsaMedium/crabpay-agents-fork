import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/driver/support_threads_cubit.dart';
import 'package:crabpay/views/main_screen/_sub/store_pages/support_page/view/shared/support_banner_hero.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialSupportThreadsView extends StatelessWidget {
  final void Function(SupportThreadItem thread) onThreadPressed;
  final VoidCallback onStartChatPressed;
  final VoidCallback onRetry;

  const WebMaterialSupportThreadsView({
    super.key,
    required this.onThreadPressed,
    required this.onStartChatPressed,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final layout = context.select<SupportThreadsCubit, SupportThreadsLayout>(
      (cubit) => cubit.state.layout,
    );
    final threads = context.select<SupportThreadsCubit, List<SupportThreadItem>>(
      (cubit) => cubit.state.threads,
    );
    final hasSession = context.select<SupportThreadsCubit, bool>(
      (cubit) => cubit.state.hasSession,
    );
    final isLoading = context.select<SupportThreadsCubit, bool>(
      (cubit) => cubit.state.isLoading,
    );
    final errorMessage = context.select<SupportThreadsCubit, String?>(
      (cubit) => cubit.state.errorMessage,
    );

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: layout.pageWidth),
        child: Scaffold(
          body: FrostedBackdropGroup(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildBody(
                  context: context,
                  layout: layout,
                  threads: threads,
                  hasSession: hasSession,
                  isLoading: isLoading,
                  errorMessage: errorMessage,
                ),
                if (isLoading)
                  Positioned(
                    top: layout.topPadding,
                    left: 0,
                    right: 0,
                    child: const LinearProgressIndicator(minHeight: 2),
                  ),
                Positioned(
                  top: layout.bannerTopOffset,
                  right: layout.bannerHorizontalInset,
                  left: layout.bannerHorizontalInset,
                  child: SupportBannerHero(
                    cornerRadius: layout.bannerCornerRadius,
                    revealOnInitialMount: false,
                    slideBegin: const Offset(0, -0.16),
                    containerBuilder: (context, content) => IgnorePointer(
                      child: FrostedContainer(
                        constraints: BoxConstraints(minHeight: layout.bannerMinHeight),
                        padding: layout.bannerContentPadding,
                        alignment: Alignment.center,
                        borderRadius: BorderRadius.circular(layout.bannerCornerRadius),
                        color: context.appColorScheme.surfaceContainer,
                        child: content,
                      ),
                    ),
                    content: Semantics(
                      header: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.support_agent_rounded,
                            size: layout.bannerIconSize,
                          ),
                          Text(
                            context.l10n.contctOurSupportTeamFoAssistance,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: layout.bannerFontSize,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenteredState({
    required SupportThreadsLayout layout,
    required Widget child,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double minHeight = math.max(
          0.0,
          constraints.maxHeight - layout.listPadding.vertical,
        );
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: layout.listPadding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Center(child: child),
          ),
        );
      },
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required SupportThreadsLayout layout,
    required List<SupportThreadItem> threads,
    required bool hasSession,
    required bool isLoading,
    required String? errorMessage,
  }) {
    final colorScheme = context.appColorScheme;

    if (!hasSession) {
      if (isLoading) {
        return _buildCenteredState(
          layout: layout,
          child: const CircularProgressIndicator(),
        );
      }
      return _buildCenteredState(
        layout: layout,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.support_agent_rounded,
              size: layout.iconSize * 1.5,
              color: colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: layout.padding),
            Text(
              context.l10n.failedToGetOrCreate,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: layout.previewFontSize,
                color: colorScheme.error,
              ),
            ),
            SizedBox(height: layout.textGap),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
              ),
              child: Text(
                context.l10n.retry,
                style: TextStyle(fontSize: layout.previewFontSize),
              ),
            ),
          ],
        ),
      );
    }

    if (threads.isEmpty) {
      return _buildCenteredState(
        layout: layout,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (errorMessage != null) ...[
              Text(
                context.l10n.failedToGetOrCreate,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: layout.previewFontSize,
                  color: colorScheme.error,
                ),
              ),
              SizedBox(height: layout.textGap),
              TextButton(
                onPressed: isLoading ? null : onRetry,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                child: Text(
                  context.l10n.retry,
                  style: TextStyle(fontSize: layout.previewFontSize),
                ),
              ),
              SizedBox(height: layout.padding),
            ],
            ElevatedButton.icon(
              onPressed: isLoading ? null : onStartChatPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                minimumSize: Size(48, math.max(48.0, layout.startButtonMinHeight)),
                padding: layout.startButtonPadding,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(layout.startButtonCornerRadius),
                ),
              ),
              icon: Icon(Icons.chat_bubble_rounded, size: layout.startButtonIconSize),
              label: Text(
                context.l10n.startTheChat,
                style: TextStyle(
                  fontSize: layout.titleFontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final hasError = errorMessage != null;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: layout.listPadding,
      itemCount: threads.length + (hasError ? 1 : 0),
      separatorBuilder: (context, index) => SizedBox(height: layout.tileSpacing),
      itemBuilder: (context, index) {
        if (hasError && index == 0) {
          return Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.failedToGetOrCreate,
                  style: TextStyle(
                    fontSize: layout.previewFontSize,
                    color: colorScheme.error,
                  ),
                ),
              ),
              TextButton(
                onPressed: isLoading ? null : onRetry,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                child: Text(
                  context.l10n.retry,
                  style: TextStyle(fontSize: layout.previewFontSize),
                ),
              ),
            ],
          );
        }
        final thread = threads[hasError ? index - 1 : index];
        return _WebSupportThreadTile(
          thread: thread,
          layout: layout,
          onPressed: () => onThreadPressed(thread),
        );
      },
    );
  }
}

class _WebSupportThreadTile extends StatelessWidget {
  final SupportThreadItem thread;
  final SupportThreadsLayout layout;
  final VoidCallback onPressed;

  const _WebSupportThreadTile({
    required this.thread,
    required this.layout,
    required this.onPressed,
  });

  String? _formatTimestamp(DateTime? date) {
    if (date == null) return null;
    final local = date.toLocal();
    final now = DateTime.now();
    final sameDay = local.year == now.year && local.month == now.month && local.day == now.day;
    if (sameDay) {
      final hour = local.hour.toString().padLeft(2, '0');
      final minute = local.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day.$month';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final title = thread.title?.trim().isNotEmpty == true ? thread.title!.trim() : context.l10n.supportThreadTitle;
    final timestamp = _formatTimestamp(thread.lastMessageAt);
    final preview = thread.lastMessagePreview ?? context.l10n.supportThreadEmptyPreview;
    final unreadLabel = thread.unreadCount > 99 ? '99+' : '${thread.unreadCount}';

    return Semantics(
      button: true,
      label: title,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: math.max(48.0, layout.tileMinHeight)),
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: colorScheme.surfaceContainerHigh,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(layout.tileCornerRadius)),
          child: InkWell(
            borderRadius: BorderRadius.circular(layout.tileCornerRadius),
            mouseCursor: SystemMouseCursors.click,
            hoverColor: colorScheme.onSurface.withValues(alpha: 0.06),
            focusColor: colorScheme.onSurface.withValues(alpha: 0.10),
            onTap: onPressed,
            child: Padding(
              padding: layout.tileContentPadding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  FrostedContainer(
                    width: layout.iconContainerSize,
                    height: layout.iconContainerSize,
                    borderRadius: BorderRadius.circular(layout.iconContainerSize / 2),
                    color: colorScheme.primaryContainer,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.chat_bubble_rounded,
                      size: layout.iconSize,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  SizedBox(width: layout.iconGap),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: layout.titleFontSize,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: layout.textGap),
                        Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: layout.previewFontSize,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: layout.trailingGap),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (timestamp != null)
                        Text(
                          timestamp,
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: layout.timestampFontSize,
                          ),
                        ),
                      if (thread.unreadCount > 0) ...[
                        SizedBox(height: layout.textGap),
                        Container(
                          constraints: BoxConstraints(
                            minWidth: layout.badgeMinSize,
                            minHeight: layout.badgeMinSize,
                          ),
                          padding: EdgeInsets.symmetric(horizontal: layout.badgeMinSize * 0.3),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            borderRadius: BorderRadius.circular(layout.badgeMinSize),
                          ),
                          child: Text(
                            unreadLabel,
                            style: TextStyle(
                              color: colorScheme.onPrimary,
                              fontSize: layout.badgeFontSize,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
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
