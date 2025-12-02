import 'package:flutter/material.dart';
import 'package:oasis_barcode/Widgets/reusable/color_button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oasis_barcode/Widgets/reusable/filename_validator.dart';
import 'file_service.dart';

Future<void> showCreateFileDialog(BuildContext context) async {
  TextEditingController entryController = TextEditingController();

  await showDialog(
    context: context,
    builder: (_) {
      return AlertDialog(
        title: const Text("Create New File"),
        content: TextFormField(
          controller: entryController,
          inputFormatters: [fileNameFormatter],
          decoration: const InputDecoration(
            labelText: "File Name",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          ColorButton(
              text: 'Cancel',
              color: Colors.red,
              onTap: () {
                Navigator.pop(context);
              }),
          ColorButton(
              text: 'Save',
              color: Colors.blue,
              onTap: () async {
                final error = validateFileName(entryController.text);
                if (error != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(error)));
                  return;
                }

                // Get username and warehouse from SharedPreferences
                SharedPreferences prefs = await SharedPreferences.getInstance();
                final username = prefs.getString("username") ?? "user";
                final warehouse = prefs.getString("warehouse") ?? "warehouse";

                // Combine to form file name
                final fileName = "$username-$warehouse-${entryController.text}";

                // Create file
                await FileService.createTextFile(fileName);

                Navigator.pop(context);
              }),
        ],
      );
    },
  );
}
