/// Full-screen celebration shown when one or more cartelas complete a pattern.
library;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows a short, self-dismissing BINGO celebration.
///
/// Tapping anywhere (or letting it run) returns to the board, where the
/// winning line stays highlighted in gold.
Future<void> showBingoCelebration(
  BuildContext context, {
  required String headline,
  required String detail,
  required String hint,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: hint,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          return _BingoCelebration(
            headline: headline,
            detail: detail,
            hint: hint,
          );
        },
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          return FadeTransition(opacity: animation, child: child);
        },
  );
}

class _BingoCelebration extends StatefulWidget {
  const _BingoCelebration({
    required this.headline,
    required this.detail,
    required this.hint,
  });

  final String headline;
  final String detail;
  final String hint;

  @override
  State<_BingoCelebration> createState() => _BingoCelebrationState();
}

class _BingoCelebrationState extends State<_BingoCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..addStatusListener(_onStatus);
    _controller.forward();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_onStatus)
      ..dispose();
    super.dispose();
  }

  void _dismiss() {
    if (mounted) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Animation<double> appear = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.18, curve: Curves.elasticOut),
    );
    final Animation<double> fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.12, curve: Curves.easeOut),
    );
    final Animation<double> drift = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.05, 0.45, curve: Curves.easeOutCubic),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _dismiss,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF0B0618).withValues(alpha: 0.90),
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.25),
                    radius: 1.1,
                    colors: <Color>[
                      AppTheme.winGoldBorder.withValues(alpha: 0.28),
                      const Color(0xFF2B1157).withValues(alpha: 0.20),
                      const Color(0xFF0B0618).withValues(alpha: 0.0),
                    ],
                    stops: const <double>[0, 0.45, 1],
                  ),
                ),
              ),
            ),
            for (final _Spark spark in _sparks)
              Align(
                alignment: spark.align,
                child: FadeTransition(
                  opacity: fade,
                  child: ScaleTransition(
                    scale: reduceMotion
                        ? const AlwaysStoppedAnimation<double>(1)
                        : Tween<double>(begin: 0.2, end: 1.0).animate(
                            CurvedAnimation(
                              parent: _controller,
                              curve: Interval(
                                spark.delay,
                                (spark.delay + 0.16).clamp(0.0, 1.0).toDouble(),
                                curve: Curves.easeOutBack,
                              ),
                            ),
                          ),
                    child: Transform.translate(
                      offset: Offset(0, -18 * drift.value * spark.rise),
                      child: Icon(
                        spark.icon,
                        size: spark.size,
                        color: spark.color,
                      ),
                    ),
                  ),
                ),
              ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: FadeTransition(
                  opacity: fade,
                  child: ScaleTransition(
                    scale: reduceMotion
                        ? const AlwaysStoppedAnimation<double>(1)
                        : appear,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(26, 28, 26, 20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              Color(0xFF341A66),
                              Color(0xFF1D0F3D),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: AppTheme.winGoldBorder,
                            width: 2,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppTheme.winGoldBorder.withValues(
                                alpha: 0.42,
                              ),
                              blurRadius: 40,
                              spreadRadius: 2,
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.45),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.emoji_events_rounded,
                              size: 46,
                              color: AppTheme.winGoldBorder,
                              shadows: <Shadow>[
                                Shadow(
                                  color: AppTheme.winAccent.withValues(
                                    alpha: 0.5,
                                  ),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.headline,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 60,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                  height: 1,
                                  color: AppTheme.winGoldBorder,
                                  shadows: <Shadow>[
                                    Shadow(
                                      color: Color(0xFFFFE07A),
                                      blurRadius: 4,
                                    ),
                                    Shadow(
                                      color: Color(0xCCFFB300),
                                      blurRadius: 22,
                                    ),
                                    Shadow(
                                      color: Color(0x66000000),
                                      blurRadius: 6,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              height: 2,
                              width: 64,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: <Color>[
                                    Colors.transparent,
                                    AppTheme.winGoldBorder,
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              widget.detail,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                height: 1.35,
                                color: Color(0xFFF7F0DF),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              widget.hint,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _Spark {
  const _Spark({
    required this.align,
    required this.icon,
    required this.color,
    required this.size,
    required this.delay,
    this.rise = 1,
  });

  final Alignment align;
  final IconData icon;
  final Color color;
  final double size;
  final double delay;
  final double rise;
}

const List<_Spark> _sparks = <_Spark>[
  _Spark(
    align: Alignment(-0.82, -0.78),
    icon: Icons.star_rounded,
    color: Color(0xFFFFD76A),
    size: 30,
    delay: 0.02,
  ),
  _Spark(
    align: Alignment(-0.55, -0.9),
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFF7CE0B3),
    size: 20,
    delay: 0.08,
  ),
  _Spark(
    align: Alignment(0.15, -0.92),
    icon: Icons.star_rounded,
    color: Color(0xFFFF9EC7),
    size: 24,
    delay: 0.05,
  ),
  _Spark(
    align: Alignment(0.7, -0.82),
    icon: Icons.circle,
    color: Color(0xFF9FB8FF),
    size: 12,
    delay: 0.12,
    rise: 1.6,
  ),
  _Spark(
    align: Alignment(0.86, -0.6),
    icon: Icons.star_rounded,
    color: Color(0xFFFFD76A),
    size: 22,
    delay: 0.03,
  ),
  _Spark(
    align: Alignment(-0.9, -0.4),
    icon: Icons.circle,
    color: Color(0xFFFFB86B),
    size: 10,
    delay: 0.14,
    rise: 1.8,
  ),
  _Spark(
    align: Alignment(-0.78, 0.62),
    icon: Icons.star_rounded,
    color: Color(0xFF7CE0B3),
    size: 20,
    delay: 0.1,
  ),
  _Spark(
    align: Alignment(0.8, 0.55),
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFFFFD76A),
    size: 26,
    delay: 0.06,
  ),
  _Spark(
    align: Alignment(0.92, 0.2),
    icon: Icons.circle,
    color: Color(0xFF7CE0B3),
    size: 9,
    delay: 0.16,
    rise: 2,
  ),
  _Spark(
    align: Alignment(-0.92, 0.15),
    icon: Icons.circle,
    color: Color(0xFFFF9EC7),
    size: 11,
    delay: 0.09,
    rise: 1.5,
  ),
  _Spark(
    align: Alignment(-0.35, 0.88),
    icon: Icons.star_rounded,
    color: Color(0xFF9FB8FF),
    size: 18,
    delay: 0.13,
  ),
  _Spark(
    align: Alignment(0.45, 0.9),
    icon: Icons.circle,
    color: Color(0xFFFFD76A),
    size: 10,
    delay: 0.17,
    rise: 2.2,
  ),
];
