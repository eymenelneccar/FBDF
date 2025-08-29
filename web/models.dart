// نماذج البيانات لإدارة المجلدات والملفات

class FileModel {
  final String id;
  String name;
  final String type; // 'pdf', 'note', etc.
  final DateTime createdAt;
  DateTime lastModified;
  double progress; // نسبة التقدم 0.0 - 1.0
  String? content; // محتوى الملف (base64 للـ PDF أو نص للنوتات)
  bool isCompleted;
  String? folderId; // معرف المجلد الذي ينتمي إليه الملف

  FileModel({
    required this.id,
    required this.name,
    required this.type,
    required this.createdAt,
    required this.lastModified,
    this.progress = 0.0,
    this.content,
    this.isCompleted = false,
    this.folderId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
      'lastModified': lastModified.toIso8601String(),
      'progress': progress,
      'content': content,
      'isCompleted': isCompleted,
      'folderId': folderId,
    };
  }

  static FileModel fromJson(Map<String, dynamic> json) {
    return FileModel(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      createdAt: DateTime.parse(json['createdAt']),
      lastModified: DateTime.parse(json['lastModified']),
      progress: (json['progress'] ?? 0.0).toDouble(),
      content: json['content'],
      isCompleted: json['isCompleted'] ?? false,
      folderId: json['folderId'],
    );
  }
}

class FolderModel {
  final String id;
  String name;
  final DateTime createdAt;
  DateTime lastModified;
  List<String> fileIds; // معرفات الملفات داخل المجلد

  FolderModel({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.lastModified,
    List<String>? fileIds,
  }) : fileIds = fileIds ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'lastModified': lastModified.toIso8601String(),
      'fileIds': fileIds,
    };
  }

  static FolderModel fromJson(Map<String, dynamic> json) {
    return FolderModel(
      id: json['id'],
      name: json['name'],
      createdAt: DateTime.parse(json['createdAt']),
      lastModified: DateTime.parse(json['lastModified']),
      fileIds: List<String>.from(json['fileIds'] ?? []),
    );
  }
}

class NoteModel {
  final String id;
  String title;
  String content;
  final DateTime createdAt;
  DateTime lastModified;
  String? linkedFileId; // ملف PDF مرتبط بهذه النوتة
  List<String> images; // قائمة بالصور المضافة (base64)

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.lastModified,
    this.linkedFileId,
    List<String>? images,
  }) : images = images ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'lastModified': lastModified.toIso8601String(),
      'linkedFileId': linkedFileId,
      'images': images,
    };
  }

  static NoteModel fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      lastModified: DateTime.parse(json['lastModified']),
      linkedFileId: json['linkedFileId'],
      images: List<String>.from(json['images'] ?? []),
    );
  }
}