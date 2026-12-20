import 'package:material_ui/material_ui.dart';
import 'package:core_ui/src/styles/app_theme.dart';
import 'package:core_ui/src/utils/generic_declarations.dart';

class TextWidget extends StatelessWidget {
  const TextWidget({
    required this._text,
    super.key,
    this._height,
    this._width,
    this._margin,
    this._style,
    this._textAlign,
    this._padding,
    this._alignment,
    this._onTap,
    this._maxLines,
  });

  const TextWidget._({
    required this._text,
    required this._style,
    super.key,
    this._height,
    this._width,
    this._margin,
    this._textAlign,
    this._padding,
    this._alignment,
    this._onTap,
    this._maxLines,
  });

  final double? _height;
  final double? _width;
  final EdgeInsets? _margin;
  final EdgeInsets? _padding;
  final String _text;
  final TextAlign? _textAlign;
  final AlignmentGeometry? _alignment;
  final TextStyle? _style;
  final int? _maxLines;
  final WidgetDataExporter<String>? _onTap;

  factory TextWidget.display({
    required String text,
    double size = 32,
    Color? color,
    double? height,
    Key? key,
    double? width,
    EdgeInsets? margin,
    EdgeInsets? padding,
    AlignmentGeometry? alignment,
    TextAlign? textAlign,
    int? maxLines,
    WidgetDataExporter<String>? onTap,
  }) {
    return TextWidget._(
      key: key,
      text: text,
      style: AppText.display(size: size, color: color, height: height),
      width: width,
      margin: margin,
      padding: padding,
      alignment: alignment,
      textAlign: textAlign,
      maxLines: maxLines ?? 3,
      onTap: onTap,
    );
  }

  factory TextWidget.mono({
    required String text,
    double size = 11,
    Color? color,
    FontWeight weight = FontWeight.w500,
    Key? key,
    double? height,
    double? width,
    EdgeInsets? margin,
    EdgeInsets? padding,
    AlignmentGeometry? alignment,
    TextAlign? textAlign,
    int? maxLines,
    WidgetDataExporter<String>? onTap,
  }) {
    return TextWidget._(
      key: key,
      text: text,
      style: AppText.mono(size: size, color: color, weight: weight),
      height: height,
      width: width,
      margin: margin,
      padding: padding,
      alignment: alignment,
      textAlign: textAlign,
      maxLines: maxLines ?? 3,
      onTap: onTap,
    );
  }

  factory TextWidget.body({
    required String text,
    double size = 14,
    Color? color,
    FontWeight weight = FontWeight.w500,
    Key? key,
    double? height,
    double? width,
    EdgeInsets? margin,
    EdgeInsets? padding,
    AlignmentGeometry? alignment,
    TextAlign? textAlign,
    int? maxLines,
    WidgetDataExporter<String>? onTap,
  }) {
    return TextWidget._(
      key: key,
      text: text,
      style: AppText.body(size: size, color: color, weight: weight),
      height: height,
      width: width,
      margin: margin,
      padding: padding,
      alignment: alignment,
      textAlign: textAlign,
      maxLines: maxLines ?? 3,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: _alignment,
      height: _height,
      padding: _padding,
      width: _width,
      margin: _margin,
      child: GestureDetector(
        onTap: _onTap != null ? () => _onTap(_text) : null,
        child: Text(
          overflow: TextOverflow.ellipsis,
          _text,
          maxLines: _maxLines ?? 3,
          textAlign: _textAlign,
          style: _style ?? Theme.of(context).textTheme.displaySmall,
        ),
      ),
    );
  }
}
