import 'dart:io';
import 'package:path_provider/path_provider.dart';

class FileService {
  static Future<String> getDirPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  static Future<File> createTextFile(String filename) async {
    final dir = await getDirPath();
    final file = File('$dir/$filename.txt');
    return await file.writeAsString("File created: $filename");
  }

  static Future<List<FileSystemEntity>> listFiles() async {
    final dir = await getDirPath();
    final folder = Directory(dir);
    return folder.listSync().where((f) => f.path.endsWith('.txt')).toList();
  }

  static Future<void> deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
