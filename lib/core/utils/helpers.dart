import 'dart:math';

/// Generates a random 6-character alphanumeric company code.
String generateCompanyCode() {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
}

String generateInviteLink(String companyCode) {
  return 'https://workreportai.app/join?code=$companyCode';
}

String detectLanguage(String text) {
  final hindiPattern = RegExp(r'[\u0900-\u097F]');
  final gujaratiPattern = RegExp(r'[\u0A80-\u0AFF]');

  if (gujaratiPattern.hasMatch(text)) return 'gu';
  if (hindiPattern.hasMatch(text)) return 'hi';
  return 'en';
}

String formatIndianPhone(String phone) {
  final cleaned = phone.replaceAll(RegExp(r'[^\d]'), '');
  if (cleaned.length == 10) return '+91$cleaned';
  if (cleaned.startsWith('91') && cleaned.length == 12) return '+$cleaned';
  return phone;
}
