
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() {
  runApp(const ProstheticApp());
}

// UUID harus sama dengan UUID service dan characteristic ESP32.
const String serviceUuid = '12345678-1234-1234-1234-1234567890AB';
const String characteristicUuid =
    '12345678-1234-1234-1234-1234567890AC';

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
          seedColor: const Color.fromARGB(255, 158, 42, 7),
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

class OpeningPage extends StatelessWidget {
  const OpeningPage({super.key});

  void _startApplication(BuildContext context) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (context, animation, secondaryAnimation) {
          return const ControllerPage();
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final fadeAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          );

          final slideAnimation = Tween<Offset>(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
          );

          return FadeTransition(
            opacity: fadeAnimation,
            child: SlideTransition(
              position: slideAnimation,
              child: child,
            ),
          );
        },
      ),
    );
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
                            Expanded( // <--- Ditambahkan untuk memaksa teks menyesuaikan sisa lebar layar
                              child: const Text(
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

                            const SizedBox(height: 18),

                        

                            const SizedBox(height: 42),

                            // START BUTTON
                            SizedBox(
                              width: double.infinity,
                              height: 58,
                              child: FilledButton(
                                onPressed: () => _startApplication(context),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF263D78),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 5,
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'START',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 3,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Icon(Icons.arrow_forward_rounded),
                                  ],
                                ),
                              ),
                            ),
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

  // Animasi pulse tangan
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;

  BluetoothDevice? _device;
  BluetoothCharacteristic? _characteristic;

  bool _speechAvailable = false;
  bool _isListening = false;
  bool _isScanning = false;
  bool _isConnected = false;
  bool _isSending = false;

  String _language = 'id_ID';
  String _transcript = '';
  String _recognizedCommand = 'Belum ada perintah';
  String _status = 'Siap digunakan';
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
          setState(() {
            _isListening = _speech.isListening;
          });
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _status = 'Speech error: ${error.errorMsg}';
            _isListening = false;
          });
        },
      );

      if (!mounted) return;
      setState(() {
        _speechAvailable = available;
        _status = available
            ? 'Pengenalan suara siap'
            : 'Speech recognition tidak tersedia';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = 'Gagal menyiapkan microphone: $e';
      });
    }
  }

  Future<void> _toggleMicrophone() async {
    if (!_speechAvailable) {
      await _initializeSpeech();
      if (!_speechAvailable) return;
    }

    if (_speech.isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    setState(() {
      _transcript = '';
      _status = 'Mendengarkan...';
      _isListening = true;
    });

    try {
      await _speech.listen(
        localeId: _language,
        listenFor: const Duration(seconds: 8),
        pauseFor: const Duration(seconds: 3),
        onResult: (result) {
          if (!mounted) return;

          setState(() {
            _transcript = result.recognizedWords;
          });

          // Proses hanya hasil final agar tidak mengirim
          // perintah berulang dari transkripsi sementara.
          if (result.finalResult) {
            _processVoiceCommand(result.recognizedWords);
          }
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = 'Gagal memulai microphone: $e';
        _isListening = false;
      });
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
            _characteristic = null;
            _status = 'Bluetooth terputus';
          }
        });
      });

      final services = await device.discoverServices();

      BluetoothCharacteristic? foundCharacteristic;

      for (final service in services) {
        if (service.uuid.toString().toLowerCase() !=
            serviceUuid.toLowerCase()) {
          continue;
        }

        for (final characteristic in service.characteristics) {
          if (characteristic.uuid.toString().toLowerCase() ==
              characteristicUuid.toLowerCase()) {
            foundCharacteristic = characteristic;
            break;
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
        _isConnected = true;
        _status = 'Terhubung ke ${device.platformName}';
      });
    } catch (e) {
      try {
        await device.disconnect();
      } catch (_) {}

      if (!mounted) return;

      setState(() {
        _device = null;
        _characteristic = null;
        _isConnected = false;
        _status = 'Koneksi gagal: $e';
      });
    }
  }

  Future<void> _disconnectDevice() async {
    try {
      await _device?.disconnect();
    } catch (_) {}

    if (!mounted) return;

    setState(() {
      _device = null;
      _characteristic = null;
      _isConnected = false;
      _status = 'Bluetooth terputus';
    });
  }

  Future<void> _sendCommand(String command) async {
    if (!_isConnected || _characteristic == null) {
      if (!mounted) return;

      setState(() {
        _status = 'Perintah dikenali, tetapi ESP32 belum terhubung';
        _lastPayload = '$command (belum terkirim)';
      });
      return;
    }

    if (_isSending) return;

    setState(() {
      _isSending = true;
    });

    try {
      final characteristic = _characteristic!;

      // Protokol: satu perintah teks diakhiri newline.
      final bytes = utf8.encode('$command\n');

      await characteristic.write(
        bytes,
        withoutResponse: !characteristic.properties.write,
      );

      if (!mounted) return;

      setState(() {
        _lastPayload = command;
        _status = 'Perintah berhasil dikirim ke BLE';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _status = 'Gagal mengirim perintah: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  // ============================================================
  // MANUAL COMMAND BUTTON
  // ============================================================

  Widget _manualPoseButton(String command) {
    final number = command.split('_').last;

    return OutlinedButton(
      onPressed: _isSending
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
  _pulseController.dispose();

  // Pertahankan pembersihan BLE dan Speech Recognition
  // yang sudah ada di dispose() milikmu.

  super.dispose();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF3445A0),
        foregroundColor: Colors.white,
        title: const Text(
          'HAND PROSTHETIC',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF007F89), Color(0xFF10BFC6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [

                  // hand effect 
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
                              color: const Color.fromARGB(255, 216, 148, 142).withOpacity(
                                0.2 + (_pulseController.value * 0.4),
                              ),
                              blurRadius: 15 + (_pulseController.value * 25),
                              spreadRadius: 2 + (_pulseController.value * 5),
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
                  // end of hand effect

                  const SizedBox(height: 8),

                  const Text(
                    'VOICE CONTROL',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 23),
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const Padding(
      padding: EdgeInsets.only(left: 12, bottom: 8),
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
        contentPadding: const EdgeInsets.symmetric(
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
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: FilledButton.icon(
                      onPressed: _toggleMicrophone,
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
            _infoCard(
              title: 'HASIL PENGENALAN SUARA',
              icon: Icons.graphic_eq,
              content: _transcript.isEmpty
                  ? 'Ucapan akan tampil di sini.'
                  : _transcript,
              color: const Color.fromARGB(255, 202, 195, 191),
            ),
            const SizedBox(height: 12),
            _infoCard(
              title: 'HASIL PEMROSESAN',
              icon: Icons.memory,
              content: _recognizedCommand,
              color: const Color.fromARGB(255, 217, 208, 200),
            ),
            const SizedBox(height: 12),

            // ==================================================
            // KONTROL MANUAL
            // ==================================================

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'KONTROL MANUAL',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),

                    // BASELINE: GENGGAM DAN LEPAS
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _isSending
                                ? null
                                : () => _sendCommand('HOLD'),
                            icon: const Icon(Icons.back_hand),
                            label: const Text('Genggam'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: _isSending
                                ? null
                                : () => _sendCommand('RELEASE'),
                            icon: const Icon(Icons.pan_tool_outlined),
                            label: const Text('Lepas'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // POSE TANGAN KIRI 1-5
                    const Text(
                      'TANGAN KIRI',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _manualPoseButton('LEFT_1'),
                        _manualPoseButton('LEFT_2'),
                        _manualPoseButton('LEFT_3'),
                        _manualPoseButton('LEFT_4'),
                        _manualPoseButton('LEFT_5'),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // POSE TANGAN KANAN 1-5
                    const Text(
                      'TANGAN KANAN',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _manualPoseButton('RIGHT_1'),
                        _manualPoseButton('RIGHT_2'),
                        _manualPoseButton('RIGHT_3'),
                        _manualPoseButton('RIGHT_4'),
                        _manualPoseButton('RIGHT_5'),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // POSE KEDUA TANGAN 6-10
                    const Text(
                      'KEDUA TANGAN',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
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
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'KONEKSI GATEWAY',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          _isConnected
                              ? Icons.bluetooth_connected
                              : Icons.bluetooth_disabled,
                          color: _isConnected ? Colors.green : Colors.grey,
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
                        onPressed: _isScanning ? null : _scanDevices,
                        icon: const Icon(Icons.search),
                        label: Text(
                          _isScanning ? 'Mencari...' : 'Cari perangkat BLE',
                        ),
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: _disconnectDevice,
                        icon: const Icon(Icons.link_off),
                        label: const Text('Putuskan koneksi'),
                      ),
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
                          subtitle: Text(device.remoteId.toString()),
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
            _infoCard(
              title: 'STATUS SISTEM',
              icon: Icons.info_outline,
              content: _status,
              color: Colors.white,
            ),
            _infoCard(
              title: 'DATA TERAKHIR',
              icon: Icons.send,
              content: _lastPayload,
              color: Colors.white,
            ),
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'Catatan: pastikan gerakan tangan prostetik aman sebelum '
                'mengaktifkan kontrol motor.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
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
