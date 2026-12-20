import 'package:core/core.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/leads_bloc.dart';
import '../cubit/lead_sync_cubit.dart';
import '../widgets/leads_list.dart';
import '../widgets/leads_status_bar.dart';

class LeadsPage extends StatelessWidget {
  const LeadsPage({
    required this._user,
    required this._onNewLead,
    required this._onOpenLead,
    required this._onSignOut,
    super.key,
  });

  final SessionUserEntity _user;
  final VoidCallback _onNewLead;
  final ValueChanged<String> _onOpenLead;
  final VoidCallback _onSignOut;

  bool get _isTeam => _user.role.canEditTeamLeads;

  Future<void> _refresh(BuildContext context) async {
    final LeadsBloc bloc = context.read<LeadsBloc>();
    final Future<LeadsState> loaded = bloc.stream.firstWhere(
      (LeadsState state) => !state.isLoading,
      orElse: () => bloc.state,
    );
    bloc.add(const LeadsRefreshed());
    await Future.wait(<Future<void>>[
      context.read<LeadSyncCubit>().sync(),
      loaded,
    ]);
  }

  Future<void> _signOut(BuildContext context) async {
    final int pendingCount = context.read<LeadSyncCubit>().state.pendingCount;
    if (pendingCount > 0) {
      final bool? isConfirmed = await showIndustrialConfirmDialog<bool>(
        context: context,
        title: AppStrings.unsentChangesTitle,
        content: AppStrings.signOutLosesChanges(pendingCount),
        primaryButtonText: AppStrings.signOut,
        isDestructive: true,
        primaryReturnValue: true,
      );
      if (isConfirmed != true) return;
    }
    _onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isTeam ? AppStrings.teamLeads : AppStrings.myLeads),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.signOut,
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: AppStrings.newLead,
        onPressed: _onNewLead,
        child: const Icon(Icons.add_rounded),
      ),
      body: MultiBlocListener(
        listeners: <BlocListener<StateStreamable<Object?>, Object?>>[
          BlocListener<LeadSyncCubit, LeadSyncState>(
            listenWhen: (LeadSyncState previous, LeadSyncState current) =>
                previous.messageId != current.messageId,
            listener: (BuildContext context, LeadSyncState state) =>
                _showError(context, state.message),
          ),
          BlocListener<LeadsBloc, LeadsState>(
            listenWhen: (LeadsState previous, LeadsState current) =>
                previous.error != current.error &&
                !current.isOffline &&
                current.leads.isNotEmpty,
            listener: (BuildContext context, LeadsState state) =>
                _showError(context, state.error),
          ),
        ],
        child: Column(
          children: <Widget>[
            const LeadsStatusBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 5),
              child: TextField(
                onChanged: (String value) =>
                    context.read<LeadsBloc>().add(LeadsSearchChanged(value)),
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: AppStrings.searchLeads,
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _refresh(context),
                child: BlocBuilder<LeadsBloc, LeadsState>(
                  builder: (BuildContext context, LeadsState state) =>
                      LeadsList(
                        state: state,
                        showsOwner: _isTeam,
                        onOpenLead: _onOpenLead,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showError(BuildContext context, String? message) {
    if (message == null) return;
    context.showCustomSnackBar(
      message,
      type: SnackBarType.error,
      backgroundColor: AppColors.card,
      duration: const Duration(seconds: 6),
    );
  }
}
