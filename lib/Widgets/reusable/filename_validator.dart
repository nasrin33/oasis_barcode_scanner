import 'package:flutter/services.dart';

final fileNameRegExp = RegExp(r'^[A-Za-z0-9.-]+$');

final fileNameFormatter = FilteringTextInputFormatter.allow(
  RegExp(r'[A-Za-z0-9.-]'),
);

String? validateFileName(String value) {
  if (value.isEmpty) {
    return "Enter file name";
  }
  if (!fileNameRegExp.hasMatch(value)) {
    return "Only letters, digits, dot (.) and hyphen (-) allowed.";
  }
  if (value.length > 255) {
    return "File name too long.";
  }
  return null;
}
