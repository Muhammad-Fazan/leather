import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/bloc/bloc.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_nav_bar.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/presentation/bloc/catalog_bloc.dart';
import '../cubit/home_scroll_cubit.dart';
import '../widgets/banner_video.dart';
import '../widgets/cinematic_hero.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncScroll();
      final catalog = context.read<CatalogBloc>();
      if (catalog.state.status == CatalogStatus.initial) {
        catalog.add(const CatalogStarted());
      }
    });
  }

  void _syncScroll() {
    final vh = MediaQuery.sizeOf(context).height;
    final offset = _controller.offset;
    context.read<HomeScrollCubit>().onScroll(
          offset: offset,
          viewportHeight: vh,
        );
    if (kIsWeb) {
      final trackHeight = HomeScrollCubit.trackHeightFor(vh);
      // Shop starts at the end of the runway. Keep the last video frame
      // until that next screen has actually covered the viewport.
      final shopTop = trackHeight - offset;
      setBannerVideoVisible(shopTop > vh * 0.08);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_syncScroll);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vh = MediaQuery.sizeOf(context).height;
    final trackHeight = HomeScrollCubit.trackHeightFor(vh);

    return Scaffold(
      backgroundColor: Colors.black,
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollUpdateNotification ||
              notification is OverscrollNotification) {
            _syncScroll();
          }
          return false;
        },
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: vh,
              child: CinematicHero(height: vh),
            ),
            ListView(
              controller: _controller,
              physics: const AlwaysScrollableScrollPhysics(
                parent: ClampingScrollPhysics(),
              ),
              children: [
                SizedBox(height: trackHeight),
                const _ShopBelowVideo(),
              ],
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: BlocBuilder<CartBloc, CartState>(
                builder: (context, cart) {
                  return GlassNavBar(
                    cartCount: cart.totalCount,
                    onHome: () => context.goHome(),
                    onShop: () => context.openShop(),
                    onCart: () => context.openCart(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Front page after the film: wallets → bags → jackets.
class _ShopBelowVideo extends StatelessWidget {
  const _ShopBelowVideo();

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return ColoredBox(
      color: Colors.black,
      child: Column(
        children: [
          _PieceChapter(
            height: h,
            index: '01',
            kicker: 'WALLETS',
            title: 'The bifold',
            line: 'Opens in your hand. Room for cards,\ncash, and the rest of the day.',
            price: 'From \$148',
            button: 'Shop wallets',
            image: AppAssets.wallet05,
            category: ProductCategory.wallets,
            nextLabel: 'Next — bags',
          ),
          _PieceChapter(
            height: h,
            index: '02',
            kicker: 'BAGS',
            title: 'The carry',
            line: 'Quiet leather for the commute\nand the weekend away.',
            price: 'From \$420',
            button: 'Shop bags',
            image: AppAssets.bagCarry,
            video: AppAssets.bagVideo,
            category: ProductCategory.bags,
            nextLabel: 'Next — jackets',
          ),
          _PieceChapter(
            height: h,
            index: '03',
            kicker: 'JACKETS',
            title: 'The jacket',
            line: 'Wear it in. It softens, darkens,\nand keeps the years with you.',
            price: 'From \$680',
            button: 'Shop jackets',
            image: AppAssets.jacketRider,
            category: ProductCategory.jackets,
            nextLabel: 'Shop the full collection',
          ),
          const _HomeFooter(),
        ],
      ),
    );
  }
}

class _PieceChapter extends StatefulWidget {
  const _PieceChapter({
    required this.height,
    required this.index,
    required this.kicker,
    required this.title,
    required this.line,
    required this.price,
    required this.button,
    required this.image,
    required this.category,
    required this.nextLabel,
    this.video,
  });

  final double height;
  final String index;
  final String kicker;
  final String title;
  final String line;
  final String price;
  final String button;
  final String image;
  final String? video;
  final ProductCategory category;
  final String nextLabel;

  @override
  State<_PieceChapter> createState() => _PieceChapterState();
}

class _PieceChapterState extends State<_PieceChapter> {
  ScrollPosition? _position;
  VideoPlayerController? _player;
  double _reveal = 0;
  var _played = false;

  @override
  void initState() {
    super.initState();
    final video = widget.video;
    if (video == null) return;
    final player = VideoPlayerController.asset(video);
    _player = player;
    player.initialize().then((_) async {
      if (!mounted) return;
      await player.setLooping(true);
      await player.setVolume(0);
      setState(() {});
      _syncPlayback();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (!identical(next, _position)) {
      _position?.removeListener(_onScroll);
      _position = next;
      _position?.addListener(_onScroll);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    _player?.dispose();
    super.dispose();
  }

  void _syncPlayback() {
    final player = _player;
    if (player == null || !player.value.isInitialized) return;
    if (_reveal > 0.45) {
      if (!player.value.isPlaying) player.play();
    } else if (player.value.isPlaying) {
      player.pause();
    }
  }

  void _onScroll() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final dy = box.localToGlobal(Offset.zero).dy;
    final next = (1 - (dy / widget.height)).clamp(0.0, 1.0);
    final changed = (next - _reveal).abs() >= 0.02;
    final play = !_played && next > 0.12;
    if (changed || play) {
      setState(() {
        _reveal = next;
        if (play) _played = true;
      });
    }
    _syncPlayback();
  }

  void _open() {
    context.read<CatalogBloc>().add(CatalogCategorySelected(widget.category));
    context.openShop();
  }

  Widget _picture() {
    final player = _player;
    if (player != null && player.value.isInitialized) {
      return FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: player.value.size.width,
          height: player.value.size.height,
          child: VideoPlayer(player),
        ),
      );
    }
    return Image.asset(
      widget.image,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 760;

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: ColoredBox(
        color: const Color(0xFF070605),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: _open,
                child: _picture(),
              )
                  .animate(target: _played ? 1 : 0)
                  .slideY(
                    begin: 0.04,
                    end: 0,
                    duration: 700.ms,
                    curve: Curves.easeOutCubic,
                  ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFF070605).withValues(alpha: 0.78),
                    const Color(0xFF070605).withValues(alpha: 0.42),
                    const Color(0xFF070605).withValues(alpha: 0.08),
                  ],
                  stops: const [0, 0.38, 0.72],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(narrow ? 24 : 48, 110, 24, 32),
              child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.index}  ·  ${widget.kicker}',
                        style: const TextStyle(
                          color: AppColors.amber,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        widget.title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: narrow ? 52 : 88,
                          fontWeight: FontWeight.w700,
                          height: 0.95,
                          letterSpacing: -1.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Text(
                          widget.line,
                          style: const TextStyle(
                            color: Color(0xFFD2C8BE),
                            fontSize: 17,
                            height: 1.45,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.price,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: _open,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          shape: const RoundedRectangleBorder(),
                        ),
                        child: Text(
                          widget.button,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        widget.nextLabel,
                        style: const TextStyle(
                          color: Color(0xFF9A9086),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  )
                      .animate(target: _played ? 1 : 0)
                      .slideY(
                        begin: 0.03,
                        end: 0,
                        duration: 640.ms,
                        curve: Curves.easeOutCubic,
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeFooter extends StatelessWidget {
  const _HomeFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF080808),
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 48),
      child: Column(
        children: [
          Text(
            'LEATHER',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  letterSpacing: 4,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Scroll the film. Then shop the piece you want.',
            style: TextStyle(color: Color(0xFF8A8A8A), fontSize: 14),
          ),
        ],
      ),
    );
  }
}
