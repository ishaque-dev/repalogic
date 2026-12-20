import 'package:core_ui/core_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/lead_request_entity.dart';
import '../cubit/lead_form_cubit.dart';
import '../widgets/lead_form.dart';

class LeadFormPage extends StatelessWidget {
  const LeadFormPage({required this._isNew, required this._onSaved, super.key});

  final bool _isNew;
  final VoidCallback _onSaved;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? AppStrings.newLead : AppStrings.editLead),
      ),
      body: BlocConsumer<LeadFormCubit, LeadFormState>(
        listener: _onStateChanged,
        builder: (BuildContext context, LeadFormState state) =>
            switch (state.status) {
              LeadFormStatus.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              LeadFormStatus.failure => Center(
                child: TextWidget.body(
                  text: state.error ?? '',
                  color: AppColors.textMuted,
                ),
              ),
              _ => SingleChildScrollView(
                padding: AppDefaults.paddingAll20,
                child: LeadForm(
                  lead: state.lead,
                  allowedStatuses: state.allowedStatuses,
                  isSaving: state.status != LeadFormStatus.ready,
                  onSave: (LeadRequestEntity request) =>
                      context.read<LeadFormCubit>().save(request),
                ),
              ),
            },
      ),
    );
  }

  void _onStateChanged(BuildContext context, LeadFormState state) {
    if (state.status == LeadFormStatus.saved) {
      context.showCustomSnackBar(
        AppStrings.leadSaved,
        type: SnackBarType.success,
        backgroundColor: AppColors.card,
      );
      _onSaved();
    } else if (state.status == LeadFormStatus.ready && state.error != null) {
      context.showCustomSnackBar(
        state.error!,
        type: SnackBarType.error,
        backgroundColor: AppColors.card,
      );
    }
  }
}
