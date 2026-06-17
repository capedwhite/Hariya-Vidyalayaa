# HariyaVidyalayaa - Folder Structure

## Repository Overview
This is a Flutter-based cross-platform application with multi-platform support. The project uses Dart as the primary language with C++, CMake, Swift, and C for platform-specific implementations.

## Language Composition
- **HTML**: 73.5%
- **C++**: 13.1%
- **CMake**: 9.8%
- **Dart**: 1.5%
- **Swift**: 1.3%
- **C**: 0.7%
- **Other**: 0.1%

## Directory Structure

```
HariyaVidyalayaa/
├── .gitignore                          # Git ignore rules
├── .metadata                           # Flutter metadata file
├── README.md                           # Project README
├── analysis_options.yaml               # Dart analysis configuration
├── pubspec.yaml                        # Flutter project dependencies
├── pubspec.lock                        # Locked dependency versions
│
├── .vscode/
│   └── settings.json                   # VS Code configuration
│
├── lib/                                # Main Dart application code
│   ├── main.dart                       # Application entry point
│   ├── app.dart                        # App widget configuration
│   └── core/                           # Core utilities and services
│
├── features/                           # Feature modules (modular architecture)
│   ├── auth/                           # Authentication feature
│   ├── carbon_engine/                  # Carbon engine feature
│   ├── gamification/                   # Gamification feature
│   ├── onboarding/                     # Onboarding feature
│   ├── principal/                      # Principal/Admin feature
│   └── student/                        # Student feature
│
├── android/                            # Android platform-specific code
│   ├── .gitignore
│   ├── app/                            # Android app module
│   ├── build/                          # Android build output
│   ├── gradle/                         # Gradle wrapper
│   ├── build.gradle.kts                # Android Gradle build configuration
│   ├── gradle.properties               # Gradle properties
│   └── settings.gradle.kts             # Android settings configuration
│
├── ios/                                # iOS platform-specific code
│   ├── .gitignore
│   ├── Flutter/                        # Flutter iOS framework
│   ├── Runner/                         # iOS app target
│   ├── RunnerTests/                    # iOS unit tests
│   ├── Runner.xcodeproj/               # Xcode project
│   └── Runner.xcworkspace/             # Xcode workspace
│
├── macos/                              # macOS platform-specific code
│   ├── .gitignore
│   ├── Flutter/                        # Flutter macOS framework
│   ├── Runner/                         # macOS app target
│   ├── RunnerTests/                    # macOS unit tests
│   ├── Runner.xcodeproj/               # Xcode project
│   └── Runner.xcworkspace/             # Xcode workspace
│
├── linux/                              # Linux platform-specific code
│   ├── .gitignore
│   ├── CMakeLists.txt                  # CMake build configuration
│   ├── flutter/                        # Flutter Linux framework
│   └── runner/                         # Linux runner application
│
├── windows/                            # Windows platform-specific code
│   ├── .gitignore
│   ├── CMakeLists.txt                  # CMake build configuration
│   ├── flutter/                        # Flutter Windows framework
│   └── runner/                         # Windows runner application
│
├── web/                                # Web platform-specific code
│   ├── favicon.png                     # Web app favicon
│   ├── index.html                      # Web app entry point HTML
│   ├── manifest.json                   # Web app manifest
│   └── icons/                          # Web app icon assets
│
└── test/                               # Test files
    └── widget_test.dart                # Widget tests
```

## Key Directories Explained

### `/lib` - Main Application Code
Contains the core Dart code for the Flutter application, including the main entry point and app configuration.

### `/features` - Feature Modules
Organized using feature-driven architecture:
- **auth**: Authentication and login functionality
- **carbon_engine**: Carbon footprint tracking/calculation engine
- **gamification**: Game elements and rewards system
- **onboarding**: User onboarding flow
- **principal**: Administrative/principal dashboard
- **student**: Student-specific features

### `/android` - Android Configuration
Platform-specific code and build configuration for Android using Gradle and Kotlin DSL.

### `/ios` - iOS Configuration
Platform-specific code for iOS using Swift and Xcode project structure.

### `/macos` - macOS Configuration
Platform-specific code for macOS desktop application.

### `/linux` - Linux Configuration
Platform-specific code for Linux desktop application using CMake.

### `/windows` - Windows Configuration
Platform-specific code for Windows desktop application using CMake.

### `/web` - Web Configuration
Web-specific assets and HTML configuration for running on the web.

### `/test` - Testing
Contains test files including widget tests for the Flutter application.

## File Types Summary

| File Type | Purpose | Location(s) |
|-----------|---------|------------|
| `.dart` | Dart source files | `lib/`, `features/`, `test/` |
| `.gradle.kts` | Android build config | `android/` |
| `.xcodeproj` | Xcode project files | `ios/`, `macos/` |
| `.CMakeLists.txt` | CMake build config | `linux/`, `windows/` |
| `.html` | HTML templates | `web/` |
| `.yaml` | Configuration files | Root directory |
| `.json` | JSON config files | Root directory, `web/` |
| `.png` | Image assets | `web/icons/` |

---

*Generated for repository: capedwhite/HariyaVidyalayaa*
