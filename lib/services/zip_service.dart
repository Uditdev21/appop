import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class ZipService {
  static Future<String> unzipSession(File zipFile) async {
    final bytes = zipFile.readAsBytesSync();
    final archive = ZipDecoder().decodeBytes(bytes);

    final appDocDir = await getApplicationDocumentsDirectory();
    final sessionId = Uuid().v4();
    final outputDir = Directory('${appDocDir.path}/$sessionId');
    await outputDir.create(recursive: true);

    for (final file in archive) {
      final filename = '${outputDir.path}/${file.name}';
      if (file.isFile) {
        final outFile = File(filename);
        await outFile.create(recursive: true);
        await outFile.writeAsBytes(file.content as List<int>);
      } else {
        await Directory(filename).create(recursive: true);
      }
    }

    return outputDir.path;
  }
}
