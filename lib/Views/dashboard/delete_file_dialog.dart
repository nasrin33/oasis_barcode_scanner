import 'package:flutter/material.dart';
import 'package:oasis_barcode/Widgets/reusable/color_button.dart';
import 'password_hash.dart';
import 'file_service.dart';

Future<void> showDeleteFileDialog(BuildContext context, String filePath) async {
  TextEditingController passwordController = TextEditingController();

  await showDialog(
    context: context,
    builder: (_) {
      return AlertDialog(
        title: const Text("Delete File"),
        content: TextFormField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: "Enter Password",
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
              text: 'Delete',
              color: Colors.blue,
              onTap: () async {
                bool ok = await verifyPassword(passwordController.text);

                if (!ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Incorrect password")),
                  );
                  return;
                }

                await FileService.deleteFile(filePath);
                Navigator.pop(context);
              }),
        ],
      );
    },
  );
}
