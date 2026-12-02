import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/chat.dart';
import '../../data/models/project.dart';
import '../../data/models/user.dart';
import '../providers/providers.dart';
import 'session_viewmodel.dart';

typedef FeedQuery = ({String? category, String? query});

class FeedState {
  const FeedState({
    this.items = const [],
    this.nextCursor,
    this.loading = false,
    this.loadingMore = false,
    this.error,
    this.initialized = false,
  });

  final List<ProjectItem> items;
  final String? nextCursor;
  final bool loading;
  final bool loadingMore;
  final String? error;
  final bool initialized;

  bool get hasMore => nextCursor != null;

  FeedState copyWith({
    List<ProjectItem>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? loading,
    bool? loadingMore,
    String? error,
    bool clearError = false,
    bool? initialized,
  }) => FeedState(
    items: items ?? this.items,
    nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    error: clearError ? null : (error ?? this.error),
    initialized: initialized ?? this.initialized,
  );
}

/// 홈/검색 의뢰 피드 (카테고리·검색어 조합별 커서 페이지네이션)
class FeedViewModel extends Notifier<FeedState> {
  FeedViewModel(this.arg);
  final FeedQuery arg;

  @override
  FeedState build() {
    // 로그인 상태가 바뀌면 isLiked 등을 다시 받아온다
    ref.watch(myIdProvider);
    Future.microtask(() {
      if (ref.mounted) refresh();
    });
    return const FeedState(loading: true);
  }

  Future<void> refresh() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final page = await ref
          .read(projectRepositoryProvider)
          .list(category: arg.category, query: arg.query);
      if (!ref.mounted) return;
      state = FeedState(
        items: page.items,
        nextCursor: page.nextCursor,
        initialized: true,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        error: e.toString(),
        initialized: true,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    state = state.copyWith(loadingMore: true);
    try {
      final page = await ref
          .read(projectRepositoryProvider)
          .list(
            category: arg.category,
            query: arg.query,
            cursor: state.nextCursor,
          );
      if (!ref.mounted) return;
      state = state.copyWith(
        items: [...state.items, ...page.items],
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
        loadingMore: false,
      );
    } catch (_) {
      if (ref.mounted) state = state.copyWith(loadingMore: false);
    }
  }
}

final feedProvider = NotifierProvider.autoDispose
    .family<FeedViewModel, FeedState, FeedQuery>(FeedViewModel.new);

final projectDetailProvider = FutureProvider.autoDispose
    .family<ProjectDetail, String>((ref, id) {
      ref.watch(myIdProvider);
      return ref.read(projectRepositoryProvider).get(id);
    });

/// type: client(올린 의뢰) | freelancer(맡은 작업) | liked(관심)
final myProjectsProvider = FutureProvider.autoDispose
    .family<List<ProjectItem>, String>((ref, type) {
      if (ref.watch(myIdProvider) == null) return const [];
      return ref.read(projectRepositoryProvider).mine(type);
    });

final myProposalsProvider = FutureProvider.autoDispose<List<Proposal>>((ref) {
  if (ref.watch(myIdProvider) == null) return const [];
  return ref.read(projectRepositoryProvider).myProposals();
});

final projectProposalsProvider = FutureProvider.autoDispose
    .family<List<Proposal>, String>((ref, projectId) {
      return ref.read(projectRepositoryProvider).proposals(projectId);
    });

final userProfileProvider = FutureProvider.autoDispose
    .family<UserProfile, String>((ref, userId) {
      return ref.read(userRepositoryProvider).getProfile(userId);
    });

final chatRoomsProvider = FutureProvider.autoDispose<List<ChatRoomSummary>>((
  ref,
) {
  if (ref.watch(myIdProvider) == null) return const [];
  return ref.read(chatRepositoryProvider).rooms();
});

final unreadCountProvider = FutureProvider.autoDispose<int>((ref) {
  if (ref.watch(myIdProvider) == null) return 0;
  return ref.read(chatRepositoryProvider).unreadCount();
});

/// 의뢰 상태가 바뀌는 액션 후 관련 화면 갱신
void invalidateProjectData(WidgetRef ref, {String? projectId}) {
  if (projectId != null) {
    ref.invalidate(projectDetailProvider(projectId));
    ref.invalidate(projectProposalsProvider(projectId));
  }
  ref.invalidate(feedProvider);
  ref.invalidate(myProjectsProvider);
  ref.invalidate(myProposalsProvider);
  ref.invalidate(chatRoomsProvider);
}
