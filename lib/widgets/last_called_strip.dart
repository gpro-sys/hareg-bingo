/// Animated header cluster showing the most recently marked numbers.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../models/bingo_ball.dart';
import '../theme/app_theme.dart';
import 'ball_widget.dart';

const Duration _motionDuration = Duration(milliseconds: 480);
const Interval _travelInterval = Interval(
  0.0,
  0.64,
  curve: Curves.easeOutCubic,
);
const Interval _pulseInterval = Interval(0.08, 0.9, curve: Curves.easeOutCubic);

List<double> _sizesFor(bool compact) =>
    compact ? const <double>[27, 22, 16] : const <double>[32, 25, 20];

double _gapFor(bool compact) => compact ? 2 : 3;
double _heightFor(bool compact) => compact ? 32 : 36;

double _widthFor(bool compact) {
  final List<double> sizes = _sizesFor(compact);
  return sizes.fold<double>(0, (double sum, double size) => sum + size) +
      _gapFor(compact) * (sizes.length - 1);
}

class _BallGeometry {
  const _BallGeometry({
    required this.centerX,
    required this.centerY,
    required this.size,
    required this.opacity,
  });

  final double centerX;
  final double centerY;
  final double size;
  final double opacity;
}

class _BallVisual {
  const _BallVisual({
    required this.number,
    required this.from,
    required this.to,
    required this.pulse,
    required this.latest,
    required this.exiting,
  });

  final int number;
  final _BallGeometry from;
  final _BallGeometry to;
  final bool pulse;
  final bool latest;
  final bool exiting;
}

/// Three glossy balls showing the last called numbers, newest and largest
/// first, immediately after the app name.
///
/// The strip reserves a fixed width so the app bar does not jump when the
/// first number arrives. A new number pops into the leading slot with a glow
/// while older balls slide right and shrink; the oldest fades away.
class LastCalledStrip extends StatefulWidget {
  const LastCalledStrip({
    super.key,
    required this.numbers,
    this.compact = false,
  });

  /// Marked numbers, newest first. Only the first three are displayed.
  final List<int> numbers;

  /// Uses tighter dimensions so the strip fits beside the app title on narrow
  /// phones.
  final bool compact;

  @override
  State<LastCalledStrip> createState() => _LastCalledStripState();
}

class _LastCalledStripState extends State<LastCalledStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<_BallVisual> _entries = <_BallVisual>[];
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _motionDuration)
      ..value = 1
      ..addStatusListener(_onStatus);
    _syncImmediate();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(covariant LastCalledStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool numbersChanged = !listEquals(widget.numbers, oldWidget.numbers);
    final bool compactChanged = widget.compact != oldWidget.compact;
    if (!numbersChanged && !compactChanged) {
      return;
    }
    if (compactChanged || _reduceMotion) {
      _controller.stop();
      _syncImmediate();
      return;
    }
    _animateTo(widget.numbers);
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_onStatus)
      ..dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) {
      return;
    }
    if (_entries.any((_BallVisual entry) => entry.exiting)) {
      setState(() {
        _entries.removeWhere((_BallVisual entry) => entry.exiting);
      });
    }
  }

  List<int> get _visibleNumbers =>
      widget.numbers.take(3).toList(growable: false);

  void _syncImmediate() {
    _entries.clear();
    final List<int> numbers = _visibleNumbers;
    for (int i = 0; i < numbers.length; i++) {
      final _BallGeometry geometry = _slotGeometry(i);
      _entries.add(
        _BallVisual(
          number: numbers[i],
          from: geometry,
          to: geometry,
          pulse: false,
          latest: i == 0,
          exiting: false,
        ),
      );
    }
  }

  void _animateTo(List<int> numbers) {
    final double oldProgress = _controller.value;
    final Map<int, ({_BallGeometry geometry, _BallVisual entry})> previous =
        <int, ({_BallGeometry geometry, _BallVisual entry})>{
          for (final _BallVisual entry in _entries)
            if (!entry.exiting)
              entry.number: (
                geometry: _geometryAt(entry, oldProgress),
                entry: entry,
              ),
        };

    final List<_BallVisual> next = <_BallVisual>[];
    final List<int> visible = numbers.take(3).toList(growable: false);
    for (int i = 0; i < visible.length; i++) {
      final int number = visible[i];
      final _BallGeometry target = _slotGeometry(i);
      final ({_BallGeometry geometry, _BallVisual entry})? old = previous
          .remove(number);
      if (old != null) {
        next.add(
          _BallVisual(
            number: number,
            from: old.geometry,
            to: target,
            pulse: false,
            latest: i == 0,
            exiting: false,
          ),
        );
      } else {
        next.add(
          _BallVisual(
            number: number,
            from: _entryGeometry(target),
            to: target,
            pulse: i == 0,
            latest: i == 0,
            exiting: false,
          ),
        );
      }
    }

    for (final ({_BallGeometry geometry, _BallVisual entry}) old
        in previous.values) {
      next.add(
        _BallVisual(
          number: old.entry.number,
          from: old.geometry,
          to: _exitGeometry(old.geometry),
          pulse: false,
          latest: false,
          exiting: true,
        ),
      );
    }

    _entries
      ..clear()
      ..addAll(next);
    _controller.forward(from: 0);
  }

  _BallGeometry _slotGeometry(int index) {
    final List<double> sizes = _sizesFor(widget.compact);
    final double gap = _gapFor(widget.compact);
    double left = 0;
    for (int i = 0; i < index; i++) {
      left += sizes[i] + gap;
    }
    final double size = sizes[index];
    return _BallGeometry(
      centerX: left + size / 2,
      centerY: _heightFor(widget.compact) / 2,
      size: size,
      opacity: 1,
    );
  }

  _BallGeometry _entryGeometry(_BallGeometry target) => _BallGeometry(
    centerX: target.centerX,
    centerY: target.centerY,
    size: target.size * 0.55,
    opacity: 0,
  );

  _BallGeometry _exitGeometry(_BallGeometry from) => _BallGeometry(
    centerX: from.centerX + 6,
    centerY: from.centerY,
    size: from.size * 0.55,
    opacity: 0,
  );

  _BallGeometry _geometryAt(_BallVisual entry, double progress) {
    final double t = _travelInterval.transform(progress.clamp(0, 1));
    return _BallGeometry(
      centerX: lerpDouble(entry.from.centerX, entry.to.centerX, t)!,
      centerY: lerpDouble(entry.from.centerY, entry.to.centerY, t)!,
      size: lerpDouble(entry.from.size, entry.to.size, t)!,
      opacity: lerpDouble(entry.from.opacity, entry.to.opacity, t)!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<int> visible = _visibleNumbers;
    return Semantics(
      container: true,
      label: visible.isEmpty ? null : visible.join(', '),
      child: ExcludeSemantics(
        child: SizedBox(
          key: const ValueKey<String>('last-called-strip'),
          width: _widthFor(widget.compact),
          height: _heightFor(widget.compact),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, _) {
              final double progress = _reduceMotion ? 1 : _controller.value;
              final List<Widget> halos = <Widget>[];
              final List<Widget> balls = <Widget>[];

              final List<_BallVisual> ordered = List<_BallVisual>.of(_entries)
                ..sort((_BallVisual a, _BallVisual b) {
                  if (a.exiting != b.exiting) {
                    return a.exiting ? -1 : 1;
                  }
                  return b.to.centerX.compareTo(a.to.centerX);
                });

              for (final _BallVisual entry in ordered) {
                final _BallGeometry geometry = _geometryAt(entry, progress);
                if (geometry.opacity <= 0.01) {
                  continue;
                }
                if (entry.pulse) {
                  final double pulse = _pulseInterval.transform(progress);
                  if (pulse > 0 && pulse < 1) {
                    halos.add(_buildHalo(geometry, pulse));
                  }
                }
              }

              for (final _BallVisual entry in ordered) {
                final _BallGeometry geometry = _geometryAt(entry, progress);
                if (geometry.opacity <= 0.01) {
                  continue;
                }
                if (entry.latest && !entry.exiting) {
                  balls.add(_buildLatestRing(geometry));
                }
                balls.add(_buildBall(entry, geometry));
              }

              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[...halos, ...balls],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHalo(_BallGeometry geometry, double pulse) {
    final double diameter = geometry.size + 6 + 8 * pulse;
    return Positioned(
      left: geometry.centerX - diameter / 2,
      top: geometry.centerY - diameter / 2,
      width: diameter,
      height: diameter,
      child: IgnorePointer(
        child: Opacity(
          opacity: ((1 - pulse) * 0.6 * geometry.opacity).clamp(0, 1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.winGoldBorder, width: 2),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppTheme.winGoldBorder.withValues(alpha: 0.35),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLatestRing(_BallGeometry geometry) {
    final double diameter = geometry.size + 6;
    return Positioned(
      left: geometry.centerX - diameter / 2,
      top: geometry.centerY - diameter / 2,
      width: diameter,
      height: diameter,
      child: IgnorePointer(
        child: Opacity(
          opacity: geometry.opacity.clamp(0, 1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.winGoldBorder, width: 1.5),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppTheme.winGoldBorder.withValues(alpha: 0.32),
                  blurRadius: 6,
                  spreadRadius: 0.5,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBall(_BallVisual entry, _BallGeometry geometry) {
    final double size = geometry.size;
    return Positioned(
      left: geometry.centerX - size / 2,
      top: geometry.centerY - size / 2,
      width: size,
      height: size,
      child: Opacity(
        opacity: geometry.opacity.clamp(0, 1),
        child: BingoBallWidget(
          key: ValueKey<String>('last-called-ball-${entry.number}'),
          ball: BingoBall(
            letter: letterForValue(entry.number),
            number: entry.number,
          ),
          size: size,
          showLetter: false,
        ),
      ),
    );
  }
}
