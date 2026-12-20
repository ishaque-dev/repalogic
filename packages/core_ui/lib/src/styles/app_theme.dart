import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color bg = Color(0xFF0B0C0E);
  static const Color card = Color(0xFF151619);
  static const Color card2 = Color(0xFF1C1E22);
  static const Color line = Color(0xFF2A2C31);

  static const Color lime = Color(0xFFD4FF3D);

  static const Color orange = Color(0xFFFF4D1C);
  static const Color limeDim = Color(0x1FD4FF3D);
  static const Color orangeDim = Color(0x1FFF4D1C);

  static const Color textPrimary = Color(0xFFF2F1EA);
  static const Color textMuted = Color(0xFF7A7C85);
  static const Color textFaint = Color(0xFF4E5057);

  static const Color success = Color(0xFF3ADB76);
  static const Color successDim = Color(0x1F3ADB76);
  static const Color danger = Color(0xFFFF4D6A);
  static const Color dangerDim = Color(0x1FFF4D6A);
  static const Color pending = Color(0xFFFFC53D);
  static const Color pendingDim = Color(0x1FFFC53D);
  static Color shadow = Color.fromARGB(0, 245, 245, 245);
}

class CutCornerBorder extends OutlinedBorder {
  const CutCornerBorder({this._cut = 14, super.side = BorderSide.none});

  final double _cut;

  double get cut => _cut;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..moveTo(rect.left, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.bottom - _cut)
      ..lineTo(rect.right - _cut, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..close();
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final Paint paint = side.toPaint();
    canvas.drawPath(getOuterPath(rect, textDirection: textDirection), paint);
  }

  @override
  CutCornerBorder copyWith({BorderSide? side, double? cut}) {
    return CutCornerBorder(cut: cut ?? _cut, side: side ?? this.side);
  }

  @override
  ShapeBorder scale(double t) =>
      CutCornerBorder(cut: _cut * t, side: side.scale(t));
}

class CutCornerClipper extends CustomClipper<Path> {
  const CutCornerClipper({this._cut = 14});

  final double _cut;

  double get cut => _cut;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - _cut)
      ..lineTo(size.width - _cut, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(CutCornerClipper oldClipper) => oldClipper._cut != _cut;
}

class AppText {
  AppText._();

  static TextStyle display({double size = 32, Color? color, double? height}) =>
      TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: size,
        color: color ?? AppColors.textPrimary,
        letterSpacing: 0.5,
        height: height ?? 1.0,
      );

  static TextStyle mono({
    double size = 11,
    Color? color,
    FontWeight weight = FontWeight.w500,
  }) => TextStyle(
    fontFamily: 'monospace',
    fontSize: size,
    color: color ?? AppColors.textMuted,
    letterSpacing: 0.8,
    fontWeight: weight,
  );

  static TextStyle body({
    double size = 14,
    Color? color,
    FontWeight weight = FontWeight.w500,
  }) => TextStyle(
    fontSize: size,
    color: color ?? AppColors.textPrimary,
    fontWeight: weight,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final ThemeData base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.bg,
        primary: AppColors.lime,
        onPrimary: AppColors.bg,
        secondary: AppColors.orange,
        onSecondary: AppColors.textPrimary,
        error: AppColors.danger,
        onError: AppColors.textPrimary,
        outline: AppColors.line,
      ),

      textTheme: TextTheme(
        displayLarge: AppText.display(size: 44, color: AppColors.lime),
        displayMedium: AppText.display(size: 30),
        headlineLarge: AppText.display(size: 26),
        headlineMedium: AppText.display(size: 20),
        bodyLarge: AppText.body(size: 15),
        bodyMedium: AppText.body(size: 13.5),
        bodySmall: AppText.body(
          size: 12,
          color: AppColors.textMuted,
          weight: FontWeight.w400,
        ),
        labelLarge: AppText.mono(size: 12, weight: FontWeight.w700),
        labelMedium: AppText.mono(size: 10.5),
        labelSmall: AppText.mono(size: 9.5),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppText.display(size: 28),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),

      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: CutCornerBorder(cut: 16),
        margin: EdgeInsets.zero,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lime,
          foregroundColor: AppColors.bg,
          textStyle: AppText.mono(
            size: 12,
            weight: FontWeight.w700,
            color: AppColors.bg,
          ),
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: CutCornerBorder(cut: 12),
          elevation: 0,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.line),
          textStyle: AppText.mono(size: 12, weight: FontWeight.w700),
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: CutCornerBorder(cut: 12),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        hintStyle: AppText.body(size: 13, color: AppColors.textFaint),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: AppColors.line),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: AppColors.lime, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),

      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: const Color(0xFF0E0F12),
        selectedItemColor: AppColors.lime,
        unselectedItemColor: AppColors.textFaint,
        selectedLabelStyle: AppText.mono(size: 9, weight: FontWeight.w700),
        unselectedLabelStyle: AppText.mono(size: 9),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.bg,
        shape: CutCornerBorder(cut: 14),
        elevation: 4,
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.card,
        selectedColor: AppColors.lime,
        labelStyle: AppText.mono(size: 10.5, color: AppColors.textMuted),
        secondaryLabelStyle: AppText.mono(
          size: 10.5,
          color: AppColors.bg,
          weight: FontWeight.w700,
        ),
        side: const BorderSide(color: AppColors.line),
        shape: const StadiumBorder(),
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
    );
  }
}
