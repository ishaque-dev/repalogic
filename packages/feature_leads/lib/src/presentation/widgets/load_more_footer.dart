import 'package:core_ui/core_ui.dart';
import 'package:material_ui/material_ui.dart';

class LoadMoreFooter extends StatefulWidget {
  const LoadMoreFooter({
    required this._error,
    required this._onLoadMore,
    super.key,
  });

  final String? _error;
  final VoidCallback _onLoadMore;

  @override
  State<LoadMoreFooter> createState() => _LoadMoreFooterState();
}

class _LoadMoreFooterState extends State<LoadMoreFooter> {
  @override
  void initState() {
    super.initState();
    if (widget._error == null) widget._onLoadMore();
  }

  @override
  Widget build(BuildContext context) {
    final String? error = widget._error;
    if (error == null) {
      return const Padding(
        padding: AppDefaults.paddingAll15,
        child: Center(
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return Column(
      children: <Widget>[
        Text(
          error,
          textAlign: TextAlign.center,
          style: AppText.body(size: 13, color: AppColors.textMuted),
        ),
        TextButton(
          onPressed: widget._onLoadMore,
          child: const Text(AppStrings.retry),
        ),
      ],
    );
  }
}
