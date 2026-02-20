import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_app_task/API%20Service%20Manager/URLUtilityManger.dart';
import 'package:movie_app_task/Utils/AppColors.dart';
import 'package:movie_app_task/Views/Dashboard/Model/DashboardMoviesListModel.dart';
import 'package:movie_app_task/Views/Dashboard/View%20Model/DashboardMoviesListViewModel.dart';
import 'package:movie_app_task/Views/Info%20Page/View/MovieInfoPage.dart';

class HomeDashboardPage extends ConsumerStatefulWidget {
  const HomeDashboardPage({super.key});

  @override
  ConsumerState<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends ConsumerState<HomeDashboardPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _bannerController;
  late Animation<double> _bannerFade;
  late Animation<Offset> _bannerSlide;

  List<MovieItem> nowPlayingMovies = [];
  List<MovieItem> popularMovies = [];

  // The first movie from the list — used for the trending banner
  MovieItem? get _bannerMovie =>
      nowPlayingMovies.isNotEmpty ? nowPlayingMovies.first : null;

  @override
  void initState() {
    super.initState();
    _bannerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _bannerFade = CurvedAnimation(
      parent: _bannerController,
      curve: Curves.easeOut,
    );
    _bannerSlide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _bannerController, curve: Curves.easeOut),
        );
    _bannerController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) getAllMoviesList();
    });
  }

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> getAllMoviesList() async {
    if (!mounted) return;

    final String mainURL = '$baseUrl$titleURL';
    final notifier = ref.read(movieListProvider.notifier);

    await notifier.fetchMovies(
      mainURL,
      onCompleted: (data, error) {
        if (!mounted) return;
        if (error == null) {
          setState(() {
            final allMovies = data?.movies ?? [];
            nowPlayingMovies = allMovies.take(10).toList();
            popularMovies = allMovies.length > 10 ? allMovies.sublist(10) : [];
          });
        } else {
          setState(() {
            nowPlayingMovies = [];
            popularMovies = [];
          });
        }
      },
    );
  }

  Future<void> _onRefresh() async {
    if (!mounted) return;
    await getAllMoviesList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainColor,

      /// ---------------- APP BAR ----------------
      appBar: AppBar(
        backgroundColor: mainColor,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 12,
        title: SizedBox(
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Hello user",
                    style: TextStyle(
                      fontSize: 18,
                      color: textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Welcome back",
                    style: TextStyle(fontSize: 12, color: secondaryColor),
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  color: textColor,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.search),
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        actions: const [SizedBox(width: 12)],
      ),

      /// ---------------- BODY ----------------
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: Colors.white,
        backgroundColor: Colors.white12,
        displacement: 40,
        child: ListView.builder(
          itemCount: 3,
          padding: const EdgeInsets.only(top: 16, bottom: 30),
          itemBuilder: (context, index) {
            if (index == 0) {
              return FadeTransition(
                opacity: _bannerFade,
                child: SlideTransition(
                  position: _bannerSlide,
                  child: _TrendingMovieBanner(
                    movie: _bannerMovie,
                    onInfoTap: _bannerMovie != null
                        ? () => _navigateToMovieInfo(context, _bannerMovie!.id)
                        : null,
                  ),
                ),
              );
            } else if (index == 1) {
              return MovieHorizontalSection(
                title: "Now Playing",
                movies: nowPlayingMovies,
              );
            } else {
              return MovieHorizontalSection(
                title: "Popular",
                movies: popularMovies,
              );
            }
          },
        ),
      ),
    );
  }

  void _navigateToMovieInfo(BuildContext context, String movieId) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => Movieinfopage(movieId: movieId),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BANNER
// ─────────────────────────────────────────────────────────────────────────────

class _TrendingMovieBanner extends StatelessWidget {
  final VoidCallback? onInfoTap;
  final MovieItem? movie;

  const _TrendingMovieBanner({required this.onInfoTap, this.movie});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: movie?.imageUrl != null && movie!.imageUrl!.isNotEmpty
                    ? Image.network(
                        movie!.imageUrl!,
                        height: 260,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _BannerPlaceholder(),
                        loadingBuilder: (_, child, progress) =>
                            progress == null ? child : _BannerPlaceholder(),
                      )
                    : _BannerPlaceholder(),
              ),
              Positioned(
                left: 16,
                top: 16,
                child: GestureDetector(
                  onTap: onInfoTap,
                  child: _GlassCapsule(
                    child: const Text(
                      "INFO",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(right: 16, top: 16, child: _TrailerButton()),
            ],
          ),
          const SizedBox(height: 12),
          _BottomInfoCard(movie: movie),
        ],
      ),
    );
  }
}

class _BannerPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      width: double.infinity,
      color: Colors.white10,
      child: const Icon(Icons.movie_outlined, color: Colors.white24, size: 48),
    );
  }
}

class _GlassCapsule extends StatelessWidget {
  final Widget child;
  const _GlassCapsule({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(.55),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(.18), width: 1),
      ),
      child: child,
    );
  }
}

class _TrailerButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE53935), Color(0xFFFF6F00)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.redAccent.withOpacity(.5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 18),
          SizedBox(width: 6),
          Text(
            "Watch Trailer",
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomInfoCard extends StatelessWidget {
  final MovieItem? movie;
  const _BottomInfoCard({this.movie});

  @override
  Widget build(BuildContext context) {
    final title = movie?.primaryTitle ?? '—';
    final type = movie?.type ?? '—';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(.07),
            Colors.white.withOpacity(.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(.1), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "TRENDING",
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: .5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  type.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFFF5252),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7B2FF7), Color(0xFFE040FB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Text(
                  "Book",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "2D  •  3D  •  4DX",
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HORIZONTAL SECTION
// ─────────────────────────────────────────────────────────────────────────────

class MovieHorizontalSection extends StatefulWidget {
  final String title;
  final List<MovieItem> movies;

  const MovieHorizontalSection({
    super.key,
    required this.title,
    required this.movies,
  });

  @override
  State<MovieHorizontalSection> createState() => _MovieHorizontalSectionState();
}

class _MovieHorizontalSectionState extends State<MovieHorizontalSection>
    with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _listController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _listController.forward();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _listController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Text(
            widget.title,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          height: 220,
          child: widget.movies.isEmpty
              ? Center(
                  child: Text(
                    "No movies available",
                    style: TextStyle(color: secondaryColor, fontSize: 13),
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.movies.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemBuilder: (context, index) {
                    final movie = widget.movies[index];

                    final itemDelay = index * 0.06;
                    final Animation<double> fade = CurvedAnimation(
                      parent: _listController,
                      curve: Interval(
                        itemDelay.clamp(0.0, 0.9),
                        (itemDelay + 0.4).clamp(0.0, 1.0),
                        curve: Curves.easeOut,
                      ),
                    );
                    final Animation<Offset> slide =
                        Tween<Offset>(
                          begin: const Offset(0.15, 0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _listController,
                            curve: Interval(
                              itemDelay.clamp(0.0, 0.9),
                              (itemDelay + 0.4).clamp(0.0, 1.0),
                              curve: Curves.easeOut,
                            ),
                          ),
                        );

                    return FadeTransition(
                      opacity: fade,
                      child: SlideTransition(
                        position: slide,
                        child: _MovieCard(movie: movie),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MOVIE CARD
// ─────────────────────────────────────────────────────────────────────────────

class _MovieCard extends StatefulWidget {
  final MovieItem movie;
  const _MovieCard({required this.movie});

  @override
  State<_MovieCard> createState() => _MovieCardState();
}

class _MovieCardState extends State<_MovieCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnim;

  static const double _cardWidth = 130.0;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(
      begin: 1.0,
      end: 1.04,
    ).animate(CurvedAnimation(parent: _hoverController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  void _navigateToMovieInfo() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) =>
            Movieinfopage(movieId: widget.movie.id),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = widget.movie.imageUrl;

    return GestureDetector(
      onTapDown: (_) => _hoverController.forward(),
      onTapUp: (_) {
        _hoverController.reverse();
        _navigateToMovieInfo();
      },
      onTapCancel: () => _hoverController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: SizedBox(
          width: _cardWidth,
          child: Container(
            margin: const EdgeInsets.only(right: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          height: 170,
                          width: _cardWidth,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _PlaceholderImage(width: _cardWidth),
                          loadingBuilder: (_, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return _PlaceholderImage(width: _cardWidth);
                          },
                        )
                      : _PlaceholderImage(width: _cardWidth),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: _cardWidth,
                  child: Text(
                    widget.movie.primaryTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                SizedBox(
                  width: _cardWidth,
                  child: Text(
                    widget.movie.type,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: secondaryColor, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  final double width;
  const _PlaceholderImage({required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Icon(Icons.movie_outlined, color: Colors.white24, size: 36),
    );
  }
}
