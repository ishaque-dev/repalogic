import 'package:core_ui/core_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/leads_bloc.dart';
import '../cubit/lead_sync_cubit.dart';

class LeadsStatusBar extends StatelessWidget {
  const LeadsStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isOffline = context.select<LeadsBloc, bool>(
      (LeadsBloc bloc) => bloc.state.isOffline,
    );
    final int pendingCount = context.select<LeadSyncCubit, int>(
      (LeadSyncCubit cubit) => cubit.state.pendingCount,
    );
    return Column(
      children: <Widget>[
        if (isOffline)
          const _StatusLine(
            icon: Icons.cloud_off_rounded,
            text: AppStrings.offlineMessage,
            color: AppColors.orange,
          ),
        if (pendingCount > 0)
          _StatusLine(
            icon: Icons.cloud_upload_outlined,
            text: AppStrings.changesWaiting(pendingCount),
            color: AppColors.pending,
          ),
      ],
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this._icon,
    required this._text,
    required this._color,
  });

  final IconData _icon;
  final String _text;
  final Color _color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.card,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: <Widget>[
          Icon(_icon, size: 16, color: _color),
          AppDefaults.kSizedBoxWidth10,
          Expanded(
            child: Text(_text, style: AppText.mono(color: _color)),
          ),
        ],
      ),
    );
  }
}
