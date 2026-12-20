import 'package:material_ui/material_ui.dart';
import 'package:core_ui/src/styles/app_theme.dart';
import 'package:core_ui/src/widgets/text_widget.dart';

enum SnackBarType { success, error, info }

extension SnackBarExtension on BuildContext {
  void showCustomSnackBar(
    String message, {
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 3),
    Color? backgroundColor,
    Color? textColor,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    Color accentColor;
    IconData iconData;

    switch (type) {
      case SnackBarType.success:
        accentColor = AppColors.success;
        iconData = Icons.check_circle_outline_rounded;
      case SnackBarType.error:
        accentColor = AppColors.danger;
        iconData = Icons.warning_amber_rounded;
      case SnackBarType.info:
        accentColor = AppColors.lime;
        iconData = Icons.info_outline_rounded;
    }

    final SnackBar snackBar = SnackBar(
      backgroundColor: backgroundColor ?? AppColors.shadow,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      padding: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.line, width: 1),
      ),
      content: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: accentColor, width: 4),
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(iconData, color: accentColor, size: 18),
            SizedBox(width: 12),
            Expanded(
              child: TextWidget.mono(
                text: message.toUpperCase(),
                size: 11,
                color: textColor ?? AppColors.textPrimary,
                weight: FontWeight.w600,
              ),
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(this).hideCurrentSnackBar();
                  onAction();
                },
                style: TextButton.styleFrom(
                  foregroundColor: accentColor,
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.symmetric(horizontal: 8),
                ),
                child: TextWidget.mono(
                  text: actionLabel.toUpperCase(),
                  size: 11,
                  color: accentColor,
                  weight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
      ),
      duration: duration,
    );

    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }
}
