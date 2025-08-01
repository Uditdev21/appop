import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';

class PoseStep {
  final String text;
  final int startSec;
  final int endSec;
  final String imageRef;

  PoseStep({
    required this.text,
    required this.startSec,
    required this.endSec,
    required this.imageRef,
  });

  factory PoseStep.fromJson(Map<String, dynamic> json) => PoseStep(
    text: json['text'],
    startSec: json['startSec'],
    endSec: json['endSec'],
    imageRef: json['imageRef'],
  );
}

class SessionStep {
  final PoseStep step;
  final String audioRef;

  SessionStep({
    required this.step,
    required this.audioRef,
  });
}


class SessionController extends GetxController {
  var currentImage = ''.obs;
  var currentText = ''.obs;

  late String imageBasePath;
  late String audioBasePath;

  List<SessionStep> fullScript = [];
  Map<String, String> audioMap = {};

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

  Future<void> loadSession(String path) async {
    final jsonPath = await _findJsonFilePath(path);
    if (jsonPath == null) throw Exception("No JSON file found in session directory.");

    final jsonStr = await File(jsonPath).readAsString();
    final json = jsonDecode(jsonStr);

    if (!json.containsKey('sequence') || !json.containsKey('assets')) {
      throw Exception("Invalid session JSON structure.");
    }

    imageBasePath = '$path/Catcow/Images/';
    audioBasePath = '$path/Catcow/Audio/';
    fullScript.clear();

    // Build audio map (e.g. "intro": "cat_cow_intro.mp3")
    audioMap = Map<String, String>.from(json['assets']['audio']);

    final sequence = json['sequence'] as List;
    final loopCount = json['metadata']?['defaultLoopCount'] ?? 1;

    for (final block in sequence) {
      final audioRef = block['audioRef'] as String;
      final type = block['type'];

      final steps = block['script'] as List;

      if (type == 'loop') {
        for (int i = 0; i < loopCount; i++) {
          for (final step in steps) {
            fullScript.add(SessionStep(
              step: PoseStep.fromJson(step),
              audioRef: audioRef,
            ));
          }
        }
      } else {
        for (final step in steps) {
          fullScript.add(SessionStep(
            step: PoseStep.fromJson(step),
            audioRef: audioRef,
          ));
        }
      }
    }

    currentText.value = '';
    currentImage.value = '';
  }

  Future<void> setStep(PoseStep step) async {
    final imageName = step.imageRef.endsWith('.png') ? step.imageRef : '${step.imageRef}.png';
    final fullPath = '$imageBasePath$imageName';

    final imageFile = File(fullPath);
    if (await imageFile.exists()) {
      currentText.value = step.text;
      currentImage.value = imageFile.path;
      print('✅ Showing image: $fullPath');
    } else {
      print('❌ Image not found at: $fullPath');
      currentText.value = step.text;
      currentImage.value = '';
    }
  }
}
