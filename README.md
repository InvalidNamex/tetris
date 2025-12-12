# 🎮 NeonTetris

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)

**A stunning, neon-themed Tetris game built with Flutter**

*Experience the classic game with a modern cyberpunk aesthetic*

</div>

---

## ✨ Features

- 🌟 **Neon Visual Theme** - Vibrant glowing blocks with cyberpunk aesthetics
- 🎨 **Glassmorphism UI** - Modern frosted glass panels and controls
- 🏆 **Persistent High Score** - Your best score saved locally
- 📱 **Cross-Platform** - Runs on Android, iOS, Web, and Desktop
- 🎯 **Smooth Controls** - Touch buttons and keyboard support
- 🚀 **Native Splash Screen** - Polished app launch experience

## 🎮 Controls

| Action | Touch | Keyboard |
|--------|-------|----------|
| Move Left | ⬅️ Button | `←` Arrow |
| Move Right | ➡️ Button | `→` Arrow |
| Rotate | 🔄 Button | `↑` Arrow |
| Soft Drop | ⬇️ Button | `↓` Arrow |
| Hard Drop | ⏬ Button | `Space` |

## 📸 Screenshots

<div align="center">
<img src="assets/images/screenshot.png" alt="NeonTetris Gameplay" width="300"/>
</div>

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.10+)
- Android Studio / Xcode (for mobile builds)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/neontetris.git
   cd neontetris
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## 🏗️ Build for Release

### Android
```bash
flutter build apk --release
```
The APK will be at `build/app/outputs/flutter-apk/app-release.apk`

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web
```

## 📁 Project Structure

```
lib/
├── main.dart          # App entry point & theme
├── board.dart         # Game board, UI & logic
├── piece.dart         # Tetromino piece definitions
└── values.dart        # Constants & colors
assets/
└── images/
    ├── background.png # Game background
    └── logo.png       # App icon & splash
```

## 🎨 Customization

### Colors
Modify `lib/values.dart` to customize tetromino colors:
```dart
const tetrominoColors = {
  Tetromino.L: Colors.orange,
  Tetromino.J: Colors.blue,
  // ... customize as needed
};
```

### Theme
Update the neon accent colors in `lib/main.dart`:
```dart
colorScheme: const ColorScheme.dark(
  primary: Colors.cyanAccent,    // Primary neon color
  secondary: Colors.purpleAccent, // Secondary accent
),
```

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Inspired by the classic Tetris® game
- Built with [Flutter](https://flutter.dev/)
- Neon aesthetic inspired by cyberpunk design trends

---

<div align="center">

**Made with 💜 and Flutter**

⭐ Star this repo if you like it!

</div>
