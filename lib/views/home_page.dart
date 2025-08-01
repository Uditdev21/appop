import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import '../controllers/session_list_controller.dart';
import '../controllers/session_controller.dart';
import '../models/session_meta.dart';
import '../services/zip_service.dart';
import '../views/session_player.dart';

class HomePage extends StatelessWidget {
  final controller = Get.put(SessionListController());

  void importSession() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );

    if (result != null) {
      final file = File(result.files.single.path!);
      final path = await ZipService.unzipSession(file);

      final jsonPath = await _findJsonFilePath(path);
      if (jsonPath == null) {
        Get.snackbar("Import Failed", "No JSON file found in the session folder.");
        return;
      }

      final jsonStr = await File(jsonPath).readAsString();
      final json = jsonDecode(jsonStr);

      if (!json.containsKey('metadata') || !json.containsKey('sequence')) {
        Get.snackbar("Import Failed", "Invalid session structure.");
        return;
      }

      final meta = SessionMeta(
        id: json['metadata']['id'],
        title: json['metadata']['title'],
        path: path,
      );

      await controller.addSession(meta);
    }
  }

  /// Utility method to find the first .json file inside the extracted folder
  Future<String?> _findJsonFilePath(String directoryPath) async {
    final dir = Directory(directoryPath);
    final files = dir.listSync(recursive: true);
    for (var file in files) {
      if (file is File && file.path.endsWith('.json')) {
        return file.path;
      }
    }
    return null;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Yoga Sessions'),
        actions: [
          IconButton(onPressed: importSession, icon: Icon(Icons.add)),
        ],
      ),
      body: Obx(() {
        if (controller.sessions.isEmpty) return Center(child: Text("No sessions added"));
        return ListView.builder(
          itemCount: controller.sessions.length,
          itemBuilder: (_, index) {
            final session = controller.sessions[index];
            return ListTile(
              title: Text(session.title),
              onTap: () async {
                final sessionCtrl = Get.put(SessionController());
                await sessionCtrl.loadSession(session.path);
                Get.to(() => SessionPlayer());
              },
              onLongPress: () => controller.clearAll(),
            );
          },
        );
      }),
    );
  }
}
