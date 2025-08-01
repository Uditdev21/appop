import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import '../controllers/session_controller.dart';

class SessionPlayer extends StatefulWidget {
  @override
  State<SessionPlayer> createState() => _SessionPlayerState();
}

class _SessionPlayerState extends State<SessionPlayer> {
  final controller = Get.find<SessionController>();
  final player = AudioPlayer();
  int currentStep = 0;
  Duration currentDuration = Duration.zero;
  Timer? timer;
  bool isPlaying = true;

  @override
  void initState() {
    super.initState();
    // player.onPlayerError.listen((msg) {
    //   print("❌ AudioPlayer Error: $msg");
    // });
    playNextStep();
  }

  void playNextStep() async {
    if (currentStep >= controller.fullScript.length) {
      stopSession();
      return;
    }

    final sessionStep = controller.fullScript[currentStep];
    final step = sessionStep.step;
    final audioKey = sessionStep.audioRef;

    controller.setStep(step);

    final duration = Duration(seconds: step.endSec - step.startSec);
    currentDuration = duration;

    final audioFileName = controller.audioMap[audioKey];
    final audioPath = '${controller.audioBasePath}$audioFileName';

    print('🎧 Playing audio: $audioPath');

    try {
      await player.stop();
      await player.play(DeviceFileSource(audioPath));
      print('✅ Audio started');
    } catch (e) {
      print('❌ Audio play error: $e');
    }

    timer?.cancel();
    timer = Timer.periodic(Duration(seconds: 1), (t) {
      setState(() {
        currentDuration -= const Duration(seconds: 1);
        if (currentDuration.inSeconds <= 0) {
          t.cancel();
          currentStep++;
          playNextStep();
        }
      });
    });
  }


  void togglePlayPause() {
    setState(() {
      isPlaying = !isPlaying;
    });

    if (isPlaying) {
      print('▶️ Resuming audio');
      player.resume();
      timer = Timer.periodic(Duration(seconds: 1), (t) {
        setState(() {
          currentDuration -= const Duration(seconds: 1);
          if (currentDuration.inSeconds <= 0) {
            t.cancel();
            currentStep++;
            playNextStep();
          }
        });
      });
    } else {
      print('⏸️ Pausing audio');
      player.pause();
      timer?.cancel();
    }
  }

  void stopSession() {
    print('🛑 Stopping session');
    timer?.cancel();
    player.stop();
    Get.back();
  }

  @override
  void dispose() {
    print('🔁 Disposing session and audio player');
    timer?.cancel();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yoga Session'),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: stopSession,
          )
        ],
      ),
      body: Obx(() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          controller.currentImage.value.isEmpty
              ? const Placeholder(fallbackHeight: 200)
              : Image.file(
            File(controller.currentImage.value),
            height: 200,
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              controller.currentText.value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: LinearProgressIndicator(
              value: currentDuration.inSeconds > 0
                  ? 1.0 -
                  (currentDuration.inSeconds /
                      ((controller.fullScript[currentStep].step.endSec -
                          controller.fullScript[currentStep].step.startSec)
                      ))
                  : 1.0,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "${currentDuration.inSeconds}s remaining",
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          IconButton(
            icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
            iconSize: 48,
            onPressed: togglePlayPause,
          ),
        ],
      )),
    );
  }
}
