import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

class SpringScene extends StatefulWidget {
  final Widget child;
  final bool animate;
  final DateTime Function()? now;
  const SpringScene({
    super.key,
    required this.child,
    this.animate = true,
    this.now,
  });
  @override
  State<SpringScene> createState() => _SpringSceneState();
}

class _SpringSceneState extends State<SpringScene> with WidgetsBindingObserver {
  late AppLifecycleState _lifecycle;
  late DateTime _time;
  Timer? _clock;
  DateTime _now() => (widget.now?.call() ?? DateTime.now()).toLocal();
  void _startClock() {
    _clock?.cancel();
    if (_lifecycle == AppLifecycleState.resumed) {
      _clock = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          final next = _now();
          if (next.year != _time.year ||
              next.month != _time.month ||
              next.day != _time.day ||
              next.hour != _time.hour ||
              next.minute != _time.minute) {
            setState(() => _time = next);
          }
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _time = _now();
    _lifecycle =
        WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    _startClock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (mounted) {
      setState(() {
        _lifecycle = state;
        _time = _now();
      });
      _startClock();
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final playing =
          widget.animate &&
          !MediaQuery.disableAnimationsOf(context) &&
          _lifecycle == AppLifecycleState.resumed;
      final variant = _time.hour >= 6 && _time.hour < 18 ? 'day' : 'night';
      final compact = constraints.maxWidth < 600;
      final hour = _time.hour % 12 == 0 ? 12 : _time.hour % 12;
      final clock =
          '${hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')} ${_time.hour < 12 ? 'AM' : 'PM'}';
      const months = [
        'JAN',
        'FEB',
        'MAR',
        'APR',
        'MAY',
        'JUN',
        'JUL',
        'AUG',
        'SEP',
        'OCT',
        'NOV',
        'DEC',
      ];
      final date = '${months[_time.month - 1]} ${_time.day}';
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: 3108,
                    height: 1024,
                    child: Stack(
                      children: [
                        Image.asset(
                          playing
                              ? 'assets/scenery/city-$variant.webp'
                              : 'assets/scenery/city-$variant-still.png',
                          key: const ValueKey('wallpaper-image'),
                          width: 3108,
                          height: 1024,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.none,
                          gaplessPlayback: true,
                          errorBuilder: (context, error, stack) => Image.asset(
                            'assets/scenery/city-$variant-still.png',
                            fit: BoxFit.cover,
                            filterQuality: FilterQuality.none,
                            errorBuilder: (_, _, _) =>
                                const ColoredBox(color: Color(0xFF22362E)),
                          ),
                        ),
                        Positioned(
                          // Portrait cover crops around the canvas centre.
                          left: compact ? (3108 - 650) / 2 : 1180,
                          top: 250,
                          width: 650,
                          height: 130,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Transform.translate(
                                offset: Offset(compact ? 2 : 0, 0),
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: clock.substring(0, 5)),
                                      TextSpan(
                                        text: ' ',
                                        style: TextStyle(
                                          fontSize: compact ? 20 : 32,
                                        ),
                                      ),
                                      TextSpan(text: clock.substring(6)),
                                    ],
                                  ),
                                  key: const ValueKey('wallpaper-clock'),
                                  textScaler: TextScaler.noScaling,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: 'Silkscreen',
                                    decoration: TextDecoration.none,
                                    fontSize: compact ? 52 : 80,
                                    height: 1.0,
                                    letterSpacing: 3,
                                    color: Color(0xFF9BD6FA),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                date,
                                key: const ValueKey('wallpaper-date'),
                                textScaler: TextScaler.noScaling,
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: 'Silkscreen',
                                  decoration: TextDecoration.none,
                                  fontSize: compact ? 24 : 30,
                                  height: 1.0,
                                  letterSpacing: 2,
                                  color: Color(0xFF9BD6FA),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x1014221B),
                      Color(0x0014221B),
                      Color(0x1814221B),
                    ],
                  ),
                ),
              ),
            ),
          ),
          widget.child,
        ],
      );
    },
  );
}

class GlassSurface extends StatelessWidget {
  final Widget child;
  final bool dark, blur;
  final double opacity;
  const GlassSurface({
    super.key,
    required this.child,
    this.dark = false,
    this.blur = false,
    this.opacity = .52,
  });
  @override
  Widget build(BuildContext context) {
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  const Color(0xFF183D2E).withValues(alpha: .46),
                  const Color(0xFF244735).withValues(alpha: .46),
                ]
              : [
                  const Color(0xFFFCFCF4).withValues(alpha: opacity),
                  const Color(0xFFF2F5EA).withValues(alpha: opacity - .07),
                ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: dark ? 0.18 : 0.32),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF183B2B).withValues(alpha: .10),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: blur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: surface,
            )
          : surface,
    );
  }
}
