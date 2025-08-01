import 'package:get/get.dart';
import '../models/session_meta.dart';
import '../services/session_storage_service.dart';

class SessionListController extends GetxController {
  var sessions = <SessionMeta>[].obs;

  @override
  void onInit() {
    loadSessions();
    super.onInit();
  }

  void loadSessions() async {
    sessions.value = await SessionStorageService.getAllSessions();
  }

  Future<void> addSession(SessionMeta meta) async {
    await SessionStorageService.saveSession(meta);
    loadSessions();
  }

  Future<void> clearAll() async {
    await SessionStorageService.clearAllSessions();
    loadSessions();
  }
}
