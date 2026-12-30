import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../widgets/oppora_scope.dart';
import 'home_shell_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 2800),
    this.onFinished,
  });

  final Duration duration;
  final VoidCallback? onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _ambientController;
  late final AnimationController _loaderController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoRotation;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _titleFade;
  late final Animation<double> _taglineFade;
  late final Animation<double> _loaderFade;
  late final Animation<double> _floatingFade;

  bool _navigated = false;

  static const _floatingPairs = <_FloatingPairSpec>[
    _FloatingPairSpec(
      word: 'Hot',
      opposite: 'Cold',
      icon: Icons.thermostat_rounded,
      alignment: Alignment(-0.82, -0.68),
      phase: 0.0,
      amplitude: 10,
      showOnCompact: true,
    ),
    _FloatingPairSpec(
      word: 'Light',
      opposite: 'Dark',
      icon: Icons.brightness_6_rounded,
      alignment: Alignment(0.82, -0.58),
      phase: 1.1,
      amplitude: 12,
      showOnCompact: true,
    ),
    _FloatingPairSpec(
      word: 'Fast',
      opposite: 'Slow',
      icon: Icons.speed_rounded,
      alignment: Alignment(-0.86, 0.50),
      phase: 2.3,
      amplitude: 9,
      showOnCompact: true,
    ),
    _FloatingPairSpec(
      word: 'Open',
      opposite: 'Closed',
      icon: Icons.door_front_door_outlined,
      alignment: Alignment(0.84, 0.44),
      phase: 3.4,
      amplitude: 11,
      showOnCompact: true,
    ),
    _FloatingPairSpec(
      word: 'Rise',
      opposite: 'Fall',
      icon: Icons.trending_up_rounded,
      alignment: Alignment(-0.62, -0.18),
      phase: 4.5,
      amplitude: 13,
      showOnCompact: false,
    ),
    _FloatingPairSpec(
      word: 'Calm',
      opposite: 'Anxious',
      icon: Icons.air_rounded,
      alignment: Alignment(0.66, -0.06),
      phase: 5.2,
      amplitude: 10,
      showOnCompact: false,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _loaderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _logoScale = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _logoRotation = Tween<double>(begin: -0.08, end: 0.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
      ),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.28, 0.72, curve: Curves.easeOutCubic),
      ),
    );
    _titleFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.28, 0.68, curve: Curves.easeOut),
    );
    _taglineFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.45, 0.85, curve: Curves.easeOut),
    );
    _floatingFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.2, 0.9, curve: Curves.easeOut),
    );
    _loaderFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
    );

    _introController.forward();
    _scheduleNavigation();
  }

  Future<void> _scheduleNavigation() async {
    await Future<void>.delayed(widget.duration);
    if (!mounted || _navigated) return;

    final controller = OpporaScope.of(context);
    if (!controller.isInitialized) {
      await controller.init();
    }
    if (!mounted || _navigated) return;

    _navigated = true;
    if (widget.onFinished != null) {
      widget.onFinished!();
      return;
    }

    final destination = controller.hasCompletedOnboarding
        ? const HomeShellScreen()
        : const OnboardingScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 620),
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _introController.dispose();
    _ambientController.dispose();
    _loaderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;
          final visiblePairs = _floatingPairs
              .where((spec) => isWide || spec.showOnCompact)
              .toList();

          return DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 0.34, 0.68, 1.0],
                colors: [
                  Color(0xFF4C1D95), // Deep royal purple
                  Color(0xFF7C3AED), // Vibrant violet
                  Color(0xFFD8B4FE), // Luminous lavender
                  Color(0xFFFFFFFF), // Crisp white
                ],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Ambient radial glow orbs for depth
                AnimatedBuilder(
                  animation: _ambientController,
                  builder: (_, _) {
                    final t = _ambientController.value * 2 * math.pi;
                    return CustomPaint(
                      painter: _AmbientOrbsPainter(phase: t),
                    );
                  },
                ),

                // Floating opposite-word illustrations
                FadeTransition(
                  opacity: _floatingFade,
                  child: AnimatedBuilder(
                    animation: _ambientController,
                    builder: (_, _) {
                      final t = _ambientController.value * 2 * math.pi;
                      return Stack(
                        children: [
                          for (final spec in visiblePairs)
                            Align(
                              alignment: spec.alignment,
                              child: Transform.translate(
                                offset: Offset(
                                  math.cos(t + spec.phase) * 5,
                                  math.sin(t + spec.phase) * spec.amplitude,
                                ),
                                child: _FloatingOppositePill(spec: spec),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),

                // Center logo, typography & smooth loading animation
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.xxl,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(flex: 3),

                        // Animated OPPORA emblem
                        AnimatedBuilder(
                          animation: Listenable.merge([
                            _introController,
                            _ambientController,
                          ]),
                          builder: (_, _) {
                            final pulse =
                                1.0 + math.sin(_ambientController.value * 2 * math.pi) * 0.035;
                            return Opacity(
                              opacity: _logoFade.value,
                              child: Transform.scale(
                                scale: _logoScale.value * pulse,
                                child: Transform.rotate(
                                  angle: _logoRotation.value,
                                  child: _OpporaEmblem(
                                    glowStrength: 0.5 +
                                        0.5 *
                                            math.sin(
                                              _ambientController.value * 2 * math.pi,
                                            ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Brand wordmark
                        FadeTransition(
                          opacity: _titleFade,
                          child: SlideTransition(
                            position: _titleSlide,
                            child: Text(
                              AppConstants.appName,
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontSize: isWide ? 48 : 40,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 6.0,
                                color: Colors.white,
                                shadows: const [
                                  Shadow(
                                    color: Color(0x403B0764),
                                    blurRadius: 18,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),

                        // Subtitle
                        FadeTransition(
                          opacity: _taglineFade,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              AppConstants.appTagline,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: const Color(0xFF3B0764),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),

                        const Spacer(flex: 2),

                        // Smooth loading indicator
                        FadeTransition(
                          opacity: _loaderFade,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _SmoothShimmerBar(controller: _loaderController),
                              const SizedBox(height: AppSpacing.sm),
                              _PulsingStatusText(controller: _loaderController),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OpporaEmblem extends StatelessWidget {
  const _OpporaEmblem({required this.glowStrength});

  final double glowStrength;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 118,
      height: 118,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.16 + glowStrength * 0.08),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.42),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5B21B6)
                .withValues(alpha: 0.28 + glowStrength * 0.14),
            blurRadius: 34 + glowStrength * 12,
            spreadRadius: 4,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFFFFF),
                Color(0xFFF3E8FF),
              ],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2E3B0764),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.swap_horiz_rounded,
            size: 46,
            color: Color(0xFF6D28D9),
          ),
        ),
      ),
    );
  }
}

class _FloatingPairSpec {
  const _FloatingPairSpec({
    required this.word,
    required this.opposite,
    required this.icon,
    required this.alignment,
    required this.phase,
    required this.amplitude,
    required this.showOnCompact,
  });

  final String word;
  final String opposite;
  final IconData icon;
  final Alignment alignment;
  final double phase;
  final double amplitude;
  final bool showOnCompact;
}

class _FloatingOppositePill extends StatelessWidget {
  const _FloatingOppositePill({required this.spec});

  final _FloatingPairSpec spec;

  @override
  Widget build(BuildContext context) {
    final isBottom = spec.alignment.y > 0.2;
    final foreground =
        isBottom ? const Color(0xFF4C1D95) : const Color(0xFFFFFFFF);
    final background = isBottom
        ? Colors.white.withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.16);
    final border = isBottom
        ? const Color(0xFF8B5CF6).withValues(alpha: 0.28)
        : Colors.white.withValues(alpha: 0.34);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4C1D95).withValues(alpha: isBottom ? 0.10 : 0.16),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(spec.icon, size: 15, color: foreground.withValues(alpha: 0.9)),
          const SizedBox(width: 6),
          Text(
            spec.word,
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.swap_horiz_rounded,
              size: 14,
              color: isBottom
                  ? const Color(0xFF7C3AED)
                  : const Color(0xFFE9D5FF),
            ),
          ),
          Text(
            spec.opposite,
            style: TextStyle(
              color: isBottom
                  ? const Color(0xFF6D28D9)
                  : const Color(0xFFF3E8FF),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmoothShimmerBar extends StatelessWidget {
  const _SmoothShimmerBar({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 196,
      height: 6,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: AnimatedBuilder(
          animation: controller,
          builder: (_, _) {
            final progress = Curves.easeInOut.transform(controller.value);
            return Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: const Color(0xFF5B21B6).withValues(alpha: 0.16),
                ),
                FractionallySizedBox(
                  alignment: Alignment(-1.4 + progress * 2.8, 0),
                  widthFactor: 0.44,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(999)),
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF9333EA),
                          Color(0xFF5B21B6),
                          Color(0xFFA855F7),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PulsingStatusText extends StatelessWidget {
  const _PulsingStatusText({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        final dotCount = ((controller.value * 4).floor() % 3) + 1;
        final dots = '.' * dotCount;
        return Text(
          'Preparing your words$dots',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF4C1D95).withValues(alpha: 0.85),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
        );
      },
    );
  }
}

class _AmbientOrbsPainter extends CustomPainter {
  const _AmbientOrbsPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final topOrbCenter = Offset(
      size.width * 0.22 + math.sin(phase) * 18,
      size.height * 0.16 + math.cos(phase) * 14,
    );
    final midOrbCenter = Offset(
      size.width * 0.82 + math.cos(phase) * 20,
      size.height * 0.34 + math.sin(phase) * 16,
    );
    final bottomOrbCenter = Offset(
      size.width * 0.50 + math.sin(phase * 0.7) * 14,
      size.height * 0.88 + math.cos(phase * 0.7) * 10,
    );

    canvas.drawCircle(
      topOrbCenter,
      size.shortestSide * 0.34,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(center: topOrbCenter, radius: size.shortestSide * 0.34),
        ),
    );

    canvas.drawCircle(
      midOrbCenter,
      size.shortestSide * 0.28,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFF3E8FF).withValues(alpha: 0.32),
            const Color(0xFFF3E8FF).withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(center: midOrbCenter, radius: size.shortestSide * 0.28),
        ),
    );

    canvas.drawCircle(
      bottomOrbCenter,
      size.shortestSide * 0.38,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFDDD6FE).withValues(alpha: 0.35),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(
            center: bottomOrbCenter,
            radius: size.shortestSide * 0.38,
          ),
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _AmbientOrbsPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
