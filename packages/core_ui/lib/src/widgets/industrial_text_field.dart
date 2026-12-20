import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:core_ui/src/styles/app_theme.dart';

class IndustrialTextField extends StatelessWidget {
  final TextEditingController _controller;
  final String _label;
  final String _hintText;
  final bool _isRequired;
  final int _maxLines;

  final int? _maxLength;
  final String? Function(String?)? _validator;
  final List<TextInputFormatter>? _inputFormatters;

  final String? _prefixText;
  final TextInputType? _keyboardType;
  final AutovalidateMode? _autovalidateMode;
  final bool _enabled;
  final bool _obscureText;
  final TextInputAction? _textInputAction;
  final Iterable<String>? _autofillHints;
  final VoidCallback? _onSubmitted;

  const IndustrialTextField({
    required this._controller,
    required this._label,
    required this._hintText,
    super.key,
    this._maxLength,
    this._isRequired = false,
    this._maxLines = 1,
    this._validator,
    this._inputFormatters,
    this._prefixText,
    this._keyboardType,
    this._autovalidateMode,
    this._enabled = true,
    this._obscureText = false,
    this._textInputAction,
    this._autofillHints,
    this._onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              RichText(
                text: TextSpan(
                  style: AppText.mono(size: 11, color: AppColors.textMuted)
                      .copyWith(
                        letterSpacing: 1.5,
                        textBaseline: TextBaseline.alphabetic,
                      ),
                  children: <InlineSpan>[
                    TextSpan(text: _label.toUpperCase()),
                    if (_isRequired)
                      const TextSpan(
                        text: ' *',
                        style: TextStyle(color: AppColors.danger),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          TextFormField(
            autovalidateMode:
                _autovalidateMode ?? AutovalidateMode.onUserInteraction,
            controller: _controller,
            maxLines: _maxLines,
            maxLength: _maxLength,
            keyboardType: _keyboardType,
            validator: _validator,
            enabled: _enabled,
            obscureText: _obscureText,
            textInputAction: _textInputAction,
            autofillHints: _autofillHints,
            onFieldSubmitted: (_) => _onSubmitted?.call(),
            style: AppText.body(size: 15, weight: FontWeight.w500),
            inputFormatters: _inputFormatters,
            decoration: InputDecoration(
              hintText: _hintText,
              prefixText: _prefixText,
              contentPadding: EdgeInsets.all(16),
              counterText: "",
              errorStyle: AppText.mono(size: 11, color: AppColors.danger),
              errorBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: AppColors.danger, width: 1),
              ),
              focusedErrorBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: AppColors.danger, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
