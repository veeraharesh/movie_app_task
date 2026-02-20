class MovieListModel {
  final List<MovieItem> movies;
  final int totalCount;
  final String? nextPageToken;

  MovieListModel({
    required this.movies,
    required this.totalCount,
    this.nextPageToken,
  });

  factory MovieListModel.fromJson(Map<String, dynamic> json) {
    return MovieListModel(
      movies: (json['titles'] as List? ?? [])
          .map((e) => MovieItem.fromJson(e))
          .toList(),
      totalCount: json['totalCount'] ?? 0,
      nextPageToken: json['nextPageToken'],
    );
  }
}

class MovieItem {
  final String id;
  final String primaryTitle;
  final String type;
  final String? imageUrl;

  MovieItem({
    required this.id,
    required this.primaryTitle,
    required this.type,
    this.imageUrl,
  });

  factory MovieItem.fromJson(Map<String, dynamic> json) {
    return MovieItem(
      id: json['id'] ?? '',
      primaryTitle: json['primaryTitle'] ?? '',
      type: json['type'] ?? '',
      imageUrl: json['primaryImage']?['url'],
    );
  }
}
