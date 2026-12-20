import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';
import 'package:core_ui/src/styles/app_theme.dart';

class AutoSkeleton extends StatelessWidget {
  final Widget _child;

  const AutoSkeleton({required this._child, super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.card,
      highlightColor: AppColors.line.withValues(alpha: 0.5),
      child: _child,
    );
  }
}
