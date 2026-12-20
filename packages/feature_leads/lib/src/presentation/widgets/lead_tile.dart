import 'package:core_ui/core_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/lead_entity.dart';
import 'lead_status_style.dart';

class LeadTile extends StatelessWidget {
  const LeadTile({
    required this._lead,
    required this._showsOwner,
    required this._onTap,
    super.key,
  });

  final LeadEntity _lead;

  final bool _showsOwner;
  final VoidCallback _onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _onTap,
        child: Padding(
          padding: AppDefaults.paddingAll15,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _lead.name,
                      style: AppText.body(size: 15, weight: FontWeight.w700),
                    ),
                    AppDefaults.kSizedBoxHeight5,
                    Text(
                      _lead.company,
                      style: AppText.body(size: 13, color: AppColors.textMuted),
                    ),
                    AppDefaults.kSizedBoxHeight5,
                    Text(
                      _showsOwner
                          ? '${_lead.phone} · ${_lead.assignedTo}'
                          : _lead.phone,
                      style: AppText.mono(),
                    ),
                  ],
                ),
              ),
              AppDefaults.kSizedBoxWidth10,
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    _lead.status.label.toUpperCase(),
                    style: AppText.mono(
                      color: _lead.status.color,
                      weight: FontWeight.w700,
                    ),
                  ),
                  if (_lead.isPending) ...<Widget>[
                    AppDefaults.kSizedBoxHeight10,
                    const Icon(
                      Icons.cloud_upload_outlined,
                      size: 18,
                      color: AppColors.pending,
                      semanticLabel: AppStrings.waitingToSync,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
