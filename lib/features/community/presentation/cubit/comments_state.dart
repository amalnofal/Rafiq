part of 'comments_cubit.dart';

class CommentsState extends Equatable {
  const CommentsState({
    this.comments = const [],
    this.isLoading = true,
    this.isFetchingMore = false,
    this.hasMore = true,
    this.errorKey,
  });

  final List<CommentEntity> comments;

  /// The first page is loading.
  final bool isLoading;
  final bool isFetchingMore;
  final bool hasMore;

  /// Set when the first page failed and there is nothing cached to show.
  final String? errorKey;

  CommentsState copyWith({
    List<CommentEntity>? comments,
    bool? isLoading,
    bool? isFetchingMore,
    bool? hasMore,
    String? errorKey,
    bool clearError = false,
  }) => CommentsState(
    comments: comments ?? this.comments,
    isLoading: isLoading ?? this.isLoading,
    isFetchingMore: isFetchingMore ?? this.isFetchingMore,
    hasMore: hasMore ?? this.hasMore,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
  );

  @override
  List<Object?> get props => [
    comments,
    isLoading,
    isFetchingMore,
    hasMore,
    errorKey,
  ];
}
