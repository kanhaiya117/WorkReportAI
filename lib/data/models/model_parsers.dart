import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? parseModelDate(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is Timestamp) return value.toDate();
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}

DateTime parseRequiredModelDate(dynamic value, {DateTime? fallback}) {
  return parseModelDate(value) ?? fallback ?? DateTime.now();
}
