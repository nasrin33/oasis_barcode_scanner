import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

String hashPassword(String password) {
  final bytes = utf8.encode(password);
  final hash = sha256.convert(bytes);
  return hash.toString();
}

Future<bool> verifyPassword(String inputPassword) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? savedHash = prefs.getString("password");
  if (savedHash == null) return false;

  return savedHash == hashPassword(inputPassword);
}
