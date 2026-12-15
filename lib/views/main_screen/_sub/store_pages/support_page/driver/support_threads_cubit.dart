import 'dart:async';
import 'dart:math' as math;

import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_bloc.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_bloc/auth_states.dart';
import 'package:crabpay/core/backend/authentication/auth_inner_circle/auth_user.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_bloc.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/chat_bloc/chat_state.dart';
import 'package:crabpay/core/backend/chat_service/chat_inner_circle/data_models/chat_message_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@immutable
class SupportThreadItem extends Equatable {
  final String id;
  final String? title;
  final String? lastMessagePreview;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool isSubscribed;

  const SupportThreadItem({
    required this.id,
    this.title,
    this.lastMessagePreview,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.isSubscribed = false,
  });

  @override
  List<Object?> get props => [id, title, lastMessagePreview, lastMessageAt, unreadCount, isSubscribed];
}

/// Every layout value the support threads page needs, derived once per layout
/// sync so the view never does arithmetic.
@immutable
class SupportThreadsLayout extends Equatable {
  final double pageWidth;
  final double topPadding;
  final double bottomPadding;
  final double screenEdgePadding;
  final double padding;
  final double cornerRadius;

  final double bannerTopOffset;
  final double bannerHorizontalInset;
  final double bannerMinHeight;
  final double bannerCornerRadius;
  final EdgeInsets bannerContentPadding;
  final double bannerIconSize;
  final double bannerFontSize;

  final EdgeInsets listPadding;
  final double tileMinHeight;
  final EdgeInsets tileContentPadding;
  final double tileCornerRadius;
  final double tileSpacing;

  /// Diameter of the leading icon container (matches the chat back button).
  final double iconContainerSize;

  /// Icon size inside the leading icon container.
  final double iconSize;
  final double iconGap;

  final double titleFontSize;
  final double previewFontSize;
  final double timestampFontSize;
  final double badgeFontSize;
  final double badgeMinSize;
  final double textGap;
  final double trailingGap;

  final double startButtonMinHeight;
  final EdgeInsets startButtonPadding;
  final double startButtonCornerRadius;
  final double startButtonIconSize;

  const SupportThreadsLayout({
    required this.pageWidth,
    required this.topPadding,
    required this.bottomPadding,
    required this.screenEdgePadding,
    required this.padding,
    required this.cornerRadius,
    required this.bannerTopOffset,
    required this.bannerHorizontalInset,
    required this.bannerMinHeight,
    required this.bannerCornerRadius,
    required this.bannerContentPadding,
    required this.bannerIconSize,
    required this.bannerFontSize,
    required this.listPadding,
    required this.tileMinHeight,
    required this.tileContentPadding,
    required this.tileCornerRadius,
    required this.tileSpacing,
    required this.iconContainerSize,
    required this.iconSize,
    required this.iconGap,
    required this.titleFontSize,
    required this.previewFontSize,
    required this.timestampFontSize,
    required this.badgeFontSize,
    required this.badgeMinSize,
    required this.textGap,
    required this.trailingGap,
    required this.startButtonMinHeight,
    required this.startButtonPadding,
    required this.startButtonCornerRadius,
    required this.startButtonIconSize,
  });

  factory SupportThreadsLayout.fromAppLayout(AppLayoutState layout) {
    final double topPadding = math.max(0.0, layout.pageTopPadding);
    final double bottomPadding = math.max(0.0, layout.pageBottomPadding);
    final double screenEdgePadding = math.max(0.0, layout.screenEdgePadding);
    final double padding = math.max(0.0, layout.standardPadding);
    final double appBarHeight = math.max(0.0, layout.appBarHeight);
    final double headerBarHeight = math.max(48.0, appBarHeight);
    final double iconContainerSize = headerBarHeight;
    final double cornerRadius = math.max(0.0, layout.cornerRadius);
    final double bannerTopOffset = topPadding + padding;
    final double bannerMinHeight = layout.width * 0.24;

    return SupportThreadsLayout(
      pageWidth: math.max(0.0, layout.width),
      topPadding: topPadding,
      bottomPadding: bottomPadding,
      screenEdgePadding: screenEdgePadding,
      padding: padding,
      cornerRadius: cornerRadius,
      bannerTopOffset: bannerTopOffset,
      bannerHorizontalInset: padding,
      bannerMinHeight: bannerMinHeight,
      bannerCornerRadius: headerBarHeight / 2,
      bannerContentPadding: EdgeInsets.symmetric(horizontal: screenEdgePadding, vertical: padding),
      bannerIconSize: layout.bigFontSize * 1.25,
      bannerFontSize: layout.mediumFontSize,
      listPadding: EdgeInsets.fromLTRB(
        screenEdgePadding,
        bannerTopOffset + bannerMinHeight + padding,
        screenEdgePadding,
        bottomPadding + padding,
      ),
      tileMinHeight: math.max(56.0, layout.width * 0.18),
      tileContentPadding: EdgeInsets.symmetric(
        horizontal: padding * 1.25,
        vertical: padding * 1.25,
      ),
      tileCornerRadius: layout.cornerRadius,
      tileSpacing: padding,
      iconContainerSize: iconContainerSize,
      iconSize: appBarHeight * 2 / 3,
      iconGap: padding * 1.5,
      titleFontSize: layout.mediumFontSize,
      previewFontSize: layout.smallFontSize,
      timestampFontSize: layout.tinyFontSize,
      badgeFontSize: layout.tinyFontSize,
      badgeMinSize: math.max(20.0, layout.width * 0.056),
      textGap: padding * 0.4,
      trailingGap: padding,
      startButtonMinHeight: math.max(48.0, appBarHeight),
      startButtonPadding: EdgeInsets.symmetric(horizontal: padding * 2, vertical: padding),
      startButtonCornerRadius: cornerRadius,
      startButtonIconSize: layout.mediumFontSize * 1.25,
    );
  }

  @override
  List<Object?> get props => [
    pageWidth,
    topPadding,
    bottomPadding,
    screenEdgePadding,
    padding,
    cornerRadius,
    bannerTopOffset,
    bannerHorizontalInset,
    bannerMinHeight,
    bannerCornerRadius,
    bannerContentPadding,
    bannerIconSize,
    bannerFontSize,
    listPadding,
    tileMinHeight,
    tileContentPadding,
    tileCornerRadius,
    tileSpacing,
    iconContainerSize,
    iconSize,
    iconGap,
    titleFontSize,
    previewFontSize,
    timestampFontSize,
    badgeFontSize,
    badgeMinSize,
    textGap,
    trailingGap,
    startButtonMinHeight,
    startButtonPadding,
    startButtonCornerRadius,
    startButtonIconSize,
  ];
}

@immutable
class SupportThreadsState extends Equatable {
  final List<SupportThreadItem> threads;
  final bool hasSession;
  final bool isLoading;
  final String? errorMessage;
  final SupportThreadsLayout layout;

  const SupportThreadsState({
    this.threads = const [],
    this.hasSession = false,
    this.isLoading = false,
    this.errorMessage,
    required this.layout,
  });

  factory SupportThreadsState.fromGlobals({
    required ChatState chatState,
    required AuthState authState,
    required AppLayoutState layoutState,
  }) {
    final AppAuthUser currentUser = authState.currentUser;
    final List<ChatMessage> rawMessages = chatState.messages ?? const [];
    final String? preview = rawMessages.isEmpty ? null : rawMessages.last.content;
    final DateTime? lastAt = rawMessages.isEmpty ? null : rawMessages.last.createdAt;
    final int unread = rawMessages.where((m) => !m.isRead && m.senderId != currentUser.id).length;
    final bool hideEmptyAnonThread = currentUser.isAnonymous && chatState.activeThread == null;

    return SupportThreadsState(
      threads: hideEmptyAnonThread
          ? const []
          : [
              SupportThreadItem(
                id: chatState.activeThread?.id ?? 'support',
                lastMessagePreview: preview != null && preview.trim().isNotEmpty ? preview.trim() : null,
                lastMessageAt: lastAt,
                unreadCount: unread,
                isSubscribed: chatState.isSubscribed,
              ),
            ],
      hasSession: currentUser.hasActiveSession,
      isLoading: authState is AuthStateLoading || (chatState.status == ChatStates.loading && !chatState.isSubscribed),
      errorMessage: chatState.status == ChatStates.error ? chatState.errorMessage : null,
      layout: SupportThreadsLayout.fromAppLayout(layoutState),
    );
  }

  SupportThreadsState copyWith({
    List<SupportThreadItem>? threads,
    bool? hasSession,
    bool? isLoading,
    String? errorMessage,
    SupportThreadsLayout? layout,
  }) {
    return SupportThreadsState(
      threads: threads ?? this.threads,
      hasSession: hasSession ?? this.hasSession,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      layout: layout ?? this.layout,
    );
  }

  @override
  List<Object?> get props => [threads, hasSession, isLoading, errorMessage, layout];
}

class SupportThreadsCubit extends Cubit<SupportThreadsState> {
  final ChatBloc _chatBloc;
  final AuthBloc _authBloc;
  final AppLayoutCubit _appLayoutCubit;
  late final StreamSubscription<ChatState> _chatSubscription;
  late final StreamSubscription<AuthState> _authSubscription;
  late final StreamSubscription<AppLayoutState> _layoutSubscription;

  SupportThreadsCubit({
    required ChatBloc chatBloc,
    required AuthBloc authBloc,
    required AppLayoutCubit layoutCubit,
  }) : _chatBloc = chatBloc,
       _authBloc = authBloc,
       _appLayoutCubit = layoutCubit,
       super(
         SupportThreadsState.fromGlobals(
           chatState: chatBloc.state,
           authState: authBloc.state,
           layoutState: layoutCubit.state,
         ),
       ) {
    _chatSubscription = _chatBloc.stream.listen((_) => _sync());
    _authSubscription = _authBloc.stream.listen((_) => _sync());
    _layoutSubscription = _appLayoutCubit.stream.listen((_) => _sync());
  }

  void _sync() {
    if (isClosed) return;
    emit(
      SupportThreadsState.fromGlobals(
        chatState: _chatBloc.state,
        authState: _authBloc.state,
        layoutState: _appLayoutCubit.state,
      ),
    );
  }

  @override
  Future<void> close() {
    _chatSubscription.cancel();
    _authSubscription.cancel();
    _layoutSubscription.cancel();
    return super.close();
  }
}
