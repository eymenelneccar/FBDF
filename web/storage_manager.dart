import 'package:web/web.dart' as web;
import 'dart:convert';
import 'models.dart';

// مدير التخزين المحلي
class StorageManager {
  static const String _foldersKey = 'studygenius_folders';
  static const String _filesKey = 'studygenius_files';
  static const String _notesKey = 'studygenius_notes';

  // حفظ المجلدات
  static void saveFolders(List<FolderModel> folders) {
    final List<Map<String, dynamic>> foldersJson = 
        folders.map((folder) => folder.toJson()).toList();
    web.window.localStorage[_foldersKey] = jsonEncode(foldersJson);
  }

  // تحميل المجلدات
  static List<FolderModel> loadFolders() {
    final String? foldersData = web.window.localStorage[_foldersKey];
    if (foldersData == null) return [];
    
    try {
      final List<dynamic> foldersJson = jsonDecode(foldersData);
      return foldersJson.map((json) => FolderModel.fromJson(json)).toList();
    } catch (e) {
      print('خطأ في تحميل المجلدات: $e');
      return [];
    }
  }

  // حفظ الملفات
  static void saveFiles(List<FileModel> files) {
    final List<Map<String, dynamic>> filesJson = 
        files.map((file) => file.toJson()).toList();
    web.window.localStorage[_filesKey] = jsonEncode(filesJson);
  }

  // تحميل الملفات
  static List<FileModel> loadFiles() {
    final String? filesData = web.window.localStorage[_filesKey];
    if (filesData == null) return [];
    
    try {
      final List<dynamic> filesJson = jsonDecode(filesData);
      return filesJson.map((json) => FileModel.fromJson(json)).toList();
    } catch (e) {
      print('خطأ في تحميل الملفات: $e');
      return [];
    }
  }

  // حفظ النوتات
  static void saveNotes(List<NoteModel> notes) {
    final List<Map<String, dynamic>> notesJson = 
        notes.map((note) => note.toJson()).toList();
    web.window.localStorage[_notesKey] = jsonEncode(notesJson);
  }

  // تحميل النوتات
  static List<NoteModel> loadNotes() {
    final String? notesData = web.window.localStorage[_notesKey];
    if (notesData == null) return [];
    
    try {
      final List<dynamic> notesJson = jsonDecode(notesData);
      return notesJson.map((json) => NoteModel.fromJson(json)).toList();
    } catch (e) {
      print('خطأ في تحميل النوتات: $e');
      return [];
    }
  }

  // إنشاء معرف فريد
  static String generateId() {
    final DateTime now = DateTime.now();
    return '${now.millisecondsSinceEpoch}_${(web.window.crypto.getRandomValues(web.Uint8Array(4))[0] * 1000).round()}';
  }

  // مسح جميع البيانات (للاختبار)
  static void clearAllData() {
    web.window.localStorage.removeItem(_foldersKey);
    web.window.localStorage.removeItem(_filesKey);
    web.window.localStorage.removeItem(_notesKey);
  }
}