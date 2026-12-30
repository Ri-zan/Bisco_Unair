# BISVARA – Hand Prosthetic Controller

\<p align="center">   \<strong>Smart Gesture & Voice-Controlled Prosthetic Hand\</strong>   \<br>   An Android application for controlling a robotic prosthetic hand using voice commands and Bluetooth Low Energy (BLE). \</p>

---

## About The Project

**BISVARA** is a mobile application developed by Ilham to control a robotic prosthetic hand through voice commands and wireless communication.

Built using the Flutter framework, this application integrates speech recognition and Bluetooth Low Energy (BLE) technology to translate spoken instructions into movement commands for an ESP32-based prosthetic hand system.

The application is designed to provide an intuitive control interface for operating individual fingers, either on the left hand, right hand, or both hands simultaneously.

## Features

- **Voice Control:** Operate the prosthetic hand using voice commands.
- **Speech Recognition:** Supports Indonesian and English voice input.
- **Bluetooth Low Energy:** Wireless communication with an ESP32 controller.
- **Dual-Hand Control:** Supports left-hand, right-hand, and simultaneous hand operation.
- **Finger Control:** Individual finger movement commands.
- **Battery Monitoring:** Displays battery information.
- **Interactive Interface:** User-friendly mobile control interface.

## Supported Commands

| Function | Voice Commands               | Description                       |
| -------- | ---------------------------- | --------------------------------- |
| HOLD     | Genggam, Kepal, Grip, Hold   | Close the prosthetic hand         |
| RELEASE  | Buka, Lepas, Open, Release   | Open the prosthetic hand          |
| LEFT     | Kiri 1–5, Left 1–5           | Control left-hand fingers         |
| RIGHT    | Kanan 1–5, Right 1–5         | Control right-hand fingers        |
| BOTH     | Kedua tangan 6–10, Both 6–10 | Control both hands simultaneously |

*Voice recognition depends on microphone permissions and speech recognition service availability.*

## Hardware Requirements

- Android smartphone
- ESP32 development board
- Servo motors
- Prosthetic hand mechanical structure
- BLE communication support

## Software Requirements

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android SDK
- Git (optional)

## How to Download

There are two recommended ways to download the BISVARA application source code.

### Option 1 – Download from GitHub (ZIP)

1. Open the GitHub repository:

   [https://github.com/Ri-zan/Bisco_Unair](https://github.com/Ri-zan/Bisco_Unair)

2. Click the green **Code** button.

3. Select **Download ZIP**.

4. Extract the downloaded ZIP file.

5. Navigate to the following directory:

   `APLIKASI BISVARA by Ilham/hand_prosthetic_controller`

6. Open the project folder using Visual Studio Code or Android Studio.

### Option 2 – Clone Using Git

Open your terminal or Command Prompt and execute:

```bash
git clone https://github.com/Ri-zan/Bisco_Unair.git
```

Navigate to the project directory:

```bash
cd "Bisco_Unair/APLIKASI BISVARA by Ilham/hand_prosthetic_controller"
```

## Installation and Setup

After downloading the source code, follow these steps.

### 1. Install Dependencies

Open the terminal inside the project directory and execute:

```bash
flutter pub get
```

### 2. Check Flutter Configuration

Verify that Flutter is properly installed:

```bash
flutter doctor
```

### 3. Connect Your Android Device

Connect your Android smartphone using USB debugging or launch an Android emulator.

Check available devices:

```bash
flutter devices
```

### 4. Run the Application

Execute:

```bash
flutter run
```

Flutter will build and launch the BISVARA application on your selected device.

## How to Use

Follow these steps to operate the prosthetic hand using BISVARA.

1. Turn on the ESP32-based prosthetic hand controller.
2. Open the BISVARA application on your Android smartphone.
3. Enable Bluetooth on your smartphone.
4. Connect to the ESP32 BLE device.
5. Wait until the connection is established.
6. Activate the voice recognition feature.
7. Speak one of the supported voice commands.
8. The application processes the command and transmits it to the ESP32.
9. The prosthetic hand executes the corresponding movement.

## Bluetooth Configuration

The application communicates with the ESP32 through Bluetooth Low Energy.

| Parameter           | Configuration                          |
| ------------------- | -------------------------------------- |
| Device Name         | `ProstheticESP32`                      |
| Protocol            | Bluetooth Low Energy (BLE)             |
| Service UUID        | `12345678-1234-1234-1234-1234567890AB` |
| Characteristic UUID | `12345678-1234-1234-1234-1234567890AC` |
| Data Format         | Text command with newline termination  |

Make sure the ESP32 firmware uses the same BLE service and characteristic UUIDs as the mobile application.

## Project Structure

```text
hand_prosthetic_controller/
│
├── android/
├── ios/
├── lib/
│   ├── main.dart
│   └── ...
│
├── test/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## Technologies Used

| Technology        | Description                        |
| ----------------- | ---------------------------------- |
| Flutter           | Mobile application framework       |
| Dart              | Programming language               |
| flutter_blue_plus | Bluetooth Low Energy communication |
| speech_to_text    | Speech recognition                 |
| battery_plus      | Battery information                |
| ESP32             | Embedded system controller         |

## Troubleshooting

| Problem                          | Solution                                                         |
| -------------------------------- | ---------------------------------------------------------------- |
| ESP32 cannot be detected         | Ensure ESP32 is powered on and BLE is advertising.               |
| Bluetooth connection fails       | Restart Bluetooth and ESP32, then reconnect.                     |
| Voice recognition does not work  | Check microphone permission and speech recognition availability. |
| Prosthetic hand does not respond | Check BLE connection and ESP32 firmware.                         |
| Flutter dependencies fail        | Run `flutter clean` and `flutter pub get`.                       |
| Application fails to launch      | Check Flutter configuration using `flutter doctor`.              |

## Build APK

To generate an Android APK for direct installation, execute:

```bash
flutter build apk --release
```

The generated APK can be found at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

You can distribute this APK through GitHub Releases so users can install the application without setting up the Flutter development environment.

## Developer Information

| Information  | Details                    |
| ------------ | -------------------------- |
| Application  | BISVARA                    |
| Project      | Hand Prosthetic Controller |
| Developer    | Ilham                      |
| Organization | BI-SCO UNAIR               |
| Institution  | Universitas Airlangga      |
| Framework    | Flutter                    |
| Platform     | Android                    |

## Acknowledgement

BISVARA is part of an initiative to develop assistive technology by integrating biomedical instrumentation, embedded systems, and mobile application development.

**Developed by Ilham – BI-SCO UNAIR**

*Innovating Biomedical Technology for a More Accessible Future.*

---

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Flutter Codelab](https://docs.flutter.dev/get-started/codelab)
- [ESP32 Documentation](https://docs.espressif.com/projects/esp-idf/en/stable/esp32/)
- [GitHub Repository](https://github.com/Ri-zan/Bisco_Unair)
