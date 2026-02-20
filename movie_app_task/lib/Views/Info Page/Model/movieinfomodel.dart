class MovieDetailModel {
  final String name;
  final String type;
  final String duration;
  final double rating;
  final int voteCount;
  final int year;
  final List<String> genres;
  final String originCountry;
  final String spokenLanguage;
  final String? posterUrl;
  final String plot;

  final List<Person> directors;
  final List<Person> writers;
  final List<Person> actors;

  MovieDetailModel({
    required this.name,
    required this.type,
    required this.duration,
    required this.rating,
    required this.voteCount,
    required this.year,
    required this.genres,
    required this.originCountry,
    required this.spokenLanguage,
    this.posterUrl,
    required this.plot,
    required this.directors,
    required this.writers,
    required this.actors,
  });

  factory MovieDetailModel.fromJson(Map<String, dynamic> json) {
    final countries = (json['originCountries'] as List?) ?? [];
    final originCountry = countries.isNotEmpty
        ? countries.map((c) => c['name'] as String).join(', ')
        : '';

    final languages = (json['spokenLanguages'] as List?) ?? [];
    final spokenLanguage = languages.isNotEmpty
        ? languages.map((l) => l['name'] as String).join(', ')
        : '';

    return MovieDetailModel(
      name: json['primaryTitle'] ?? '',
      type: json['type'] ?? '',
      duration: _formatDuration(json['runtimeSeconds']),
      rating: (json['rating']?['aggregateRating'] ?? 0).toDouble(),
      voteCount: json['rating']?['voteCount'] ?? 0,
      year: json['startYear'] ?? 0,
      genres: List<String>.from(json['genres'] ?? []),
      originCountry: originCountry,
      spokenLanguage: spokenLanguage,
      posterUrl: json['primaryImage']?['url'] as String?,
      plot: json['plot'] ?? '',
      directors: _parsePeople(json['directors']),
      writers: _parsePeople(json['writers']),
      actors: _parsePeople(json['stars']),
    );
  }

  static String _formatDuration(dynamic seconds) {
    if (seconds == null) return '';
    final int sec = seconds as int;
    final hours = sec ~/ 3600;
    final minutes = (sec % 3600) ~/ 60;
    if (hours == 0) return '${minutes}m';
    return '${hours}h ${minutes}m';
  }

  static List<Person> _parsePeople(dynamic list) {
    if (list == null) return [];
    return (list as List).map((e) => Person.fromJson(e)).toList();
  }
}

class Person {
  final String name;
  final String? imageUrl;

  Person({required this.name, this.imageUrl});

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      name: json['displayName'] ?? '',
      imageUrl: json['primaryImage']?['url'] as String?,
    );
  }
}
