import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_app_task/API%20Service%20Manager/URLUtilityManger.dart';
import 'package:movie_app_task/Views/Info%20Page/Model/movieinfomodel.dart';
import 'package:movie_app_task/Views/Info%20Page/View%20Model/movieinfoviewmodel.dart';
import 'package:slide_to_act/slide_to_act.dart';
import 'package:movie_app_task/Utils/AppColors.dart';

class Movieinfopage extends ConsumerStatefulWidget {
  final String movieId;
  const Movieinfopage({super.key, required this.movieId});

  @override
  ConsumerState<Movieinfopage> createState() => _MovieinfopageState();
}

class _MovieinfopageState extends ConsumerState<Movieinfopage>
    with TickerProviderStateMixin {
  final GlobalKey<SlideActionState> _slideKey = GlobalKey();

  late AnimationController _bannerCtrl;
  late AnimationController _titleCtrl;
  late AnimationController _metaCtrl;
  late AnimationController _plotCtrl;
  late AnimationController _castCtrl;

  late Animation<double> _bannerFade;
  late Animation<double> _titleFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _metaFade;
  late Animation<Offset> _metaSlide;
  late Animation<double> _plotFade;
  late Animation<Offset> _plotSlide;
  late Animation<double> _castFade;
  late Animation<Offset> _castSlide;

  bool _animationsStarted = false;

  AnimationController _mkCtrl(int ms) => AnimationController(
    vsync: this,
    duration: Duration(milliseconds: ms),
  );

  Animation<double> _mkFade(AnimationController c) =>
      CurvedAnimation(parent: c, curve: Curves.easeOut);

  Animation<Offset> _mkSlide(AnimationController c) => Tween<Offset>(
    begin: const Offset(0, 0.08),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: c, curve: Curves.easeOut));

  @override
  void initState() {
    super.initState();

    _bannerCtrl = _mkCtrl(500);
    _titleCtrl = _mkCtrl(400);
    _metaCtrl = _mkCtrl(400);
    _plotCtrl = _mkCtrl(400);
    _castCtrl = _mkCtrl(400);

    _bannerFade = _mkFade(_bannerCtrl);
    _titleFade = _mkFade(_titleCtrl);
    _titleSlide = _mkSlide(_titleCtrl);
    _metaFade = _mkFade(_metaCtrl);
    _metaSlide = _mkSlide(_metaCtrl);
    _plotFade = _mkFade(_plotCtrl);
    _plotSlide = _mkSlide(_plotCtrl);
    _castFade = _mkFade(_castCtrl);
    _castSlide = _mkSlide(_castCtrl);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(movieDetailProvider.notifier).clear();
      ref
          .read(movieDetailProvider.notifier)
          .fetchMovieDetail('$baseUrl$titleURL/${widget.movieId}');
    });
  }

  @override
  void dispose() {
    _bannerCtrl.dispose();
    _titleCtrl.dispose();
    _metaCtrl.dispose();
    _plotCtrl.dispose();
    _castCtrl.dispose();
    super.dispose();
  }

  Future<void> _runAnimations() async {
    if (!mounted || _animationsStarted) return;
    _animationsStarted = true;
    _bannerCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;
    _titleCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;
    _metaCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;
    _plotCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;
    _castCtrl.forward();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(movieDetailProvider);

    ref.listen<MovieDetailState>(movieDetailProvider, (_, next) {
      if (next.movie != null && !next.isLoading) {
        _runAnimations();
      }
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${next.error}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    });

    final double screenHeight = MediaQuery.of(context).size.height;
    final double bannerHeight = screenHeight * 0.52;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

    return Scaffold(
      backgroundColor: mainColor,
      extendBodyBehindAppBar: true,

      // ── APP BAR ──
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _AppBarCircleButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              _AppBarCircleButton(icon: Icons.more_vert_rounded, onTap: () {}),
            ],
          ),
        ),
      ),

      // ── SLIDE TO BOOK ──
      bottomNavigationBar: Container(
        color: mainColor,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        child: SlideAction(
          key: _slideKey,
          borderRadius: 16,
          elevation: 0,
          innerColor: secondaryColor,
          outerColor: secondaryColor.withOpacity(0.18),
          sliderButtonIcon: const Icon(
            Icons.arrow_forward_ios_rounded,
            color: Colors.white,
            size: 18,
          ),
          text: 'Slide to Book Tickets',
          textStyle: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
          height: 58,
          onSubmit: () {
            Future.delayed(const Duration(seconds: 1), () {
              _slideKey.currentState?.reset();
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Booking confirmed! 🎬'),
                backgroundColor: secondaryColor,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ),
      ),

      body: _buildBody(state, bannerHeight),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BODY SWITCHER
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildBody(MovieDetailState state, double bannerHeight) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (state.error != null && state.movie == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 48,
              ),
              const SizedBox(height: 16),
              const Text(
                'Failed to load movie',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.error!,
                style: TextStyle(color: textColor, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () {
                  _animationsStarted = false;
                  ref.read(movieDetailProvider.notifier).clear();
                  ref
                      .read(movieDetailProvider.notifier)
                      .fetchMovieDetail('$baseUrl$titleURL/${widget.movieId}');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: secondaryColor,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final movie = state.movie;
    if (movie == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeTransition(
            opacity: _bannerFade,
            child: _buildBanner(movie, bannerHeight),
          ),
          FadeTransition(
            opacity: _titleFade,
            child: SlideTransition(
              position: _titleSlide,
              child: _buildTitleRow(movie),
            ),
          ),
          FadeTransition(
            opacity: _metaFade,
            child: SlideTransition(
              position: _metaSlide,
              child: _buildMetaInfo(movie),
            ),
          ),
          _buildDivider(),
          FadeTransition(
            opacity: _plotFade,
            child: SlideTransition(
              position: _plotSlide,
              child: _buildStoryPlot(movie),
            ),
          ),
          _buildDivider(),
          FadeTransition(
            opacity: _castFade,
            child: SlideTransition(
              position: _castSlide,
              child: _buildCast(movie),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BANNER
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildBanner(MovieDetailModel movie, double bannerHeight) {
    return Stack(
      children: [
        // Poster
        SizedBox(
          height: bannerHeight,
          width: double.infinity,
          child: movie.posterUrl != null && movie.posterUrl!.isNotEmpty
              ? Image.network(
                  movie.posterUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const _BannerFallback(),
                  loadingBuilder: (_, child, progress) =>
                      progress == null ? child : const _BannerFallback(),
                )
              : const _BannerFallback(),
        ),

        // Gradient fade to background
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 140,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, mainColor],
              ),
            ),
          ),
        ),

        // Info pill (Genre / Type / Duration)
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.62),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _overlayInfo(
                  movie.genres.isNotEmpty
                      ? movie.genres.first.toUpperCase()
                      : '—',
                  'Genre',
                ),
                _vDivider(),
                _overlayInfo(movie.type.toUpperCase(), 'Type'),
                _vDivider(),
                _overlayInfo(
                  movie.duration.isEmpty ? '—' : movie.duration,
                  'Duration',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TITLE ROW
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTitleRow(MovieDetailModel movie) {
    final genreStr = movie.genres.take(2).join('  •  ').toUpperCase();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.name.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  genreStr.isEmpty ? '—' : genreStr,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 12,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Trailer chip
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: secondaryColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: secondaryColor, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.play_circle_outline_rounded,
                    color: secondaryColor,
                    size: 16,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Watch Trailer',
                    style: TextStyle(
                      color: secondaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // META INFO
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildMetaInfo(MovieDetailModel movie) {
    final rating = movie.rating.toStringAsFixed(1);
    final votes = _formatVotes(movie.voteCount);
    final duration = movie.duration.isEmpty ? '—' : movie.duration;
    final year = movie.year != 0 ? '${movie.year}' : '—';
    final country = movie.originCountry.isEmpty ? '—' : movie.originCountry;
    final language = movie.spokenLanguage.isEmpty ? '—' : movie.spokenLanguage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Rating card
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                colors: [
                  Colors.amber.withOpacity(0.15),
                  Colors.orange.withOpacity(0.05),
                ],
              ),
              border: Border.all(
                color: Colors.amber.withOpacity(0.30),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.star_rounded, color: Colors.amber, size: 22),
                const SizedBox(width: 6),
                Text(
                  rating,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                Text('/10', style: TextStyle(color: textColor, fontSize: 13)),
                const SizedBox(width: 10),
                Text(
                  '($votes votes)',
                  style: TextStyle(color: textColor, fontSize: 12),
                ),
              ],
            ),
          ),
        ),

        // Year / Duration / Country
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Row(
            children: [
              _infoBox('Year', year),
              const SizedBox(width: 28),
              _infoBox('Duration', duration),
              const SizedBox(width: 28),
              _infoBox('Country', country),
            ],
          ),
        ),

        // Language
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: _infoBox('Language', language),
        ),

        // Genre chips
        if (movie.genres.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Genres',
                  style: TextStyle(color: textColor, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: movie.genres
                      .map((g) => _GenreChip(label: g))
                      .toList(),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // STORY PLOT
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildStoryPlot(MovieDetailModel movie) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Story Plot',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            movie.plot.isNotEmpty
                ? movie.plot
                : 'No plot information available.',
            style: TextStyle(color: textColor, fontSize: 13, height: 1.7),
          ),
          if (movie.directors.isNotEmpty || movie.writers.isNotEmpty) ...[
            const SizedBox(height: 14),
            if (movie.directors.isNotEmpty)
              _creditRow(
                'Directed by',
                movie.directors.map((d) => d.name).join(', '),
              ),
            if (movie.directors.isNotEmpty && movie.writers.isNotEmpty)
              const SizedBox(height: 6),
            if (movie.writers.isNotEmpty)
              _creditRow(
                'Written by',
                movie.writers.map((w) => w.name).join(', '),
              ),
          ],
        ],
      ),
    );
  }

  Widget _creditRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    ),
  );

  // ─────────────────────────────────────────────────────────────────────────
  // CAST
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildCast(MovieDetailModel movie) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Text(
            'Cast',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(
          height: 110,
          child: movie.actors.isEmpty
              ? Center(
                  child: Text(
                    'No cast information.',
                    style: TextStyle(color: textColor, fontSize: 13),
                  ),
                )
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: movie.actors.length,
                  itemBuilder: (_, i) {
                    final a = movie.actors[i];
                    return _CastTile(name: a.name, imageUrl: a.imageUrl);
                  },
                ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SHARED HELPERS
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildDivider() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
    child: Divider(color: Colors.white.withOpacity(0.08), height: 1),
  );

  Widget _overlayInfo(String value, String label) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
      const SizedBox(height: 3),
      Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
    ],
  );

  Widget _vDivider() =>
      Container(height: 30, width: 1, color: Colors.white.withOpacity(0.15));

  Widget _infoBox(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(color: textColor, fontSize: 11)),
      const SizedBox(height: 3),
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );

  String _formatVotes(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(0)}K';
    return '$count';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUPPORTING WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _BannerFallback extends StatelessWidget {
  const _BannerFallback();
  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white10,
    child: const Center(
      child: Icon(Icons.movie_outlined, color: Colors.white24, size: 64),
    ),
  );
}

class _AppBarCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _AppBarCircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF121011),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    ),
  );
}

class _GenreChip extends StatelessWidget {
  final String label;
  const _GenreChip({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: Colors.white.withOpacity(0.08),
      border: Border.all(color: Colors.white.withOpacity(0.12), width: 1),
    ),
    child: Text(
      label,
      style: const TextStyle(color: Colors.white70, fontSize: 11),
    ),
  );
}

class _CastTile extends StatelessWidget {
  final String name;
  final String? imageUrl;
  const _CastTile({required this.name, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white.withOpacity(0.08),
            backgroundImage: imageUrl != null && imageUrl!.isNotEmpty
                ? NetworkImage(imageUrl!)
                : null,
            child: imageUrl == null || imageUrl!.isEmpty
                ? const Icon(
                    Icons.person_rounded,
                    color: Colors.white38,
                    size: 30,
                  )
                : null,
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 70,
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 10,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
