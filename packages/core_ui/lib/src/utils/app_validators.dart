String? emailValidator(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter an email address.';
  }
  final RegExp regex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  if (!regex.hasMatch(value.trim())) {
    return 'Enter a valid email address.';
  }
  return null;
}

String? passwordValidator(String? value) {
  if (value == null || value.isEmpty) {
    return 'Enter a password.';
  }
  return null;
}

String? nameValidator(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter a name.';
  }
  return null;
}

String? companyValidator(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter a company.';
  }
  return null;
}

String? indianMobileValidator(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Enter a mobile number.';
  }
  final String phone = value.replaceAll(RegExp(r'[\s-]'), '');
  final RegExp regex = RegExp(r'^(\+?91|0)?[6-9][0-9]{9}$');
  if (!regex.hasMatch(phone)) {
    return 'Enter a valid 10-digit Indian mobile number.';
  }
  return null;
}
