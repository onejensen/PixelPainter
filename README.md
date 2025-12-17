# Pixel Painter

## Project Overview
Pixel Painter is a Flutter drawing application designed for instant creativity on mobile devices. It provides a simple, accessible canvas for anyone to express their imagination without needing internet access or special styluses.

**Key Features:**
*   **Infinite Creativity**: White canvas ready for your ideas.
*   **Versatile Tools**: Brush, Eraser, Spray, Highlighter, Fill, and geometric shapes.
*   **Smart Toolbar**: Tools are organized into foldable groups to keep the interface clean.
*   **Customization**: Full color control and adjustable stroke sizes.
*   **Safety net**: 5-step Undo history.
*   **Smart Saving**: Auto-save ensures you never lose your work.
*   **Gallery Export**: Save your works to the in-app gallery AND your device's photo album ("Pixel Painter" folder).
*   **Portrait Mode**: Optimized for comfortable one-handed use.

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

1.  **Physical iPhone**:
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

### Drawing Tools
The toolbar features grouped buttons to save space. accessible via **Long Press**:

*   **Drawing Group** (First button):
    *   **Tap**: Use the current tool (default: Pencil).
    *   **Long Press**: Open menu to choose **Pencil** (Brush), **Spray** (Particles), or **Highlighter** (Marker).
*   **Eraser**: Dedicated wiper icon to clean up mistakes.
*   **Shapes Group** (Default: Triangle):
    *   **Tap**: Use current shape.
    *   **Long Press**: Choose **Line**, **Rectangle**, **Circle**, or **Triangle**.
*   **Fill**: Paint bucket to fill areas with color.

### Editing & Navigation
*   **Undo**: Tap the "Undo" arrow to revert the last action (up to 5 steps).
*   **New Canvas**: Tap the "New Note" icon to start a fresh drawing.
*   **Save**: Tap the disk icon to save your drawing to:
    1.  The in-app Gallery.
    2.  Your device's **Photo Gallery** (in the "Pixel Painter" album).
*   **Clear**: Tap the trash can icon to wipe the canvas.
*   **Gallery**: Tap the photo library icon to view saved drawings.
    *   Tap the image or the **EDIT** button to reopen a drawing.

