# StudyGenius Project Documentation

## Overview

StudyGenius is a comprehensive learning management dashboard application built with Dart for web. The application provides an organized workspace for students with multiple learning tools and features, all accessible through an intuitive Arabic-language interface.

## User Preferences

Preferred communication style: Simple, everyday language.
Language: Arabic interface for better user experience

## Recent Changes

- August 29, 2025: Migrated StudyGenius from React to Dart
- Implemented Dart-based frontend with native DOM manipulation using dart:html
- Maintained complete sidebar navigation with all requested sections
- Configured responsive design with RTL (Right-to-Left) support for Arabic text
- Used Dart compile to JavaScript for web deployment
- Created basic file management infrastructure with models and storage framework
- Implemented My Files section with preview of upcoming features
- Added comprehensive CSS styling for file management components
- Fixed compilation issues and successfully deployed working application

## System Architecture

### Frontend Architecture
- **Framework**: Dart for Web with native DOM manipulation
- **Styling**: Custom CSS with RTL support
- **State Management**: Dart class-based state management
- **Component Structure**: Single-page application with sidebar navigation
- **Port Configuration**: Runs on port 5000 with host 0.0.0.0 for Replit compatibility
- **Build Process**: Dart compile to JavaScript for web deployment

### Application Features
- **Dashboard**: Main control panel (لوحة التحكم الرئيسية)
- **File Management**: My Files section (ملفاتي) 📂
- **Notes**: Note-taking section (النوتات) 📝
- **AI Assistant**: Gemini integration (🤖)
- **Audio Files**: Audio content management (الملفات الصوتية) 🎧
- **Quizzes**: Quiz and testing section (كويز) ❓
- **Flash Cards**: Educational cards (فلاش كارت) 🃏
- **Completed Tasks**: Finished items tracking (المكتمل) ✅
- **Important Items**: Priority content (المهم) ⭐

### Technical Implementation
- Responsive sidebar with toggle functionality  
- Active section highlighting with dynamic DOM updates
- Arabic text support with RTL layout
- Mobile-responsive design with collapsible sidebar
- Clean, modern UI with blue color scheme
- Event-driven interactions using Dart onClick listeners

## External Dependencies

### Development Tools
- Dart SDK: Core language and compilation tools
- webdev: Dart web development tools (for development)
- http-server: Node.js static file server for production serving

### Deployment & Infrastructure
- Hosted on Replit with automatic workflow management
- Development server configured for 0.0.0.0:5000
- Static file serving via Node.js http-server
- Dart to JavaScript compilation for browser compatibility

---

*Last updated: August 29, 2025*