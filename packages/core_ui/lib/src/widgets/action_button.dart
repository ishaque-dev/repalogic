import 'package:material_ui/material_ui.dart';
import 'package:core_ui/src/styles/app_theme.dart';
import 'package:core_ui/src/utils/generic_declarations.dart';
import 'package:core_ui/src/widgets/text_widget.dart';

class ActionButton<T extends Object> extends StatelessWidget {
  const ActionButton({
    required this._icon,
    required this._label,
    required this._color,
    super.key,
    this._borderColor,
    this._payload,
    this._onDataTap,
    this._onTap,
  });

  final IconData _icon;
  final String _label;
  final Color _color;
  final Color? _borderColor;

  final T? _payload;
  final WidgetDataExporter<T>? _onDataTap;
  final VoidCallback? _onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _onTap?.call();

        if (_payload != null) {
          _onDataTap?.call(_payload);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          border: Border.all(
            color:
                _borderColor ??
                (_color == AppColors.lime
                    ? AppColors.lime.withValues(alpha: 0.4)
                    : AppColors.line),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(_icon, size: 16, color: _color),
            SizedBox(width: 8),
            TextWidget.mono(
              text: _label,
              size: 11,
              color: _color,
              weight: FontWeight.w700,
            ),
          ],
        ),
      ),
    );
  }
}
