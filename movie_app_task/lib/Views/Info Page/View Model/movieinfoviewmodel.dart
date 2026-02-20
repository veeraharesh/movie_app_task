import 'package:flutter_riverpod/legacy.dart';
import 'package:movie_app_task/API%20Service%20Manager/APIServiceManger.dart';
import 'package:movie_app_task/Views/Info%20Page/Model/movieinfomodel.dart';

class MovieDetailState {
  final MovieDetailModel? movie;
  final bool isLoading;
  final String? error;

  const MovieDetailState({this.movie, this.isLoading = false, this.error});

  MovieDetailState copyWith({
    MovieDetailModel? movie,
    bool? isLoading,
    String? error,
  }) {
    return MovieDetailState(
      movie: movie ?? this.movie,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final movieDetailProvider =
    StateNotifierProvider<MovieDetailNotifier, MovieDetailState>(
      (ref) => MovieDetailNotifier(),
    );

class MovieDetailNotifier extends StateNotifier<MovieDetailState> {
  MovieDetailNotifier() : super(const MovieDetailState());

  // Return type is void — no missing-return warning possible
  Future<void> fetchMovieDetail(
    String url, {
    void Function(MovieDetailModel? data, String? error)? onCompleted,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiClient().get(url);
      final parsed = MovieDetailModel.fromJson(response.data);
      state = state.copyWith(movie: parsed, isLoading: false);
      onCompleted?.call(parsed, null);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      onCompleted?.call(null, e.toString());
    }
  }

  void clear() {
    state = const MovieDetailState();
  }
}
