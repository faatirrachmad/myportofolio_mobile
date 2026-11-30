/// Shared form validators for the project and experience forms.
String? requiredText(String? value, String message) =>
    value == null || value.trim().isEmpty ? message : null;

/// Returns true when [value] is an absolute HTTP/HTTPS URL with a host.
bool isValidHttpUrl(String value) {
  final uri = Uri.tryParse(value);
  return uri != null &&
      uri.hasAuthority &&
      uri.host.isNotEmpty &&
      (uri.scheme == 'http' || uri.scheme == 'https');
}

/// Validator for an optional URL field: empty is fine, otherwise HTTP(S).
String? optionalHttpUrl(String? value) {
  final link = value?.trim() ?? '';
  if (link.isEmpty || isValidHttpUrl(link)) return null;
  return 'Masukkan URL HTTP/HTTPS yang valid.';
}
