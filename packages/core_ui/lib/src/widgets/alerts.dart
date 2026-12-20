import 'package:material_ui/material_ui.dart';
import 'package:core_ui/src/constants/app_strings.dart';
import 'package:core_ui/src/styles/app_theme.dart';
import 'package:core_ui/src/widgets/text_widget.dart';

Future<T?> showIndustrialConfirmDialog<T>({
  required BuildContext context,
  required String title,
  required String content,
  String? primaryButtonText,
  String? secondaryButtonText,
  bool isDestructive = false,
  T? primaryReturnValue,
  int? maxLines,
}) {
  final Color primaryColor = isDestructive ? AppColors.danger : AppColors.lime;

  return showDialog<T>(
    context: context,
    builder: (BuildContext ctx) {
      return AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: primaryColor, width: 2),
        ),
        title: TextWidget.display(
          text: title.toUpperCase(),
          size: 20,
          color: primaryColor,
        ),
        content: TextWidget.mono(
          text: content,
          size: 11,
          maxLines: maxLines ?? 6,
          color: AppColors.textPrimary,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: TextWidget.mono(
              text: (secondaryButtonText ?? AppStrings.cancel).toUpperCase(),
              color: AppColors.textMuted,
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            onPressed: () {
              Navigator.of(ctx).pop(primaryReturnValue);
            },
            child: TextWidget.mono(
              text: (primaryButtonText ?? AppStrings.confirm).toUpperCase(),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              color: AppColors.bg,
              weight: FontWeight.w700,
            ),
          ),
        ],
      );
    },
  );
}
