part of 'community_cubit.dart';

class CommunityState extends Equatable {
  const CommunityState({
    this.posts = const [],
    this.isLoading = false,
    this.isFetchingMore = false,
    this.hasMore = true,
    this.isBusy = false,
    this.errorKey,
  });

  /// The feed. Local posts that are still uploading come first.
  final List<PostEntity> posts;

  /// The first page is loading and there is nothing to show yet.
  final bool isLoading;
  final bool isFetchingMore;
  final bool hasMore;

  /// An edit or a delete is running.
  final bool isBusy;

  /// Set when the feed failed to load and there are no posts to show.
  final String? errorKey;

  CommunityState copyWith({
    List<PostEntity>? posts,
    bool? isLoading,
    bool? isFetchingMore,
    bool? hasMore,
    bool? isBusy,
    String? errorKey,
    bool clearError = false,
  }) => CommunityState(
    posts: posts ?? this.posts,
    isLoading: isLoading ?? this.isLoading,
    isFetchingMore: isFetchingMore ?? this.isFetchingMore,
    hasMore: hasMore ?? this.hasMore,
    isBusy: isBusy ?? this.isBusy,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
  );

  @override
  List<Object?> get props => [
    posts,
    isLoading,
    isFetchingMore,
    hasMore,
    isBusy,
    errorKey,
  ];
}
