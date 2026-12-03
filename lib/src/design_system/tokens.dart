import 'package:flutter/material.dart';

abstract final class StudyTypography {
  static const latinFamily = 'Inter';
  static const chineseFallback = [
    'Noto Sans SC',
    'PingFang SC',
    'Microsoft YaHei',
  ];
}

abstract final class StudyPalette {
  static const navy = Color(0xFF17243B);
  static const indigo = Color(0xFF6579DF);
  static const canvas = Color(0xFFF5F7FB);
  static const mint = Color(0xFF65C5AC);
  static const amber = Color(0xFFEAB275);
}

abstract final class StudySpace {
  static const double xs = 4, sm = 8, md = 16, lg = 24, xl = 32;
  static const double readingMax = 720, workspaceMax = 1200;
  static const double sidebarWidth = 186,
      progressWidth = 190,
      asideBreakpoint = 820;
}

@immutable
class StudyColors extends ThemeExtension<StudyColors> {
  final Color success, successSurface, warning, warningSurface;
  const StudyColors({
    required this.success,
    required this.successSurface,
    required this.warning,
    required this.warningSurface,
  });
  static const light = StudyColors(
    success: Color(0xFF26735D),
    successSurface: Color(0xFFEAF6F1),
    warning: Color(0xFF855B29),
    warningSurface: Color(0xFFFBF2E6),
  );
  static const dark = StudyColors(
    success: Color(0xFF86DDB3),
    successSurface: Color(0xFF183A2B),
    warning: Color(0xFFFFD18A),
    warningSurface: Color(0xFF43331A),
  );
  static StudyColors of(BuildContext context) =>
      Theme.of(context).extension<StudyColors>()!;
  @override
  StudyColors copyWith({
    Color? success,
    Color? successSurface,
    Color? warning,
    Color? warningSurface,
  }) => StudyColors(
    success: success ?? this.success,
    successSurface: successSurface ?? this.successSurface,
    warning: warning ?? this.warning,
    warningSurface: warningSurface ?? this.warningSurface,
  );
  @override
  StudyColors lerp(StudyColors? other, double t) => other == null
      ? this
      : StudyColors(
          success: Color.lerp(success, other.success, t)!,
          successSurface: Color.lerp(successSurface, other.successSurface, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
        );
}
