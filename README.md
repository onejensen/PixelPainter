# Pixel Painter

## Project Overview
Pixel Painter is a Flutter drawing application designed for instant creativity on mobile devices. It provides a simple, accessible canvas for anyone to express their imagination without needing internet access or special styluses.

**Key Features:**
*   **Infinite Creativity**: White canvas ready for your ideas.
*   **Versatile Tools**: Brush, Eraser, Spray, Highlighter, Fill, and geometric shapes (Line, Rectangle, Circle and Triangle).
*   **Customization**: Full color control and adjustable stroke sizes.
*   **Safety net**: 5-step Undo history.
*   **Smart Saving**: Auto-save ensures you never lose your work.
*   **Gallery**: Save your works locally and revisit them anytime.

## Complete Setup Instructions

### Option 1: Install Pre-built APK (Android Recommended)
An APK file `pixel-painter.apk` is included in this repository for quick testing on Android.

1.  **Android Device**:
    *   Transfer `pixel-painter.apk` to your phone.
    *   Tap to install (allow "Unknown Sources" if prompted).
    *   Open "Pixel Painter" from your app drawer.

2.  **Emulator (Nox / BlueStacks)**:
    *   Simply drag and drop `pixel-painter.apk` into the emulator window.
    *   Launch the app.

### Option 2: iOS Setup (iPhone)
*Note: Testing on iOS requires a macOS environment with Xcode installed.*

1.  **Simulator**:
    *   Open `ios/Runner.xcworkspace` in Xcode.
    *   Select a simulator (e.g., iPhone 15) and click the "Run" (Play) button.
    *   *Alternatively*, run `open -a Simulator` and then `flutter run` in the terminal.

2.  **Physical iPhone**:
    *   Connect your iPhone to your Mac.
    *   Open `ios/Runner.xcworkspace` in Xcode.
    *   Select your device and sign the app with your Apple ID (under Signing & Capabilities).
    *   Click "Run".

### Option 3: Run from Source
If you wish to build the project yourself:

1.  Ensure you have Flutter installed (`flutter --version`).
2.  Clone the repository:
    ```bash
    git clone https://gitea.kood.tech/juanjosecollgarcia/pixel-painter
    cd pixel-painter
    ```
3.  Run the following commands:
    ```bash
    flutter pub get
    flutter run
    ```

## Usage Guide

### Drawing
*   **Brush**: Select the brush icon (default) and drag your finger on the canvas.
*   **Shapes**: Select a shape (Line, Rect, Circle) from the toolbar. Drag on the canvas to size it; lift your finger to place it.
*   **Spray**: Select the spray can icon. Drag to create a scattered airbrush effect.
*   **Fill**: Select the paint bucket. Tap any closed area to fill it with the selected color.

### Editing & Navigation
*   **Undo**: Tap the "Undo" arrow to revert the last action (up to 5 steps).
*   **New Canvas**: Tap the "New Note" icon to start a fresh drawing. Unsaved changes are saved automatically.
*   **Save**: Tap the disk icon to save your drawing to the internal gallery.
*   **Clear**: Tap the trash can icon to wipe the canvas white.
*   **Gallery**: Tap the photo library icon to view saved drawings. Tap any image to load it back onto the canvas for editing.
