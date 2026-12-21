import 'package:cloud_firestore/cloud_firestore.dart';

// Firestore dokümanlarını güvenli okumak için yardımcılar.
// Alan eksikse veya tipi beklenenden farklıysa varsayılan değer döner.

String readString(Map<String, dynamic> map, String key) {
  final value = map[key];
  return value is String ? value : '';
}

String? readOptionalString(Map<String, dynamic> map, String key) {
  final value = map[key];
  return value is String && value.isNotEmpty ? value : null;
}

int readInt(Map<String, dynamic> map, String key) {
  final value = map[key];
  return value is num ? value.toInt() : 0;
}

bool readBool(Map<String, dynamic> map, String key, {bool fallback = false}) {
  final value = map[key];
  return value is bool ? value : fallback;
}

List<String> readStringList(Map<String, dynamic> map, String key) {
  final value = map[key];
  return value is List ? value.whereType<String>().toList() : <String>[];
}

DateTime? readDate(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}

DateTime readRequiredDate(Map<String, dynamic> map, String key) {
  return readDate(map, key) ?? DateTime.fromMillisecondsSinceEpoch(0);
}