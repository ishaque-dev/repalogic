import 'package:core_ui/core_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/lead_entity.dart';
import '../../domain/entities/lead_request_entity.dart';
import '../../domain/entities/lead_status.dart';
import 'lead_status_style.dart';

class LeadForm extends StatefulWidget {
  const LeadForm({
    required this._allowedStatuses,
    required this._isSaving,
    required this._onSave,
    super.key,
    this._lead,
  });

  final LeadEntity? _lead;
  final List<LeadStatus> _allowedStatuses;
  final bool _isSaving;
  final ValueChanged<LeadRequestEntity> _onSave;

  @override
  State<LeadForm> createState() => _LeadFormState();
}

class _LeadFormState extends State<LeadForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _companyController;
  late final TextEditingController _phoneController;
  late LeadStatus _status;

  @override
  void initState() {
    super.initState();
    final LeadEntity? lead = widget._lead;
    _nameController = TextEditingController(text: lead?.name);
    _companyController = TextEditingController(text: lead?.company);
    _phoneController = TextEditingController(text: lead?.phone);
    _status = lead?.status ?? LeadStatus.newLead;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget._isSaving || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    widget._onSave(
      LeadRequestEntity(
        id: widget._lead?.id,
        name: _nameController.text,
        company: _companyController.text,
        phone: _phoneController.text,
        status: _status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          IndustrialTextField(
            controller: _nameController,
            label: AppStrings.leadName,
            hintText: AppStrings.leadNameHint,
            isRequired: true,
            enabled: !widget._isSaving,
            textInputAction: TextInputAction.next,
            validator: nameValidator,
          ),
          IndustrialTextField(
            controller: _companyController,
            label: AppStrings.leadCompany,
            hintText: AppStrings.leadCompanyHint,
            isRequired: true,
            enabled: !widget._isSaving,
            textInputAction: TextInputAction.next,
            validator: companyValidator,
          ),
          IndustrialTextField(
            controller: _phoneController,
            label: AppStrings.leadPhone,
            hintText: AppStrings.leadPhoneHint,
            isRequired: true,
            enabled: !widget._isSaving,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            validator: indianMobileValidator,
          ),
          TextWidget.mono(
            text: AppStrings.leadStatus.toUpperCase(),
            color: AppColors.textMuted,
          ),
          AppDefaults.kSizedBoxHeight10,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final LeadStatus status in widget._allowedStatuses)
                ChoiceChip(
                  label: Text(status.label),
                  labelStyle: AppText.mono(
                    color: status == _status
                        ? AppColors.bg
                        : AppColors.textMuted,
                    weight: FontWeight.w700,
                  ),
                  showCheckmark: false,
                  selected: status == _status,
                  onSelected: widget._isSaving
                      ? null
                      : (_) => setState(() => _status = status),
                ),
            ],
          ),
          AppDefaults.kSizedBoxHeight30,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget._isSaving ? null : _submit,
              child: const Text(AppStrings.save),
            ),
          ),
        ],
      ),
    );
  }
}
