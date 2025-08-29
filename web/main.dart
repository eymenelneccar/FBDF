import 'dart:html' as html;

class MenuItem {
  final String id;
  final String name;
  final String icon;
  
  MenuItem(this.id, this.name, this.icon);
}

class StudyGeniusApp {
  String activeSection = 'dashboard';
  bool sidebarOpen = true;
  
  final List<MenuItem> menuItems = [
    MenuItem('dashboard', 'لوحة التحكم', '🏠'),
    MenuItem('files', 'ملفاتي', '📂'),
    MenuItem('notes', 'النوتات', '📝'),
    MenuItem('gemini', 'Gemini', '🤖'),
    MenuItem('audio', 'الملفات الصوتية', '🎧'),
    MenuItem('quiz', 'كويز', '❓'),
    MenuItem('flashcards', 'فلاش كارت', '🃏'),
    MenuItem('completed', 'المكتمل', '✅'),
    MenuItem('important', 'المهم', '⭐'),
  ];
  
  final Map<String, String> sectionTitles = {
    'dashboard': 'لوحة التحكم الرئيسية',
    'files': 'ملفاتي',
    'notes': 'النوتات',
    'gemini': 'مساعد Gemini الذكي',
    'audio': 'الملفات الصوتية',
    'quiz': 'الكويزات والاختبارات',
    'flashcards': 'البطاقات التعليمية',
    'completed': 'المهام المكتملة',
    'important': 'المهام المهمة',
  };

  void init() {
    _setupSidebar();
    _setupMenuToggle();
    _updateContent();
  }
  
  void _setupSidebar() {
    final nav = html.document.querySelector('#sidebarNav')!;
    nav.innerHtml = '';
    
    for (final item in menuItems) {
      final button = html.document.createElement('button') as html.ButtonElement;
      button.className = 'nav-item ${activeSection == item.id ? 'active' : ''}';
      button.innerHtml = '''
        <span class="nav-icon">${item.icon}</span>
        <span class="nav-text">${item.name}</span>
      ''';
      
      button.onClick.listen((event) => _setActiveSection(item.id));
      
      nav.append(button);
    }
  }
  
  void _setupMenuToggle() {
    final toggle = html.document.querySelector('#menuToggle')!;
    toggle.onClick.listen((event) => _toggleSidebar());
  }
  
  void _setActiveSection(String section) {
    activeSection = section;
    _updateContent();
    _updateActiveNav();
  }
  
  void _toggleSidebar() {
    sidebarOpen = !sidebarOpen;
    final sidebar = html.document.querySelector('#sidebar')!;
    if (sidebarOpen) {
      sidebar.classes.add('open');
      sidebar.classes.remove('closed');
    } else {
      sidebar.classes.add('closed');
      sidebar.classes.remove('open');
    }
  }
  
  void _updateActiveNav() {
    final navItems = html.document.querySelectorAll('.nav-item');
    for (int i = 0; i < navItems.length; i++) {
      final item = navItems[i];
      final menuItem = menuItems[i];
      if (menuItem.id == activeSection) {
        item.classes.add('active');
      } else {
        item.classes.remove('active');
      }
    }
  }
  
  void _updateContent() {
    final content = html.document.querySelector('#contentSection')!;
    
    if (activeSection == 'files') {
      // عرض قسم الملفات المبسط
      _renderFilesSection(content);
    } else {
      // عرض محتوى وهمي للأقسام الأخرى
      final title = sectionTitles[activeSection] ?? 'غير محدد';
      content.innerHtml = '''
        <h1>$title</h1>
        <div class="content-placeholder">
          <p>مرحباً بك في $title</p>
          <p>يتم تطوير هذا القسم حالياً...</p>
        </div>
      ''';
    }
  }

  void _renderFilesSection(html.Element content) {
    content.innerHtml = '''
      <div class="files-section">
        <div class="files-header">
          <h2>📂 ملفاتي</h2>
          <button class="create-folder-btn" id="createFolderBtn">
            ➕ إنشاء مجلد جديد
          </button>
        </div>
        
        <div class="folders-grid" id="foldersGrid">
          <div class="empty-state">
            <div class="empty-icon">📂</div>
            <h3>لا توجد مجلدات بعد</h3>
            <p>ابدأ بإنشاء مجلد جديد لتنظيم ملفاتك</p>
            <p><strong>المزايا القادمة:</strong></p>
            <ul style="text-align: right; margin-top: 1rem; color: #6b7280;">
              <li>➕ إنشاء وإدارة المجلدات</li>
              <li>📄 رفع ملفات PDF</li>
              <li>📱 قارئ PDF مدمج</li>
              <li>📝 محرر النوتات المرتبط</li>
              <li>📊 تتبع نسبة التقدم</li>
              <li>✅ نقل للمكتمل تلقائياً</li>
            </ul>
          </div>
        </div>
      </div>
    ''';

    // إضافة مستمع لزر إنشاء المجلد
    Future.delayed(Duration(milliseconds: 100), () {
      final createBtn = html.document.querySelector('#createFolderBtn');
      createBtn?.onClick.listen((event) {
        html.window.alert('قريباً! يتم تطوير ميزة إنشاء المجلدات...');
      });
    });
  }
}

void main() {
  final app = StudyGeniusApp();
  app.init();
}
