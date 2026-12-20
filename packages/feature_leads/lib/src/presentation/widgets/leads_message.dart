import 'package:core_ui/core_ui.dart';
import 'package:material_ui/material_ui.dart';

class LeadsMessage extends StatelessWidget {
  const LeadsMessage({required this._text, super.key, this._onRetry});

  final String _text;
  final VoidCallback? _onRetry;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: AppDefaults.paddingAll20,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  _text,
                  textAlign: TextAlign.center,
                  style: AppText.body(color: AppColors.textMuted),
                ),
                if (_onRetry != null) ...<Widget>[
                  AppDefaults.kSizedBoxHeight10,
                  TextButton(
                    onPressed: _onRetry,
                    child: const Text(AppStrings.retry),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
