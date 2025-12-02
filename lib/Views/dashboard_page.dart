import 'dart:io';
import 'package:flutter/material.dart';
import 'package:oasis_barcode/Views/scanner/barcode_list_page.dart';
import 'dashboard/file_service.dart';
import 'dashboard/create_file_dialog.dart';
import 'dashboard/delete_file_dialog.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<FileSystemEntity> files = [];

  @override
  void initState() {
    super.initState();
    loadFiles();
  }

  Future<void> loadFiles() async {
    files = await FileService.listFiles();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("File Dashboard"),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await showCreateFileDialog(context);
          await loadFiles();
        },
      ),
      body: ListView.builder(
        itemCount: files.length,
        itemBuilder: (context, index) {
          final file = files[index];

          return ListTile(
            leading: const Icon(Icons.description),
            title: Text(file.path.split('/').last),
            onTap: () {
              final filename = file.path.split('/').last.replaceAll('.txt', '');
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BarcodeListPage(
                    fileName: filename,
                  ),
                ),
              );
            },
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.blue),
                  onPressed: () async {
                    final currentFile = file;
                    final keyName =
                        currentFile.path.split('/').last.replaceAll('.txt', '');

                    final generatedFile =
                        await generateFileFromBarcodes(keyName);

                    await Share.shareXFiles(
                      [XFile(generatedFile.path)],
                      text: "Barcodes for $keyName",
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    await showDeleteFileDialog(context, file.path);
                    await loadFiles();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> shareTextFile(String filePath) async {
    final file = File(filePath);

    if (!await file.exists()) {
      print("File does not exist: $filePath");
      return;
    }

    await Share.shareXFiles(
      [XFile(filePath)],
      text: "Sharing file",
    );
  }

  Future<File> saveBarcodesToFile(String fileName) async {
    // Load barcodes from SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString(fileName); // key = fileName
    List<dynamic> list = raw != null ? jsonDecode(raw) : [];

    // Build readable text
    String content = "";
    for (var item in list) {
      content += "${item['code']}: ${item['quantity']}\n";
    }

    // Save to file
    final dir = await getApplicationDocumentsDirectory();
    final filePath = "${dir.path}/$fileName";
    final file = File(filePath);

    await file.writeAsString(content);

    return file;
  }

  Future<File> generateFileFromBarcodes(String fileName) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // DO NOT add/remove .txt — use the exact key used when saving in prefs
    String? raw = prefs.getString(fileName);
    List<dynamic> list = raw != null ? jsonDecode(raw) : [];

    String content = list.isEmpty
        ? "No barcodes yet"
        : list.map((e) => "${e['code']}: ${e['quantity']}").join("\n");

    // Save to app documents folder
    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/$fileName.txt"); // .txt for file only

    await file.writeAsString(content);

    return file;
  }
}
