<div align="center">
  <img src="assets/portrait_formal.webp" width="150" height="150" style="border-radius: 50%; object-fit: cover;">
  <h1>Ali Mohamed — Flutter & Mobile Product Engineer</h1>
  <p>A modular, high-performance, responsive developer portfolio built with Flutter, Clean Architecture principles, BLoC/Cubit, and a custom dual-theme Studio Design System.</p>

  <div>
    <a href="https://www.linkedin.com/in/ali-flutter-dev"><img src="https://img.shields.io/badge/LinkedIn-%230077B5.svg?style=for-the-badge&logo=linkedin&logoColor=white" alt="LinkedIn"></a>
    <a href="https://github.com/AliMoo-space"><img src="https://img.shields.io/badge/GitHub-100000?style=for-the-badge&logo=github&logoColor=white" alt="GitHub"></a>
    <a href="https://wa.me/201551713043"><img src="https://img.shields.io/badge/WhatsApp-25D366?style=for-the-badge&logo=whatsapp&logoColor=white" alt="WhatsApp"></a>
    <a href="https://drive.google.com/drive/folders/1axHapRU2vwj_838B8KlsThV3VgEh1oTa?usp=sharing"><img src="https://img.shields.io/badge/CV-Google_Drive-4285F4?style=for-the-badge&logo=google-drive&logoColor=white" alt="Download CV"></a>
  </div>
</div>

---

## Overview

Personal portfolio application engineered to showcase shipped mobile products (Google Play & App Store), technical architecture skills, and engineering background across Web, Android, iOS, and Desktop.

## Key Features

- **Custom Dual-Theme Studio Design System**: Smoothly animated Dark ("Anodized Graphite") and Light ("Matte Ceramic") themes powered by `ThemeExtension<StudioColors>` and synchronous `SharedPreferences` hydration.
- **Resilient Offline-First Projects Showcase**: Fetches public GitHub repositories via `Dio` enriched with curated showcase metadata, with automatic local fallback if the GitHub API is unreachable or rate-limited.
- **Interactive Case-Study Modal & Gallery**: Structured multi-screen previews, pinch-to-zoom image inspector, engineering highlights, and direct App Store / Google Play / GitHub links.
- **Responsive Across All Breakpoints**: Fluid full-bleed layout verified from `320px` compact mobile to `1920px` desktop using custom `StudioLayout` and `StudioResponsiveGrid`.
- **Hardware-Style Motion & Reduced-Motion Support**: Custom GPU-composited `StudioMotion` primitives (`StudioEntrance`, `StudioScrollReveal`, `StudioCursorSheen`, `StudioPressScale`) honoring system `disableAnimations`.

## Tech Stack

- **Framework**: Flutter 3.x (Dart 3)
- **State Management**: `flutter_bloc` (`ThemeCubit`, `ProjectsCubit` with Dart 3 `sealed` states)
- **Networking**: `dio` behind `ApiConsumer` abstraction
- **Dependency Injection**: `get_it`
- **Persistence**: `shared_preferences` via `LocalStorage`
- **Typography & Icons**: `google_fonts` (`Bricolage Grotesque`, `Plus Jakarta Sans`, `JetBrains Mono`), `font_awesome_flutter`, `gap`, `equatable`, `url_launcher`

## Folder Structure

```text
lib/
├── main.dart
├── core/
│   ├── constants/          # AppAssets, AppConstants, StorageKeys
│   ├── design_system/
│   │   ├── colors/         # AppColors + StudioColors (ThemeExtension)
│   │   ├── motion/         # Modular StudioMotion animations & scroll scope
│   │   ├── spacing/        # AppSpacing & AppRadius tokens
│   │   ├── theme/          # AppTheme & ThemeCubit
│   │   ├── typography/     # AppTextStyles (cached GoogleFonts)
│   │   └── widgets/        # AppCard, AppButton, StudioBadges, StudioResponsiveGrid, AppIcon...
│   ├── di/                 # GetIt service_locator.dart
│   ├── errors/             # AppException hierarchy
│   ├── extensions/         # context.studio & context.isDark
│   ├── network/            # ApiConsumer, DioConsumer, DioFactory, ApiEndpoints
│   ├── storage/            # LocalStorage wrapper
│   └── utils/              # AppEnvironment & openExternalUrl
└── features/
    └── portfolio/
        ├── data/
        │   ├── catalog/    # PortfolioCatalog & CuratedProjectsCatalog
        │   ├── models/     # Immutable models (ProjectModel, Profile, About, Skills)
        │   └── repositories/
        └── presentation/
            ├── cubit/      # ProjectsCubit & sealed ProjectsState
            ├── screens/    # HomePage & PortfolioScrollCoordinator
            ├── sections/   # Modular hero/, projects/, about/, skills/, contact/
            └── widgets/    # Modular intro/, modal/, navbar/
```

## Getting Started

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

## Contact

- **Email**: [ali5553754@gmail.com](mailto:ali5553754@gmail.com)
- **WhatsApp**: [+20 155 171 3043](https://wa.me/201551713043)
- **LinkedIn**: [ali-flutter-dev](https://www.linkedin.com/in/ali-flutter-dev)
