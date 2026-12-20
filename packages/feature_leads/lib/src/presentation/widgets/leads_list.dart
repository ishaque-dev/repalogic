import 'package:core_ui/core_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/lead_entity.dart';
import '../bloc/leads_bloc.dart';
import 'lead_tile.dart';
import 'leads_message.dart';
import 'load_more_footer.dart';

class LeadsList extends StatelessWidget {
  const LeadsList({
    required this._state,
    required this._showsOwner,
    required this._onOpenLead,
    super.key,
  });

  final LeadsState _state;
  final bool _showsOwner;
  final ValueChanged<String> _onOpenLead;

  static const EdgeInsets _padding = EdgeInsets.fromLTRB(20, 10, 20, 100);

  @override
  Widget build(BuildContext context) {
    if (_state.leads.isEmpty) return _buildEmpty(context);

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: _padding,
      itemCount: _state.leads.length + (_state.hasNextPage ? 1 : 0),
      separatorBuilder: (BuildContext context, int index) =>
          AppDefaults.kSizedBoxHeight10,
      itemBuilder: (BuildContext context, int index) {
        if (index == _state.leads.length) {
          return LoadMoreFooter(
            // new key makes the footer load again
            key: ValueKey<(int, bool)>((_state.page, _state.isLoading)),
            error: _state.loadMoreError,
            onLoadMore: () =>
                context.read<LeadsBloc>().add(const LeadsNextPageRequested()),
          );
        }
        final LeadEntity lead = _state.leads[index];
        return LeadTile(
          key: ValueKey<String>(lead.id),
          lead: lead,
          showsOwner: _showsOwner,
          onTap: () => _onOpenLead(lead.id),
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context) {
    if (_state.isLoading) return const _LoadingList();

    final String? error = _state.error;
    if (error != null) {
      return LeadsMessage(
        text: error,
        onRetry: () => context.read<LeadsBloc>().add(const LeadsRefreshed()),
      );
    }
    return LeadsMessage(
      text: _state.search.isEmpty
          ? AppStrings.noLeads
          : AppStrings.noLeadsFound,
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return AutoSkeleton(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: LeadsList._padding,
        itemCount: 8,
        separatorBuilder: (BuildContext context, int index) =>
            AppDefaults.kSizedBoxHeight10,
        itemBuilder: (BuildContext context, int index) =>
            const Card(child: SizedBox(height: 92)),
      ),
    );
  }
}
