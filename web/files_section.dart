import 'package:web/web.dart' as web;
import 'models.dart';
import 'files_manager.dart';

// مكون قسم الملفات
class FilesSection {
  final FilesManager filesManager;
  web.HTMLElement? container;
  String? currentFolderId;
  
  FilesSection(this.filesManager);

  void render(web.HTMLElement parent) {
    container = web.document.createElement('div') as web.HTMLElement;
    container!.className = 'files-section';
    
    parent.innerHTML = '';
    parent.appendChild(container!);
    
    _renderFoldersView();
  }

  void _renderFoldersView() {
    container!.innerHTML = '''
      <div class="files-header">
        <h2>📂 ملفاتي</h2>
        <button class="create-folder-btn" id="createFolderBtn">
          ➕ إنشاء مجلد جديد
        </button>
      </div>
      
      <div class="folders-grid" id="foldersGrid">
        <!-- المجلدات ستظهر هنا -->
      </div>
    ''';

    _renderFolders();
    _setupFolderEvents();
  }

  void _renderFolders() {
    final foldersGrid = web.document.querySelector('#foldersGrid') as web.HTMLElement;
    foldersGrid.innerHTML = '';

    for (final folder in filesManager.folders) {
      final folderElement = web.document.createElement('div') as web.HTMLElement;
      folderElement.className = 'folder-card';
      
      final filesCount = filesManager.getFilesInFolder(folder.id).length;
      final completedFiles = filesManager.getFilesInFolder(folder.id)
          .where((f) => f.isCompleted).length;
      
      folderElement.innerHTML = '''
        <div class="folder-header">
          <span class="folder-icon">📁</span>
          <span class="folder-name">${folder.name}</span>
          <div class="folder-actions">
            <button class="edit-folder-btn" data-folder-id="${folder.id}">✏️</button>
            <button class="delete-folder-btn" data-folder-id="${folder.id}">🗑️</button>
          </div>
        </div>
        <div class="folder-stats">
          <span>$filesCount ملف</span>
          <span>$completedFiles مكتمل</span>
        </div>
        <div class="folder-date">
          آخر تعديل: ${_formatDate(folder.lastModified)}
        </div>
      ''';

      folderElement.addEventListener('click', (event) {
        // التأكد من أن النقر لم يكن على أزرار الإجراءات
        final target = event.target as web.HTMLElement;
        if (!target.classList.contains('edit-folder-btn') && 
            !target.classList.contains('delete-folder-btn') &&
            !target.closest('.folder-actions')) {
          _openFolder(folder.id);
        }
      });

      foldersGrid.appendChild(folderElement);
    }

    if (filesManager.folders.isEmpty) {
      foldersGrid.innerHTML = '''
        <div class="empty-state">
          <div class="empty-icon">📂</div>
          <h3>لا توجد مجلدات بعد</h3>
          <p>ابدأ بإنشاء مجلد جديد لتنظيم ملفاتك</p>
        </div>
      ''';
    }
  }

  void _setupFolderEvents() {
    // زر إنشاء مجلد جديد
    final createBtn = web.document.querySelector('#createFolderBtn') as web.HTMLButtonElement;
    createBtn.addEventListener('click', (event) => _showCreateFolderDialog());

    // أزرار تعديل المجلدات
    final editBtns = web.document.querySelectorAll('.edit-folder-btn');
    for (int i = 0; i < editBtns.length; i++) {
      final btn = editBtns.item(i) as web.HTMLButtonElement;
      btn.addEventListener('click', (event) {
        event.stopPropagation();
        final folderId = btn.getAttribute('data-folder-id')!;
        _showRenameFolderDialog(folderId);
      });
    }

    // أزرار حذف المجلدات
    final deleteBtns = web.document.querySelectorAll('.delete-folder-btn');
    for (int i = 0; i < deleteBtns.length; i++) {
      final btn = deleteBtns.item(i) as web.HTMLButtonElement;
      btn.addEventListener('click', (event) {
        event.stopPropagation();
        final folderId = btn.getAttribute('data-folder-id')!;
        _showDeleteFolderDialog(folderId);
      });
    }
  }

  void _showCreateFolderDialog() {
    final folderName = web.window.prompt('اسم المجلد الجديد:');
    if (folderName != null && folderName.trim().isNotEmpty) {
      filesManager.createFolder(folderName.trim());
      _renderFolders();
    }
  }

  void _showRenameFolderDialog(String folderId) {
    final folder = filesManager.getFolderById(folderId);
    if (folder == null) return;
    final newName = web.window.prompt('اسم المجلد الجديد:', folder.name);
    if (newName != null && newName.trim().isNotEmpty) {
      filesManager.renameFolder(folderId, newName.trim());
      _renderFolders();
    }
  }

  void _showDeleteFolderDialog(String folderId) {
    final folder = filesManager.folders.firstWhere((f) => f.id == folderId);
    final filesCount = filesManager.getFilesInFolder(folderId).length;
    
    String message = 'هل أنت متأكد من حذف مجلد "${folder.name}"؟';
    if (filesCount > 0) {
      message += '\nسيتم حذف $filesCount ملف مع المجلد.';
    }
    
    if (web.window.confirm(message)) {
      filesManager.deleteFolder(folderId);
      _renderFolders();
    }
  }

  void _openFolder(String folderId) {
    currentFolderId = folderId;
    _renderFolderContents(folderId);
  }

  void _renderFolderContents(String folderId) {
    final folder = filesManager.folders.firstWhere((f) => f.id == folderId);
    final files = filesManager.getFilesInFolder(folderId);

    container!.innerHTML = '''
      <div class="folder-header">
        <button class="back-btn" id="backBtn">← العودة</button>
        <h2>📁 ${folder.name}</h2>
        <div class="folder-actions">
          <input type="file" id="fileInput" accept=".pdf" style="display: none;">
          <button class="add-file-btn" id="addFileBtn">➕ إضافة ملف PDF</button>
        </div>
      </div>
      
      <div class="files-grid" id="filesGrid">
        <!-- الملفات ستظهر هنا -->
      </div>
    ''';

    _renderFiles(files);
    _setupFileEvents();
  }

  void _renderFiles(List<FileModel> files) {
    final filesGrid = web.document.querySelector('#filesGrid') as web.HTMLElement;
    filesGrid.innerHTML = '';

    for (final file in files) {
      final fileElement = web.document.createElement('div') as web.HTMLElement;
      fileElement.className = 'file-card';
      
      final progressPercent = (file.progress * 100).round();
      final progressClass = file.isCompleted ? 'completed' : 
          (file.progress > 0.5 ? 'good' : (file.progress > 0 ? 'started' : 'not-started'));

      fileElement.innerHTML = '''
        <div class="file-header">
          <span class="file-icon">📄</span>
          <span class="file-name">${file.name}</span>
          <div class="file-actions">
            <button class="edit-file-btn" data-file-id="${file.id}">✏️</button>
            <button class="delete-file-btn" data-file-id="${file.id}">🗑️</button>
          </div>
        </div>
        
        <div class="file-progress">
          <div class="progress-bar">
            <div class="progress-fill $progressClass" style="width: ${file.progress * 100}%"></div>
          </div>
          <span class="progress-text">$progressPercent%</span>
        </div>
        
        <div class="file-status">
          ${file.isCompleted ? '<span class="completed-badge">✅ مكتمل</span>' : '<span class="in-progress">قيد التقدم</span>'}
        </div>
        
        <div class="file-date">
          آخر تعديل: ${_formatDate(file.lastModified)}
        </div>
      ''';

      fileElement.addEventListener('click', (event) {
        final target = event.target as web.HTMLElement;
        if (!target.classList.contains('edit-file-btn') && 
            !target.classList.contains('delete-file-btn') &&
            !target.closest('.file-actions')) {
          _openFile(file.id);
        }
      });

      filesGrid.appendChild(fileElement);
    }

    if (files.isEmpty) {
      filesGrid.innerHTML = '''
        <div class="empty-state">
          <div class="empty-icon">📄</div>
          <h3>لا توجد ملفات في هذا المجلد</h3>
          <p>أضف ملف PDF جديد للبدء</p>
        </div>
      ''';
    }
  }

  void _setupFileEvents() {
    // زر العودة
    final backBtn = web.document.querySelector('#backBtn') as web.HTMLButtonElement;
    backBtn.addEventListener('click', (event) => _renderFoldersView());

    // زر إضافة ملف
    final addFileBtn = web.document.querySelector('#addFileBtn') as web.HTMLButtonElement;
    final fileInput = web.document.querySelector('#fileInput') as web.HTMLInputElement;
    
    addFileBtn.addEventListener('click', (event) => fileInput.click());
    fileInput.addEventListener('change', (event) => _handleFileUpload(event));

    // أزرار تعديل الملفات
    final editBtns = web.document.querySelectorAll('.edit-file-btn');
    for (int i = 0; i < editBtns.length; i++) {
      final btn = editBtns.item(i) as web.HTMLButtonElement;
      btn.addEventListener('click', (event) {
        event.stopPropagation();
        final fileId = btn.getAttribute('data-file-id')!;
        _showRenameFileDialog(fileId);
      });
    }

    // أزرار حذف الملفات
    final deleteBtns = web.document.querySelectorAll('.delete-file-btn');
    for (int i = 0; i < deleteBtns.length; i++) {
      final btn = deleteBtns.item(i) as web.HTMLButtonElement;
      btn.addEventListener('click', (event) {
        event.stopPropagation();
        final fileId = btn.getAttribute('data-file-id')!;
        _showDeleteFileDialog(fileId);
      });
    }
  }

  void _handleFileUpload(web.Event event) async {
    final input = event.target as web.HTMLInputElement;
    final files = input.files;
    
    if (files != null && files.length > 0) {
      final file = files.item(0)!;
      if (file.type == 'application/pdf') {
        final fileName = web.window.prompt('اسم الملف:', file.name.replaceAll('.pdf', ''));
        if (fileName != null && fileName.trim().isNotEmpty) {
          final fileModel = await filesManager.addPdfFile(fileName.trim(), currentFolderId!, file);
          if (fileModel != null) {
            final files = filesManager.getFilesInFolder(currentFolderId!);
            _renderFiles(files);
          } else {
            web.window.alert('حدث خطأ في رفع الملف');
          }
        }
      } else {
        web.window.alert('يرجى اختيار ملف PDF فقط');
      }
    }
    
    input.value = ''; // مسح الاختيار
  }

  void _showRenameFileDialog(String fileId) {
    final file = filesManager.files.firstWhere((f) => f.id == fileId);
    final newName = web.window.prompt('اسم الملف الجديد:', file.name.replaceAll('.pdf', ''));
    if (newName != null && newName.trim().isNotEmpty) {
      filesManager.renameFile(fileId, newName.trim());
      final files = filesManager.getFilesInFolder(currentFolderId!);
      _renderFiles(files);
    }
  }

  void _showDeleteFileDialog(String fileId) {
    final file = filesManager.files.firstWhere((f) => f.id == fileId);
    if (web.window.confirm('هل أنت متأكد من حذف الملف "${file.name}"؟')) {
      filesManager.deleteFile(fileId);
      final files = filesManager.getFilesInFolder(currentFolderId!);
      _renderFiles(files);
    }
  }

  void _openFile(String fileId) {
    // سيتم تطوير هذه الوظيفة لاحقاً لفتح قارئ PDF
    print('فتح الملف: $fileId');
    web.window.alert('قارئ PDF قيد التطوير...');
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}