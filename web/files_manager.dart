import 'package:web/web.dart' as web;
import 'models.dart';
import 'storage_manager.dart';
import 'dart:convert';

// مدير الملفات والمجلدات
class FilesManager {
  List<FolderModel> folders = [];
  List<FileModel> files = [];
  List<NoteModel> notes = [];
  String? currentOpenFileId;
  String? currentFolderId;

  FilesManager() {
    _loadData();
  }

  // تحميل البيانات من التخزين المحلي
  void _loadData() {
    folders = StorageManager.loadFolders();
    files = StorageManager.loadFiles();
    notes = StorageManager.loadNotes();
  }

  // حفظ البيانات في التخزين المحلي
  void _saveData() {
    StorageManager.saveFolders(folders);
    StorageManager.saveFiles(files);
    StorageManager.saveNotes(notes);
  }

  // إنشاء مجلد جديد
  FolderModel createFolder(String name) {
    final folder = FolderModel(
      id: StorageManager.generateId(),
      name: name,
      createdAt: DateTime.now(),
      lastModified: DateTime.now(),
    );
    folders.add(folder);
    _saveData();
    return folder;
  }

  // حذف مجلد
  void deleteFolder(String folderId) {
    // حذف جميع الملفات في المجلد أولاً
    files.removeWhere((file) => file.folderId == folderId);
    folders.removeWhere((folder) => folder.id == folderId);
    _saveData();
  }

  // إعادة تسمية مجلد
  void renameFolder(String folderId, String newName) {
    final folder = folders.firstWhere((f) => f.id == folderId);
    folder.name = newName;
    folder.lastModified = DateTime.now();
    _saveData();
  }

  // إضافة ملف PDF جديد
  Future<FileModel?> addPdfFile(String name, String folderId, web.File webFile) async {
    try {
      // قراءة محتوى الملف وتحويله إلى base64
      final reader = web.FileReader();
      reader.readAsDataURL(webFile);
      
      // انتظار اكتمال القراءة
      await reader.onLoad.first;
      
      final String? dataUrl = reader.result as String?;
      if (dataUrl == null) return null;

      final file = FileModel(
        id: StorageManager.generateId(),
        name: name.endsWith('.pdf') ? name : '$name.pdf',
        type: 'pdf',
        createdAt: DateTime.now(),
        lastModified: DateTime.now(),
        content: dataUrl,
        folderId: folderId,
      );

      files.add(file);
      
      // إضافة معرف الملف للمجلد
      final folder = folders.firstWhere((f) => f.id == folderId);
      folder.fileIds.add(file.id);
      folder.lastModified = DateTime.now();
      
      _saveData();
      return file;
    } catch (e) {
      print('خطأ في إضافة الملف: $e');
      return null;
    }
  }

  // حذف ملف
  void deleteFile(String fileId) {
    final file = files.firstWhere((f) => f.id == fileId);
    
    // إزالة معرف الملف من المجلد
    if (file.folderId != null) {
      final folder = folders.firstWhere((f) => f.id == file.folderId);
      folder.fileIds.remove(fileId);
      folder.lastModified = DateTime.now();
    }
    
    files.removeWhere((f) => f.id == fileId);
    _saveData();
  }

  // إعادة تسمية ملف
  void renameFile(String fileId, String newName) {
    final file = files.firstWhere((f) => f.id == fileId);
    file.name = newName.endsWith('.pdf') ? newName : '$newName.pdf';
    file.lastModified = DateTime.now();
    _saveData();
  }

  // تحديث نسبة التقدم للملف
  void updateFileProgress(String fileId, double progress) {
    final file = files.firstWhere((f) => f.id == fileId);
    file.progress = progress.clamp(0.0, 1.0);
    file.lastModified = DateTime.now();
    _saveData();
  }

  // وضع علامة "مكتمل" على الملف
  void markFileAsCompleted(String fileId) {
    final file = files.firstWhere((f) => f.id == fileId);
    file.isCompleted = true;
    file.progress = 1.0;
    file.lastModified = DateTime.now();
    _saveData();
  }

  // إنشاء نوتة جديدة
  NoteModel createNote(String title, String content, {String? linkedFileId}) {
    final note = NoteModel(
      id: StorageManager.generateId(),
      title: title,
      content: content,
      createdAt: DateTime.now(),
      lastModified: DateTime.now(),
      linkedFileId: linkedFileId,
    );
    notes.add(note);
    _saveData();
    return note;
  }

  // الحصول على ملفات مجلد معين
  List<FileModel> getFilesInFolder(String folderId) {
    return files.where((file) => file.folderId == folderId).toList();
  }

  // الحصول على مجلد بالمعرف
  FolderModel? getFolderById(String folderId) {
    try {
      return folders.firstWhere((f) => f.id == folderId);
    } catch (e) {
      return null;
    }
  }

  // الحصول على ملف بالمعرف
  FileModel? getFileById(String fileId) {
    try {
      return files.firstWhere((f) => f.id == fileId);
    } catch (e) {
      return null;
    }
  }

  // الحصول على الملفات المكتملة
  List<FileModel> getCompletedFiles() {
    return files.where((file) => file.isCompleted).toList();
  }

  // الحصول على النوتات المرتبطة بملف
  List<NoteModel> getNotesForFile(String fileId) {
    return notes.where((note) => note.linkedFileId == fileId).toList();
  }

  // البحث في الملفات
  List<FileModel> searchFiles(String query) {
    final lowercaseQuery = query.toLowerCase();
    return files.where((file) => 
        file.name.toLowerCase().contains(lowercaseQuery)).toList();
  }
}