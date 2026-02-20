import 'package:flutter_riverpod/legacy.dart';
import 'package:movie_app_task/API%20Service%20Manager/APIServiceManger.dart';
import 'package:movie_app_task/Views/Dashboard/Model/DashboardMoviesListModel.dart';

class MovieListState {
  final List<MovieItem> movies;
  final bool isLoading;
  final String? error;
  final String? nextPageToken;
  final int totalCount;

  const MovieListState({
    this.movies = const [],
    this.isLoading = false,
    this.error,
    this.nextPageToken,
    this.totalCount = 0,
  });

  MovieListState copyWith({
    List<MovieItem>? movies,
    bool? isLoading,
    String? error,
    String? nextPageToken,
    int? totalCount,
  }) {
    return MovieListState(
      movies: movies ?? this.movies,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      nextPageToken: nextPageToken ?? this.nextPageToken,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

final movieListProvider =
    StateNotifierProvider<MovieListNotifier, MovieListState>(
      (ref) => MovieListNotifier(),
    );

class MovieListNotifier extends StateNotifier<MovieListState> {
  MovieListNotifier() : super(const MovieListState());

  Future<bool> fetchMovies(
    String url, {
    void Function(MovieListModel? data, String? error)? onCompleted,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiClient().get(url);

      /// IMPORTANT: use response.data
      final parsed = MovieListModel.fromJson(response.data);

      state = state.copyWith(
        movies: parsed.movies,
        totalCount: parsed.totalCount,
        nextPageToken: parsed.nextPageToken,
        isLoading: false,
      );

      onCompleted?.call(parsed, null);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      onCompleted?.call(null, e.toString());
      return false;
    }
  }

  Future<void> loadNextPage(
    String url, {
    void Function(MovieListModel? data, String? error)? onCompleted,
  }) async {
    if (state.nextPageToken == null || state.isLoading) return;

    state = state.copyWith(isLoading: true);

    try {
      final response = await ApiClient().get(
        "$url&pageToken=${state.nextPageToken}",
      );

      /// IMPORTANT: use response.data
      final parsed = MovieListModel.fromJson(response.data);

      state = state.copyWith(
        movies: [...state.movies, ...parsed.movies],
        nextPageToken: parsed.nextPageToken,
        totalCount: parsed.totalCount,
        isLoading: false,
      );

      onCompleted?.call(parsed, null);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      onCompleted?.call(null, e.toString());
    }
  }
}
