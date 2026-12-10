import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/auth_cubit.dart';
import '../../logic/auth_state.dart';

class DeltiSplashScreen extends StatefulWidget {
  final Widget? nextScreen;
  final Duration duration;

  const DeltiSplashScreen({
    super.key,
    this.nextScreen,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<DeltiSplashScreen> createState() => _DeltiSplashScreenState();
}

class _DeltiSplashScreenState extends State<DeltiSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _progressController;
  late final AnimationController _pulseController;

  late final Animation<double> _chevronFade;
  late final Animation<double> _chevronSlide;
  late final Animation<double> _fig1Slide;
  late final Animation<double> _fig1Fade;
  late final Animation<double> _fig2Slide;
  late final Animation<double> _fig2Fade;
  late final Animation<double> _fig3Slide;
  late final Animation<double> _fig3Fade;
  late final Animation<double> _wordmarkFade;
  late final Animation<double> _wordmarkSlide;
  late final Animation<double> _chevronPulse;

  Timer? _navigationTimer;
  bool _minDurationElapsed = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _chevronFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.00, 0.16, curve: Curves.easeOut),
    );

    _chevronSlide = Tween<double>(begin: -48.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.16, 0.62, curve: Curves.easeInOutCubic),
      ),
    );

    _fig1Fade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.20, 0.36, curve: Curves.easeOut),
    );
    _fig1Slide = Tween<double>(begin: -8.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.20, 0.40, curve: Curves.easeOutBack),
      ),
    );

    _fig2Fade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.34, 0.50, curve: Curves.easeOut),
    );
    _fig2Slide = Tween<double>(begin: -8.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.34, 0.54, curve: Curves.easeOutBack),
      ),
    );

    _fig3Fade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.48, 0.64, curve: Curves.easeOut),
    );
    _fig3Slide = Tween<double>(begin: -8.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.48, 0.68, curve: Curves.easeOutBack),
      ),
    );

    _wordmarkFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.66, 0.98, curve: Curves.easeOut),
    );
    _wordmarkSlide = Tween<double>(begin: -10.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.66, 0.98, curve: Curves.easeOutCubic),
      ),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..repeat(reverse: true);

    _chevronPulse = Tween<double>(begin: 0, end: 3.5).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _entryController.forward();
    _progressController.forward();

    _navigationTimer = Timer(widget.duration, () {
      if (!mounted) return;
      _minDurationElapsed = true;
      _tryNavigate(context.read<AuthCubit>().state);
    });
  }

  void _tryNavigate(AuthState state) {
    if (!_minDurationElapsed || _hasNavigated || !mounted) return;

    if (widget.nextScreen != null) {
      _hasNavigated = true;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 350),
          pageBuilder: (_, __, ___) => widget.nextScreen!,
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
      return;
    }

    if (state is Authenticated) {
      _hasNavigated = true;
      Navigator.of(context).pushReplacementNamed(
        state.user.isProvider ? 'ProviderHome' : 'ClientHome',
      );
    } else if (state is Unauthenticated || state is AuthError) {
      _hasNavigated = true;
      Navigator.of(context).pushReplacementNamed('Login');
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _entryController.dispose();
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color bgCream = Color(0xFFFDFBF7);
    const Color brandNavy = Color(0xFF1E3254);
    const Color brandGold = Color(0xFFFBB71B);

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) => _tryNavigate(state),
      child: Scaffold(
        backgroundColor: bgCream,
        body: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: _DeltiCornerWavesPainter()),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: Listenable.merge([
                      _entryController,
                      _pulseController,
                    ]),
                    builder: (context, _) {
                      final double activePulse = _entryController.isCompleted
                          ? _chevronPulse.value
                          : 0.0;

                      return DeltiExactLogo(
                        scale: 1.32,
                        fig1Offset: _fig1Slide.value,
                        fig1Opacity: _fig1Fade.value,
                        fig2Offset: _fig2Slide.value,
                        fig2Opacity: _fig2Fade.value,
                        fig3Offset: _fig3Slide.value,
                        fig3Opacity: _fig3Fade.value,
                        chevronOffset: _chevronSlide.value + activePulse,
                        chevronOpacity: _chevronFade.value,
                        wordmarkOpacity: _wordmarkFade.value,
                        wordmarkOffset: _wordmarkSlide.value,
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  Container(
                    width: 132,
                    height: 3.5,
                    decoration: BoxDecoration(
                      color: brandNavy.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    alignment: Alignment.centerLeft,
                    child: AnimatedBuilder(
                      animation: _progressController,
                      builder: (context, _) {
                        return FractionallySizedBox(
                          widthFactor: _progressController.value,
                          child: Container(
                            decoration: BoxDecoration(
                              color: brandGold,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 42,
              child: FadeTransition(
                opacity: _wordmarkFade,
                child: Text(
                  'No more waiting in line',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: brandNavy.withOpacity(0.55),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DeltiExactLogo extends StatelessWidget {
  final double scale;
  final double fig1Offset;
  final double fig1Opacity;
  final double fig2Offset;
  final double fig2Opacity;
  final double fig3Offset;
  final double fig3Opacity;
  final double chevronOffset;
  final double chevronOpacity;
  final double wordmarkOpacity;
  final double wordmarkOffset;

  const DeltiExactLogo({
    super.key,
    this.scale = 1.0,
    this.fig1Offset = 0,
    this.fig1Opacity = 1,
    this.fig2Offset = 0,
    this.fig2Opacity = 1,
    this.fig3Offset = 0,
    this.fig3Opacity = 1,
    this.chevronOffset = 0,
    this.chevronOpacity = 1,
    this.wordmarkOpacity = 1,
    this.wordmarkOffset = 0,
  });

  @override
  Widget build(BuildContext context) {
    const Color brandNavy = Color(0xFF1E3254);
    const Color brandGold = Color(0xFFFBB71B);

    return Transform.scale(
      scale: scale,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 78,
            height: 44,
            child: CustomPaint(
              painter: _DeltiQueueMarkPainter(
                navyColor: brandNavy,
                goldColor: brandGold,
                fig1Offset: fig1Offset,
                fig1Opacity: fig1Opacity,
                fig2Offset: fig2Offset,
                fig2Opacity: fig2Opacity,
                fig3Offset: fig3Offset,
                fig3Opacity: fig3Opacity,
                chevronOffset: chevronOffset,
                chevronOpacity: chevronOpacity,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Transform.translate(
            offset: Offset(wordmarkOffset, 0),
            child: Opacity(
              opacity: wordmarkOpacity.clamp(0.0, 1.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  const Text(
                    'Delt',
                    style: TextStyle(
                      color: brandNavy,
                      fontSize: 33,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      height: 1.0,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 1.5),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6.2,
                          height: 6.2,
                          decoration: const BoxDecoration(
                            color: brandGold,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(height: 2.6),
                        Container(
                          width: 5.8,
                          height: 17.5,
                          decoration: BoxDecoration(
                            color: brandNavy,
                            borderRadius: BorderRadius.circular(1.2),
                          ),
                        ),
                      ],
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
}

class _DeltiQueueMarkPainter extends CustomPainter {
  final Color navyColor;
  final Color goldColor;
  final double fig1Offset;
  final double fig1Opacity;
  final double fig2Offset;
  final double fig2Opacity;
  final double fig3Offset;
  final double fig3Opacity;
  final double chevronOffset;
  final double chevronOpacity;

  _DeltiQueueMarkPainter({
    required this.navyColor,
    required this.goldColor,
    required this.fig1Offset,
    required this.fig1Opacity,
    required this.fig2Offset,
    required this.fig2Opacity,
    required this.fig3Offset,
    required this.fig3Opacity,
    required this.chevronOffset,
    required this.chevronOpacity,
  });

  void _drawPerson(
    Canvas canvas, {
    required double centerX,
    required double bottomY,
    required double headRadius,
    required double bodyWidth,
    required double bodyHeight,
    required Color color,
    required double opacity,
  }) {
    if (opacity <= 0) return;
    final paint = Paint()
      ..color = color.withOpacity(opacity.clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;

    final bodyTop = bottomY - bodyHeight;
    final headCenterY = bodyTop - headRadius - 1.6;

    canvas.drawCircle(Offset(centerX, headCenterY), headRadius, paint);

    final rrect = RRect.fromLTRBAndCorners(
      centerX - bodyWidth / 2,
      bodyTop,
      centerX + bodyWidth / 2,
      bottomY,
      topLeft: Radius.circular(bodyWidth * 0.45),
      topRight: Radius.circular(bodyWidth * 0.45),
      bottomLeft: const Radius.circular(2.0),
      bottomRight: const Radius.circular(2.0),
    );
    canvas.drawRRect(rrect, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double baselineY = 39.0;

    _drawPerson(
      canvas,
      centerX: 9.0 + fig1Offset,
      bottomY: baselineY,
      headRadius: 4.3,
      bodyWidth: 12.0,
      bodyHeight: 11.5,
      color: navyColor,
      opacity: fig1Opacity,
    );

    _drawPerson(
      canvas,
      centerX: 24.5 + fig2Offset,
      bottomY: baselineY,
      headRadius: 5.3,
      bodyWidth: 15.0,
      bodyHeight: 14.5,
      color: navyColor,
      opacity: fig2Opacity,
    );

    _drawPerson(
      canvas,
      centerX: 43.0 + fig3Offset,
      bottomY: baselineY,
      headRadius: 6.4,
      bodyWidth: 18.0,
      bodyHeight: 17.5,
      color: goldColor,
      opacity: fig3Opacity,
    );

    if (chevronOpacity > 0) {
      final chevronPaint = Paint()
        ..color = goldColor.withOpacity(chevronOpacity.clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final path = Path()
        ..moveTo(58.5 + chevronOffset, 10.5)
        ..lineTo(70.5 + chevronOffset, 24.5)
        ..lineTo(58.5 + chevronOffset, 38.5);

      canvas.drawPath(path, chevronPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DeltiQueueMarkPainter oldDelegate) => true;
}

class _DeltiCornerWavesPainter extends CustomPainter {
  const _DeltiCornerWavesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final softWave = Paint()..color = const Color(0xFFFEF3C7).withOpacity(0.85);
    final warmWave = Paint()..color = const Color(0xFFFDE68A).withOpacity(0.55);

    final topOuter = Path()
      ..moveTo(size.width * 0.35, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.14)
      ..quadraticBezierTo(
        size.width * 0.65,
        size.height * 0.12,
        size.width * 0.35,
        0,
      )
      ..close();
    canvas.drawPath(topOuter, softWave);

    final topInner = Path()
      ..moveTo(size.width * 0.55, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.08)
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.07,
        size.width * 0.55,
        0,
      )
      ..close();
    canvas.drawPath(topInner, warmWave);

    final bottomOuter = Path()
      ..moveTo(0, size.height * 0.86)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.88,
        size.width * 0.65,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bottomOuter, softWave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}