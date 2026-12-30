
import 'dart:async';
import 'dart:convert';
import 'about_us_page.dart';
import 'faq_page.dart';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:battery_plus/battery_plus.dart';

void main() {
  runApp(const ProstheticApp());
}

// UUID harus sama dengan UUID service dan characteristic ESP32.
const String serviceUuid = '12345678-1234-1234-1234-1234567890AB';
const String characteristicUuid =
    '12345678-1234-1234-1234-1234567890AC';
const String flexStatusUuid = '12345678-1234-1234-1234-1234567890AD';

// Tiga sumber kendali: VR3 fisik, Flutter App, dan Flex Sensor.
// STANDBY adalah mode aman, bukan sumber kendali.
// FLEX dipilih untuk persiapan; hanya FLEX_START mengizinkan aktuasi.
enum RobotMode { standby, vr3, app, flex }

String modeBleCommand(RobotMode mode) {
  switch (mode) {
    case RobotMode.standby:
      return 'MODE_STANDBY';
    case RobotMode.vr3:
      return 'MODE_VR3';
    case RobotMode.app:
      return 'MODE_APP';
    case RobotMode.flex:
      return 'MODE_FLEX_PREPARE';
  }
}

class ProstheticApp extends StatelessWidget {
  const ProstheticApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hand Prosthetic Controller',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 159, 44, 9),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      ),

      // PENTING: Halaman pertama aplikasi adalah OpeningPage.
      home: const OpeningPage(),
    );
  }
}



//
// OPENING SCREEN
//

class OpeningPage extends StatefulWidget {
  const OpeningPage({super.key});

  @override
  State<OpeningPage> createState() => _OpeningPageState();
}

class _OpeningPageState extends State<OpeningPage> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    // Otomatis masuk ke Controller Page setelah 5 detik.
    _navigationTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ControllerPage(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 34, 53, 114),
              Color(0xFF263D78),
              Color(0xFF007F89),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // HEADER
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.biotech_outlined,
                              color: Colors.white,
                              size: 25,
                            ),
                            const SizedBox(width: 9),
                            const Expanded(
                              child: Text(
                                'Biomedical Instrumentation\nStudy Community',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // MAIN CONTENT
                        Column(
                          children: [
                            const SizedBox(height: 35),

                            // ICON
                            Container(
                              width: 190,
                              height: 190,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.10),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  width: 1.5,
                                ),
                              ),
                              child: Container(
                                margin: const EdgeInsets.all(17),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.back_hand_rounded,
                                  size: 105,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                            const SizedBox(height: 38),

                            const Text(
                              'BISCO PROSTHETIC',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 35,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 5,
                              ),
                            ),

                            const Text(
                              'HAND',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color.fromARGB(255, 185, 144, 144),
                                fontSize: 47,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 8,
                              ),
                            ),

                            const SizedBox(height: 15),

                            Container(
                              width: 65,
                              height: 4,
                              decoration: BoxDecoration(
                                color: const Color(0xFF10BFC6),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),

                            const SizedBox(height: 22),

                            const Text(
                              'SMART GESTURE & VOICE-CONTROLLED\nPROSTHETIC SYSTEM',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                height: 1.8,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            const SizedBox(height: 35),

                            // INDIKATOR LOADING
                            const CircularProgressIndicator(
                              color: Color(0xFF10BFC6),
                              strokeWidth: 3,
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'INITIALIZING SYSTEM...',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                letterSpacing: 2,
                              ),
                            ),

                            const SizedBox(height: 15),
                          ],
                        ),

                        // FOOTER
                        const Column(
                          children: [
                            SizedBox(height: 35),
                            Text(
                              'BISCO PROJECT',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 10,
                                letterSpacing: 1.5,
                              ),
                            ),
                            SizedBox(height: 7),
                            Text(
                              'VOICE CONTROL USE BLE CONNECTIVITY',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 9,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// CONTROLLER PAGE

class ControllerPage extends StatefulWidget {
  const ControllerPage({super.key});

  @override
  State<ControllerPage> createState() => _ControllerPageState();
}

class _ControllerPageState extends State<ControllerPage>
    with SingleTickerProviderStateMixin {

  final stt.SpeechToText _speech = stt.SpeechToText();
  
  final Battery _battery = Battery();

  int _batteryLevel = 0;

  Timer? _batteryTimer;

  void _showSettings() {
  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF20243A),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(24),
      ),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SETTINGS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),

              ListTile(
                leading: const Icon(
                  Icons.bluetooth,
                  color: Colors.cyanAccent,
                ),
                title: const Text(
                  'Bluetooth Connection',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  _isConnected ? 'Connected to ESP32' : 'Disconnected',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),

              ListTile(
                leading: const Icon(
                  Icons.battery_full,
                  color: Colors.greenAccent,
                ),
                title: const Text(
                  'Phone Battery',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  '$_batteryLevel%',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),

              ListTile(
                leading: const Icon(
                  Icons.mic,
                  color: Colors.purpleAccent,
                ),
                title: const Text(
                  'Speech Language',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  _language == 'id_ID'
                      ? 'Bahasa Indonesia'
                      : 'English (US)',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),

              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('TUTUP'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// ============================================================
// NAVIGASI ABOUT US DAN FAQ
// ============================================================

void _openAboutUs() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AboutUsPage(),
    ),
  );
}

void _openFAQ() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const FaqPage(),
    ),
  );
}

  // Animasi pulse tangan
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // UPDATE AING
    Future<void> _getBatteryLevel() async {
      try {
        final level = await _battery.batteryLevel;

        if (!mounted) return;

        setState(() {
          _batteryLevel = level;
        });
      } catch (e) {
        debugPrint('Gagal membaca baterai HP: $e');
      }
    }
  
  StreamSubscription<BatteryState>? _batterySubscription;
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;

  BluetoothDevice? _device;
  BluetoothCharacteristic? _characteristic;
  BluetoothCharacteristic? _flexStatusCharacteristic;
  Timer? _flexStatusTimer;
  bool _flexStatusReading = false;
  bool _flexStartSent = false;
  int _flexStatusEpoch = 0;
  String _flexGatewayStatus = 'UNKNOWN';

  bool _speechAvailable = false;
  bool _isListening = false;
  bool _isScanning = false;
  bool _isConnected = false;
  bool _isSending = false;
  bool _isChangingMode = false;

  // Startup STANDBY. Status UI mencatat perintah terakhir yang sukses
  // di-write ke BLE. Status FLEX dibaca terpisah dari Gateway (bukan ACK Slave).
  RobotMode _robotMode = RobotMode.standby;
  bool _modeCommandSent = false;

  // Kontrol smartphone (tombol dan mic HP) hanya aktif di MODE_APP.
  // MODE_VR3 memakai mic fisik; MODE_FLEX memakai dua sarung tangan.
  bool get _controlsEnabled =>
      _robotMode == RobotMode.app &&
      _modeCommandSent &&
      _isConnected &&
      _characteristic != null &&
      !_isChangingMode;

  // Mengantrikan satu BLE write di belakang write sebelumnya agar
  // MODE_STANDBY tidak mendahului pose yang masih dikirim.
  Future<void>? _ongoingWrite;

  String _language = 'id_ID';
  String _transcript = '';
  String _recognizedCommand = 'Belum ada perintah';
  String _status = 'STANDBY. Hubungkan ESP32 Gateway lalu pilih mode.';
  String _lastPayload = '-';

  List<ScanResult> _scanResults = [];

@override
void initState() {
  super.initState();

  // Inisialisasi animasi pulse tangan
  _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  _pulseAnimation = Tween<double>(
    begin: 1.0,
    end: 1.18,
  ).animate(
    CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ),
  );

  // Membaca baterai HP
  _getBatteryLevel();

  // Listener perubahan status baterai
  _batterySubscription =
      _battery.onBatteryStateChanged.listen((state) {
    _getBatteryLevel();
  });

  // Memperbarui baterai setiap 30 detik
  _batteryTimer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => _getBatteryLevel(),
  );

  // Status Gateway khusus FLEX; tidak mengklaim posisi fisik servo.
  _flexStatusTimer = Timer.periodic(const Duration(milliseconds: 500),
      (_) => unawaited(_readFlexStatus()));

  // Inisialisasi Speech Recognition
  _initializeSpeech();

  // Listener hasil scanning BLE
  _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
    if (!mounted) return;

    setState(() {
      _scanResults = results;
    });
  });
}

 

Future<void> _initializeSpeech() async {
  try {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (!mounted) return;

        debugPrint('Speech status: $status');

        setState(() {
          if (status == 'listening') {
            _isListening = true;
            _status = 'Mendengarkan perintah...';
          } else if (status == 'done' ||
                     status == 'notListening') {
            _isListening = false;
          }
        });
      },

      onError: (error) {
        if (!mounted) return;

        debugPrint(
          'Speech error: ${error.errorMsg}, '
          'permanent: ${error.permanent}',
        );

        setState(() {
          _isListening = false;
          _status = 'Speech error: ${error.errorMsg}';
        });
      },
    );

    if (!mounted) return;

    setState(() {
      _speechAvailable = available;
      _isListening = false;

      _status = available
          ? 'Pengenalan suara siap'
          : 'Speech recognition tidak tersedia';
    });

    debugPrint('Speech available: $available');

  } catch (e) {
    if (!mounted) return;

    setState(() {
      _speechAvailable = false;
      _isListening = false;
      _status = 'Gagal menyiapkan microphone: $e';
    });

    debugPrint('Speech initialization exception: $e');
  }
}


Future<void> _toggleMicrophone() async {
  if (!_controlsEnabled) {
    if (!mounted) return;
    setState(() => _status =
        'Pilih MODE_APP dan hubungkan ESP32 untuk memakai mikrofon HP');
    return;
  }
  if (!_speechAvailable) {
    await _initializeSpeech();

    if (!_speechAvailable) {
      if (!mounted) return;

      setState(() {
        _status = 'Speech recognition tidak tersedia';
      });

      return;
    }
  }

  // Menghentikan sesi jika mikrofon sedang aktif.
  if (_speech.isListening) {
    await _speech.stop();

    if (!mounted) return;

    setState(() {
      _isListening = false;
      _status = 'Mendengarkan dihentikan';
    });

    return;
  }

  if (!mounted) return;

  setState(() {
    _transcript = '';
    _recognizedCommand = 'Menunggu perintah...';
    _status = 'Mempersiapkan microphone...';
    _isListening = true;
  });

  try {
    await _speech.listen(
      localeId: _language,

      // Durasi maksimal sesi pengenalan suara.
      listenFor: const Duration(seconds: 8),
      pauseFor: const Duration(seconds: 3),

      // Mode pengenalan untuk ucapan berkelanjutan.
      listenMode: stt.ListenMode.dictation,

      partialResults: true,
      cancelOnError: false,

      onResult: (result) {
        if (!mounted) return;

        setState(() {
          _transcript = result.recognizedWords;
        });

        debugPrint(
          'Speech transcript: ${result.recognizedWords}'
        );

        // Hanya memproses hasil final.
        if (result.finalResult &&
            _controlsEnabled &&
            result.recognizedWords.trim().isNotEmpty) {

          _processVoiceCommand(result.recognizedWords);
        }
      },
    );

    // Jangan langsung memeriksa _speech.isListening di sini.
    // Status listening akan diperbarui melalui onStatus.

  } catch (e) {
    if (!mounted) return;

    setState(() {
      _isListening = false;
      _status = 'Gagal memulai microphone: $e';
    });

    debugPrint('Listen exception: $e');
  }
}

  // ============================================================
  // NLP COMMAND PARSER
  //
  // HOLD       = Genggam kedua tangan
  // RELEASE    = Lepas kedua tangan
  // LEFT_1-5   = Pose 1-5 tangan kiri
  // RIGHT_1-5  = Pose 1-5 tangan kanan
  // BOTH_6-10  = Pose 6-10 kedua tangan
  // ============================================================

  String? _parseCommand(String input) {
    final text = input
        .toLowerCase()
        .replaceAll(
          RegExp(r'[^\p{L}\p{N}\s]', unicode: true),
          ' ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (text.isEmpty) return null;

    bool containsWord(List<String> words) {
      return words.any((word) {
        return RegExp(
          '(^|\\s)${RegExp.escape(word)}(\\s|\$)',
        ).hasMatch(text);
      });
    }

    // Perintah genggam.
    if (containsWord([
      'genggam',
      'kepal',
      'hold',
      'grip',
      'close',
    ])) {
      return 'HOLD';
    }

    // Perintah lepas.
    if (containsWord([
      'lepas',
      'buka',
      'release',
      'open',
      'off',
    ]) ||
        RegExp(r'\bget\s+off\b').hasMatch(text)) {
      return 'RELEASE';
    }

    // Pemetaan angka Bahasa Indonesia dan Inggris.
    const numberWords = <String, int>{
      'satu': 1,
      'one': 1,
      'dua': 2,
      'two': 2,
      'tiga': 3,
      'three': 3,
      'empat': 4,
      'four': 4,
      'lima': 5,
      'five': 5,
      'enam': 6,
      'six': 6,
      'tujuh': 7,
      'seven': 7,
      'delapan': 8,
      'eight': 8,
      'sembilan': 9,
      'nine': 9,
      'sepuluh': 10,
      'ten': 10,
    };

    int? number;

    for (final entry in numberWords.entries) {
      if (containsWord([entry.key])) {
        number = entry.value;
        break;
      }
    }

    // Mendukung ucapan angka numerik, misalnya "1" atau "10".
    if (number == null) {
      final match = RegExp(r'(?<!\d)(10|[1-9])(?!\d)')
          .firstMatch(text);

      if (match != null) {
        number = int.tryParse(match.group(1)!);
      }
    }

    if (number == null) return null;

    final isLeft = containsWord(['kiri', 'left']);
    final isRight = containsWord(['kanan', 'right']);

    // Pose 1-5 harus menentukan tangan.
    if (number >= 1 && number <= 5) {
      if (isLeft && !isRight) {
        return 'LEFT_$number';
      }

      if (isRight && !isLeft) {
        return 'RIGHT_$number';
      }

      // Jika tidak menyebutkan tangan, perintah ditolak.
      return null;
    }

    // Pose 6-10 dilakukan oleh kedua tangan.
    if (number >= 6 && number <= 10) {
      if (isLeft || isRight) {
        return null;
      }

      return 'BOTH_$number';
    }

    return null;
  }

  Future<void> _processVoiceCommand(String words) async {
    if (!_controlsEnabled) return;
    final command = _parseCommand(words);

    if (!mounted) return;

    if (command == null) {
      setState(() {
        _recognizedCommand = 'Perintah tidak dikenali';
        _status =
            'Gunakan angka 1–5 dengan tangan kiri/kanan, '
            'atau angka 6–10 untuk kedua tangan.';
      });
      return;
    }

    setState(() {
      _recognizedCommand = _commandLabel(command);
      _status = 'Perintah dikenali: ${_commandLabel(command)}';
    });

    await _sendCommand(command);
  }

  // ============================================================
  // COMMAND LABEL
  // ============================================================

  String _commandLabel(String command) {
    if (command == 'HOLD') {
      return 'GENGGAM KEDUA TANGAN';
    }

    if (command == 'RELEASE') {
      return 'LEPAS KEDUA TANGAN';
    }

    if (command.startsWith('LEFT_')) {
      final number = command.replaceAll('LEFT_', '');
      return 'POSE $number - TANGAN KIRI';
    }

    if (command.startsWith('RIGHT_')) {
      final number = command.replaceAll('RIGHT_', '');
      return 'POSE $number - TANGAN KANAN';
    }

    if (command.startsWith('BOTH_')) {
      final number = command.replaceAll('BOTH_', '');
      return 'POSE $number - KEDUA TANGAN';
    }

    return 'Perintah tidak dikenali';
  }

  Future<void> _scanDevices() async {
    try {
      setState(() {
        _isScanning = true;
        _scanResults = [];
        _status = 'Mencari perangkat BLE...';
      });

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 8),
      );

      await Future.delayed(const Duration(seconds: 8));

      if (!mounted) return;

      setState(() {
        _isScanning = false;
        _status = _scanResults.isEmpty
            ? 'Tidak ada perangkat BLE ditemukan'
            : 'Pilih perangkat ESP32';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isScanning = false;
        _status = 'Gagal scan BLE: $e';
      });
    }
  }

  Future<void> _connectDevice(BluetoothDevice device) async {
    try {
      setState(() {
        _status = 'Menghubungkan ke ${device.platformName}...';
      });

      await FlutterBluePlus.stopScan();

      await device.connect(
        license: License.free,
        timeout: const Duration(seconds: 15),
      );

      _connectionSubscription?.cancel();
      _connectionSubscription = device.connectionState.listen((state) {
        if (!mounted) return;

        setState(() {
          _isConnected =
              state == BluetoothConnectionState.connected;

          if (!_isConnected) {
            // Mode Gateway belum tentu STANDBY jika BLE putus saat VR3.
            // Kunci seluruh perintah aplikasi sampai reconnect dan sinkronisasi.
            _characteristic = null;
            _flexStatusCharacteristic = null;
            _flexStatusEpoch++;
            _flexGatewayStatus = 'UNKNOWN';
            _flexStartSent = false;
            _robotMode = RobotMode.standby;
            _modeCommandSent = false;
            _isListening = false;
            _status = 'BLE terputus. Kontrol HP terkunci; mode Gateway belum terverifikasi.';
          }
        });
        if (state != BluetoothConnectionState.connected) {
          unawaited(_speech.stop());
        }
      });

      final services = await device.discoverServices();

      BluetoothCharacteristic? foundCharacteristic;
      BluetoothCharacteristic? foundFlexStatus;

      for (final service in services) {
        if (service.uuid.toString().toLowerCase() !=
            serviceUuid.toLowerCase()) {
          continue;
        }

        for (final characteristic in service.characteristics) {
          if (characteristic.uuid.toString().toLowerCase() ==
              characteristicUuid.toLowerCase()) {
            foundCharacteristic = characteristic;
          } else if (characteristic.uuid.toString().toLowerCase() ==
                  flexStatusUuid.toLowerCase() && characteristic.properties.read) {
            foundFlexStatus = characteristic;
          }
        }
      }

      if (foundCharacteristic == null) {
        throw Exception(
          'Characteristic tidak ditemukan. Periksa UUID ESP32.',
        );
      }

      if (!foundCharacteristic.properties.write &&
          !foundCharacteristic.properties.writeWithoutResponse) {
        throw Exception('Characteristic tidak mendukung write.');
      }

      if (!mounted) return;

      setState(() {
        _device = device;
        _characteristic = foundCharacteristic;
        _flexStatusCharacteristic = foundFlexStatus;
        _flexStatusEpoch++;
        _flexGatewayStatus = 'UNKNOWN';
        _flexStartSent = false;
        _isConnected = true;
        _robotMode = RobotMode.standby;
        _modeCommandSent = false;
        _isChangingMode = true;
        _status = 'BLE terhubung. Menyinkronkan MODE_STANDBY...';
      });

      // Penting: firmware v2 menolak RELEASE jika bukan MODE_APP.
      // Selalu kirim MODE_STANDBY saat koneksi/reconnect agar kedua tangan
      // diperintahkan RELEASE lalu torque-off oleh kedua Waveshare.
      final synced = await _writeBle('MODE_STANDBY');
      if (!mounted) return;
      setState(() {
        _modeCommandSent = synced;
        _isChangingMode = false;
        if (!synced) {
          _status = 'Gagal mengirim MODE_STANDBY. Coba tombol STANDBY lagi.';
        }
      });
    } catch (e) {
      try {
        await device.disconnect();
      } catch (_) {}

      if (!mounted) return;

      setState(() {
        _device = null;
        _characteristic = null;
        _flexStatusCharacteristic = null;
        _flexStatusEpoch++;
        _flexGatewayStatus = 'UNKNOWN';
        _flexStartSent = false;
        _isConnected = false;
        _robotMode = RobotMode.standby;
        _modeCommandSent = false;
        _isChangingMode = false;
        _status = 'Koneksi gagal: $e';
      });
    }
  }

  Future<void> _disconnectDevice() async {
    if (_isConnected && _characteristic != null) {
      // Disconnect secara sengaja: minta posisi aman terlebih dahulu.
      setState(() => _isChangingMode = true);
      try {
        if (_speech.isListening) await _speech.stop();
        await _writeBle('MODE_STANDBY');
      } catch (_) {
        // Tetap boleh disconnect jika BLE gagal; status fisik tidak dijamin.
      }
    }

    try {
      await _device?.disconnect();
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _device = null;
      _characteristic = null;
      _flexStatusCharacteristic = null;
      _flexStatusEpoch++;
      _flexGatewayStatus = 'UNKNOWN';
      _flexStartSent = false;
      _isConnected = false;
      _robotMode = RobotMode.standby;
      _modeCommandSent = false;
      _isChangingMode = false;
      _status = 'BLE putus. Kontrol aplikasi terkunci; cek posisi fisik tangan.';
    });
  }

  void _showBluetoothStatus() {
  showDialog(
    context: context,
    builder: (dialogContext) {
      final deviceName = _device?.platformName.isNotEmpty == true
          ? _device!.platformName
          : _device?.remoteId.toString() ?? 'Belum ada perangkat';

      return AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.bluetooth, color: Color(0xFF3445A0)),
            SizedBox(width: 10),
            Text('Bluetooth Status'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isConnected ? 'CONNECTED' : 'DISCONNECTED',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _isConnected ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 8),
            Text('Perangkat: $deviceName'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('TUTUP'),
          ),
        ],
      );
    },
  );
}

  // ============================================================
  // MODE SELECTOR: STANDBY / VR3 / APP / FLEX (3 sumber input)
  // ============================================================
  Future<void> _changeRobotMode(RobotMode? next, {bool force = false}) async {
    if (next == null || _isChangingMode) return;
    if (!force && next == _robotMode && _modeCommandSent) return;
    if (next == RobotMode.flex && _flexStatusCharacteristic == null) {
      if (mounted) setState(() => _status =
          'FLEX memerlukan Gateway V1.2 MANUAL START. Update firmware dan sambungkan ulang.');
      return;
    }
    if (!_isConnected || _characteristic == null) {
      if (mounted) {
        setState(() => _status = 'Hubungkan ProstheticESP32 terlebih dahulu.');
      }
      return;
    }

    setState(() {
      _isChangingMode = true;
      _modeCommandSent = false;
      _flexStatusEpoch++;
      _flexGatewayStatus = 'UNKNOWN';
      _flexStartSent = false;
      // Bila menuju standby, kunci gerakan lokal seketika sebelum BLE write.
      if (next == RobotMode.standby) _robotMode = RobotMode.standby;
      _status = 'Mengirim ${modeBleCommand(next)} ke Gateway...';
    });

    try {
      // Jika meninggalkan MODE_APP, hentikan mikrofon HP agar hasil STT
      // tidak mengirim pose setelah kontrol berpindah ke VR3 atau STANDBY.
      if (_speech.isListening) {
        await _speech.stop();
        if (!mounted) return;
        setState(() => _isListening = false);
      }

      final sent = await _writeBle(modeBleCommand(next));
      if (!mounted) return;
      setState(() {
        if (sent && _isConnected) {
          _robotMode = next;
          _modeCommandSent = true;
          if (next == RobotMode.standby) {
            _recognizedCommand = 'STANDBY: RELEASE lalu TORQUE OFF';
          } else if (next == RobotMode.flex) {
            _recognizedCommand = 'FLEX: PERSIAPAN SARUNG TANGAN';
          }
          // Write BLE sukses != ESP-NOW diterima != posisi servo tercapai.
          _status = next == RobotMode.flex
              ? 'Persiapan FLEX diminta. Tunggu status Gateway, pakai sarung tangan, lalu tekan START FLEX.'
              : '${modeBleCommand(next)} terkirim. Belum ada ACK Gateway/servo.';
        } else {
          // Failsafe UI: jangan mengaktifkan tombol pose atas dasar asumsi.
          _robotMode = RobotMode.standby;
          _modeCommandSent = false;
          _status = 'Mode gagal dikirim. Kontrol HP dikunci; mode fisik belum pasti.';
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _robotMode = RobotMode.standby;
          _modeCommandSent = false;
          _status = 'Kesalahan memilih mode: $e';
        });
      }
    } finally {
      if (mounted) setState(() => _isChangingMode = false);
    }
  }

  // Baca status Gateway V1.2. Abaikan hasil dari sesi/mode sebelumnya.
  Future<void> _readFlexStatus() async {
    final characteristic = _flexStatusCharacteristic;
    if (!mounted || !_isConnected || _robotMode != RobotMode.flex ||
        characteristic == null || _flexStatusReading || _isChangingMode ||
        _isSending || _ongoingWrite != null) return;
    final epoch = _flexStatusEpoch;
    _flexStatusReading = true;
    try {
      final value = await characteristic.read();
      if (!mounted || epoch != _flexStatusEpoch || !_isConnected ||
          _robotMode != RobotMode.flex) return;
      final state = utf8.decode(value).trim();
      if (_flexGatewayStatus != state) {
        setState(() => _flexGatewayStatus = state);
      }
    } catch (_) {
      if (mounted && epoch == _flexStatusEpoch) {
        setState(() => _flexGatewayStatus = 'UNKNOWN');
      }
    } finally {
      _flexStatusReading = false;
    }
  }

  Future<void> _flexAction({required bool start}) async {
    if (!_isConnected || _robotMode != RobotMode.flex || !_modeCommandSent ||
        _isChangingMode || _isSending) return;
    if (start && (_flexStartSent || _flexGatewayStatus != 'FLEX_READY')) return;
    setState(() {
      _isChangingMode = true;
      _flexStatusEpoch++;
      _flexGatewayStatus = 'UNKNOWN';
    });
    try {
      final sent = await _writeBle(start ? 'FLEX_START' : 'FLEX_STOP');
      if (!mounted || !_isConnected || _robotMode != RobotMode.flex) return;
      setState(() {
        if (sent) _flexStartSent = start;
        _recognizedCommand = start ? 'FLEX: START DIMINTA' : 'FLEX: PERSIAPAN ULANG';
        _status = sent
            ? (start ? 'START terkirim. Menunggu validasi Gateway.'
                : 'STOP terkirim. Gateway diminta RELEASE dan kembali ke persiapan.')
            : 'Perintah FLEX gagal. Cek koneksi; posisi servo belum diketahui.';
      });
    } finally {
      if (mounted) setState(() => _isChangingMode = false);
      unawaited(_readFlexStatus());
    }
  }

  String get _flexStatusLabel => switch (_flexGatewayStatus) {
    'FLEX_PREPARING' => 'Persiapan — menunggu interval RELEASE.',
    'FLEX_READY' => _flexStartSent ? 'START dikirim; menunggu Gateway.' : 'Siap persiapan — pakai sarung tangan, lalu tekan START.',
    'FLEX_WAIT' => 'START diterima — menunggu data dan komunikasi.',
    'FLEX_ACTIVE' => 'FLEX aktif di Gateway. Status gerak servo belum dikonfirmasi.',
    'FLEX_TIMEOUT' => 'START timeout — cek koneksi Master kiri; siapkan ulang.',
    'FLEX_FAULT' => 'Gangguan komunikasi — siapkan ulang FLEX.',
    'STANDBY' => 'Gateway STANDBY — siapkan ulang FLEX jika belum siap.',
    _ => 'Status Gateway belum terverifikasi. Jangan mulai gerakan.',
  };

  // BLE GATT write: urutkan write, dan gunakan UUID yang telah ada.
  // Semua perintah ditransmisikan dalam format teks UTF-8 + newline.
  Future<bool> _writeBle(String command) async {
    if (!_isConnected || _characteristic == null) {
      if (mounted) {
        setState(() {
          _status = 'ESP32 belum terhubung: $command tidak terkirim';
          _lastPayload = '$command (gagal: disconnected)';
        });
      }
      return false;
    }

    // Tunggulah write sebelumnya; perintah selector selalu mendapat giliran
    // sesudah pose yang mungkin sudah terlanjur dikirim sebelum mode berubah.
    final previous = _ongoingWrite;
    if (previous != null) {
      try {
        await previous;
      } catch (_) {}
    }
    if (!mounted || !_isConnected || _characteristic == null) return false;

    final characteristic = _characteristic!;
    Future<void>? thisWrite;
    if (mounted) setState(() => _isSending = true);
    try {
      thisWrite = characteristic.write(
        utf8.encode('$command\n'),
        withoutResponse: !characteristic.properties.write,
      );
      _ongoingWrite = thisWrite;
      await thisWrite;

      if (!mounted) return false;
      setState(() {
        _lastPayload = command;
        _status = '$command terkirim via BLE (belum ada ACK Gateway/servo).';
      });
      return true;
    } catch (e) {
      if (mounted) {
        setState(() {
          _lastPayload = '$command (gagal)';
          _status = 'BLE gagal mengirim $command: $e';
        });
      }
      return false;
    } finally {
      if (identical(_ongoingWrite, thisWrite)) _ongoingWrite = null;
      if (mounted) setState(() => _isSending = false);
    }
  }

  // HOLD/RELEASE/RIGHT_n/LEFT_n/BOTH_n hanya dikirim dalam MODE_APP.
  Future<bool> _sendCommand(String command) async {
    if (!_controlsEnabled || _isSending) {
      if (mounted) {
        setState(() => _status =
            'Gerakan $command ditolak aplikasi: pilih MODE_APP dahulu.');
      }
      return false;
    }
    return _writeBle(command);
  }

  Widget _modeSelectorCard() {
    final modeText = switch (_robotMode) {
      RobotMode.standby => 'STANDBY',
      RobotMode.vr3 => 'VR3.',
      RobotMode.app => 'APP.',
      RobotMode.flex => 'FLEX SENSOR — MANUAL START',
    };
    final modeIcon = _robotMode == RobotMode.standby
        ? Icons.lock_outline
        : _robotMode == RobotMode.vr3
            ? Icons.mic_rounded
            : _robotMode == RobotMode.app
                ? Icons.smartphone_rounded
                : Icons.back_hand_rounded;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.tune_rounded, color: Color(0xFF3445A0)),
                SizedBox(width: 10),
                Text('GANTI MODE',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 5),
            const Text(
              'Pilih satu sumber kendali: VR3, Flutter App, atau Flex Sensor. Default saat boot adalah STANDBY.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<RobotMode>(
              key: ValueKey('bisco_mode_${_robotMode.name}'),
              initialValue: _robotMode,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Mode operasi',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: RobotMode.standby,
                  child: Text('STANDBY — Release'),
                ),
                DropdownMenuItem(
                  value: RobotMode.vr3,
                  child: Text('VR3 — Mikrofon Fisik'),
                ),
                DropdownMenuItem(
                  value: RobotMode.app,
                  child: Text('APP — Kontrol Smartphone'),
                ),
                DropdownMenuItem(
                  value: RobotMode.flex,
                  child: Text('FLEX — Sarung Tangan Kanan + Kiri'),
                ),
              ],
              onChanged: (_isChangingMode || !_isConnected)
                  ? null
                  : (value) => _changeRobotMode(value),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(modeIcon, color: const Color(0xFF3445A0)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(modeText, style: const TextStyle(fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              !_isConnected
                  ? 'BLE belum terhubung. Mode pada perangkat belum terverifikasi.'
                  : _robotMode == RobotMode.flex
                      ? _flexStatusLabel
                  : _modeCommandSent
                      ? 'Perintah selector terkirim; menunggu versi firmware dengan ACK.'
                      : 'Mode belum tersinkron. Kirim mode melalui selector.',
              style: TextStyle(
                fontSize: 12,
                color: _modeCommandSent ? Colors.teal.shade700 : Colors.orange.shade800,
              ),
            ),
            if (_robotMode == RobotMode.flex) ...[
              const SizedBox(height: 10),
              const Text('Kenakan kedua sarung tangan dan luruskan jari sebelum START. '
                  'Pemilihan FLEX saja tidak mengaktifkan kendali servo.',
                  style: TextStyle(fontSize: 12)),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: (_isConnected && !_isChangingMode && !_isSending &&
                          _modeCommandSent && !_flexStartSent &&
                          _flexGatewayStatus == 'FLEX_READY')
                      ? () => _flexAction(start: true) : null,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('START FLEX'),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF087F5B)),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: (_isConnected && !_isChangingMode && !_isSending)
                      ? () => _flexAction(start: false) : null,
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('STOP / SIAPKAN ULANG FLEX'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: (_isConnected && !_isChangingMode)
                    ? () => _changeRobotMode(RobotMode.standby, force: true)
                    : null,
                icon: const Icon(Icons.pan_tool_outlined),
                label: const Text('KEMBALI KE STANDBY'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // MANUAL COMMAND BUTTON
  // ============================================================

  Widget _manualPoseButton(String command) {
    final number = command.split('_').last;

    return OutlinedButton(
      onPressed: (_isSending || !_controlsEnabled)
          ? null
          : () {
              setState(() {
                _recognizedCommand = _commandLabel(command);
              });
              _sendCommand(command);
            },
      child: Text('POSE $number'),
    );
  }

  @override
  void dispose() {
    // Animasi tangan
    _pulseController.dispose();

    // Baterai HP
    _batteryTimer?.cancel();
    _flexStatusTimer?.cancel();
    _flexStatusEpoch++;
    _batterySubscription?.cancel();

    // BLE
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();

    // Speech Recognition
    _speech.stop();

    super.dispose();
  }


@override
Widget build(BuildContext context) {
  return Scaffold(
    // =========================================================
    // APP BAR
    // =========================================================
    appBar: AppBar(
      toolbarHeight: 70,
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.3),

      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF28357A),
              Color(0xFF3445A0),
              Color(0xFF009688),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
      ),

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(20),
        ),
      ),

      // JUDUL DAN STATUS
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.precision_manufacturing_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'BISVARA PROSTHETIC',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),

                const SizedBox(height: 3),

                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      color: _isConnected
                          ? Colors.greenAccent
                          : Colors.redAccent,
                      size: 8,
                    ),

                    const SizedBox(width: 5),

                    Text(
                      _isConnected ? 'Connected' : 'Disconnected',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(width: 8),

                    Icon(
                      _batteryLevel <= 15
                          ? Icons.battery_alert
                          : _batteryLevel <= 50
                              ? Icons.battery_3_bar
                              : Icons.battery_full,
                      color: _batteryLevel <= 15
                          ? Colors.orangeAccent
                          : Colors.greenAccent,
                      size: 15,
                    ),

                    const SizedBox(width: 3),

                    Text(
                      '$_batteryLevel%',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),

      // TOMBOL BLUETOOTH DAN SETTINGS
      actions: [
        IconButton(
          icon: Icon(
            _isConnected
                ? Icons.bluetooth_connected_rounded
                : Icons.bluetooth_disabled_rounded,
            color: _isConnected
                ? Colors.greenAccent
                : Colors.white70,
          ),
          tooltip: 'Bluetooth Status',
          onPressed: _showBluetoothStatus,
        ),

        IconButton(
          icon: const Icon(
            Icons.settings_outlined,
            color: Colors.white,
          ),
          tooltip: 'Settings',
          onPressed: _showSettings,
        ),
      ],
    ),

    // =========================================================
    // BODY
    // =========================================================
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // =====================================================
          // MODE SELECTOR: STANDBY / VR3 (mikrofon fisik) / APP (HP)
          // =====================================================
          _modeSelectorCard(),
          const SizedBox(height: 18),

          // =====================================================
          // VOICE CONTROL HP (hanya aktif dalam MODE_APP)
          // VR3 fisik tidak memakai mikrofon HP.
          // =====================================================
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF007F89),
                  Color(0xFF10BFC6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),

            child: Column(
              children: [

                // ANIMASI TANGAN
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(
                                255,
                                216,
                                148,
                                142,
                              ).withOpacity(
                                0.2 + (_pulseController.value * 0.4),
                              ),
                              blurRadius:
                                  15 + (_pulseController.value * 25),
                              spreadRadius:
                                  2 + (_pulseController.value * 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.back_hand_outlined,
                          color: Colors.white,
                          size: 62,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 8),

                const Text(
                  'VOICE CONTROL',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 8),
                const Text(
                  'Aktif hanya saat MODE_APP.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 16),

                // PILIH BAHASA
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(
                        left: 12,
                        bottom: 8,
                      ),
                      child: Text(
                        'Bahasa Pengenalan Suara',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    DropdownButtonFormField<String>(
                      initialValue: _language,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 18,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'id_ID',
                          child: Text('Bahasa Indonesia'),
                        ),
                        DropdownMenuItem(
                          value: 'en_US',
                          child: Text('English (US)'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _language = value);
                        }
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // TOMBOL MICROPHONE
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: FilledButton.icon(
                    onPressed: _controlsEnabled || _isListening
                        ? _toggleMicrophone
                        : null,
                    icon: Icon(
                      _isListening ? Icons.stop : Icons.mic,
                      size: 28,
                    ),
                    label: Text(
                      _isListening
                          ? 'BERHENTI MENDENGAR'
                          : 'TEKAN UNTUK BICARA',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: _isListening
                          ? Colors.red.shade700
                          : const Color(0xFF3445A0),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // =====================================================
          // HASIL PENGENALAN SUARA
          // =====================================================
          _infoCard(
            title: 'HASIL PENGENALAN SUARA',
            icon: Icons.graphic_eq,
            content: _transcript.isEmpty
                ? 'Ucapan akan tampil di sini.'
                : _transcript,
            color: const Color.fromARGB(255, 202, 195, 191),
          ),

          const SizedBox(height: 12),

          // =====================================================
          // HASIL PEMROSESAN NLP
          // =====================================================
          _infoCard(
            title: 'HASIL PEMROSESAN',
            icon: Icons.memory,
            content: _recognizedCommand,
            color: const Color.fromARGB(255, 217, 208, 200),
          ),

          const SizedBox(height: 20),

          // =====================================================
          // KONTROL MANUAL
          // =====================================================
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text(
                    'KONTROL MANUAL',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),
                  const Text(
                    'Kontrol manual dan mikrofon HP aktif hanya pada MODE_APP.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),

                  // GENGGAM DAN LEPAS
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: (_isSending || !_controlsEnabled)
                              ? null
                              : () => _sendCommand('HOLD'),
                          icon: const Icon(Icons.back_hand),
                          label: const Text('Genggam'),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: (_isSending || !_controlsEnabled)
                              ? null
                              : () => _sendCommand('RELEASE'),
                          icon: const Icon(
                            Icons.pan_tool_outlined,
                          ),
                          label: const Text('Lepas'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // TANGAN KIRI
                  const Center(
                    child: Text(
                      'TANGAN KIRI',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 12,
                    children: [
                      _manualPoseButton('LEFT_1'),
                      _manualPoseButton('LEFT_2'),
                      _manualPoseButton('LEFT_3'),
                      _manualPoseButton('LEFT_4'),
                      _manualPoseButton('LEFT_5'),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // TANGAN KANAN
                  const Center(
                    child: Text(
                      'TANGAN KANAN',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 12,
                    children: [
                      _manualPoseButton('RIGHT_1'),
                      _manualPoseButton('RIGHT_2'),
                      _manualPoseButton('RIGHT_3'),
                      _manualPoseButton('RIGHT_4'),
                      _manualPoseButton('RIGHT_5'),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // KEDUA TANGAN
                  const Center(
                    child: Text(
                      'KEDUA TANGAN',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 12,
                    children: [
                      _manualPoseButton('BOTH_6'),
                      _manualPoseButton('BOTH_7'),
                      _manualPoseButton('BOTH_8'),
                      _manualPoseButton('BOTH_9'),
                      _manualPoseButton('BOTH_10'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // =====================================================
          // KONEKSI GATEWAY
          // =====================================================
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text(
                    'KONEKSI GATEWAY',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Icon(
                        _isConnected
                            ? Icons.bluetooth_connected
                            : Icons.bluetooth_disabled,
                        color: _isConnected
                            ? Colors.green
                            : Colors.grey,
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: Text(
                          _isConnected
                              ? (_device?.platformName.isNotEmpty == true
                                  ? _device!.platformName
                                  : _device!.remoteId.toString())
                              : 'Belum terhubung',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  if (!_isConnected)
                    FilledButton.icon(
                      onPressed: _isScanning
                          ? null
                          : _scanDevices,
                      icon: const Icon(Icons.search),
                      label: Text(
                        _isScanning
                            ? 'Mencari...'
                            : 'Cari perangkat BLE',
                      ),
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: _disconnectDevice,
                      icon: const Icon(Icons.link_off),
                      label: const Text('Putuskan koneksi'),
                    ),

                  // HASIL SCANNING
                  if (_scanResults.isNotEmpty && !_isConnected)
                    ..._scanResults.map((result) {
                      final device = result.device;

                      final name = device.platformName.isNotEmpty
                          ? device.platformName
                          : 'Perangkat tanpa nama';

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.bluetooth),
                        title: Text(name),
                        subtitle: Text(
                          device.remoteId.toString(),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.link),
                          onPressed: () => _connectDevice(device),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // =====================================================
          // STATUS SISTEM
          // =====================================================
          _infoCard(
            title: 'SYSTEM STATUS',
            icon: Icons.info_outline,
            content: _status,
            color: Colors.white,
          ),

          // =====================================================
          // DATA TERAKHIR
          // =====================================================
          _infoCard(
            title: 'DATA TERAKHIR',
            icon: Icons.send,
            content: _lastPayload,
            color: Colors.white,
          ),

          // CATATAN KEAMANAN
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              'Catatan: pastikan gerakan tangan prostetik aman '
              'sebelum mengaktifkan kontrol motor.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),

          // =====================================================
          // MORE INFORMATION
          // =====================================================

          const SizedBox(height: 25),

// ABOUT US & FAQ MENU
Row(
  children: [
    Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _openAboutUs,
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 10,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
            ),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 32,
                color: Color(0xFF00C9D8),
              ),
              SizedBox(height: 8),
              Text(
                'About Us',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    ),

    const SizedBox(width: 15),

    Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _openFAQ,
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 10,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
            ),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.help_outline_rounded,
                size: 32,
                color: Color(0xFF00C9D8),
              ),
              SizedBox(height: 8),
              Text(
                'FAQ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ],
),
const SizedBox(height: 20),

        ],
      ),
    ),
  );
}



  Widget _infoCard({
    required String title,
    required IconData icon,
    required String content,
    required Color color,
  }) {
    return Card(
      color: color,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 19, color: const Color(0xFF3445A0)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              content,
              style: const TextStyle(
                fontSize: 15,
                color: Color.fromARGB(255, 49, 53, 60),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
