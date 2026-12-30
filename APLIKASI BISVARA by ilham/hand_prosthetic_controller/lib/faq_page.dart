
import 'package:flutter/material.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  static const Color backgroundColor = Color(0xFFF5F7FB);
  static const Color primaryColor = Color(0xFF3445A0);
  static const Color secondaryColor = Color(0xFF009688);

  final List<Map<String, String>> questions = const [
    {
      'question': 'How do I connect the prosthetic hand?',
      'answer':
          'Turn on the prosthetic hand and enable Bluetooth on your phone. '
          'Tap "Cari perangkat BLE", connect to ProstheticESP32, then '
          'use Mode Selector to choose STANDBY, VR3, or APP.',
    },
    {
      'question': 'How does voice control work?',
      'answer':
          'Select MODE_VR3 to use the physical Voice Recognition V3 microphone. '
          'To use the smartphone microphone, select MODE_APP. The phone '
          'recognizes speech and sends commands to the ESP32 via BLE.',
    },
    {
      'question': 'What voice commands are supported?',
      'answer':
          'The application supports Genggam and Lepas commands. '
          'It also supports number commands from one to ten. '
          'For poses 1–5, specify the left or right hand. '
          'Poses 6–10 are performed by both hands.',
    },
    {
      'question': 'Can I control the hand manually?',
      'answer':
          'Yes. Choose MODE_APP first. Manual buttons include HOLD, RELEASE, '
          'left-hand poses 1-5, right-hand poses 1-5, and bilateral poses 6-10. '
          'Buttons are disabled in STANDBY and MODE_VR3.',
    },
    {
      'question': 'Why is my Bluetooth not connected?',
      'answer':
          'Make sure the prosthetic hand system is powered on and '
          'Bluetooth is enabled on your smartphone. Scan for nearby '
          'devices and select the correct ESP32 gateway. If the problem '
          'continues, try disconnecting and reconnecting the device.',
    },
    {
      'question': 'What if voice recognition does not work?',
      'answer':
          'For MODE_VR3, check that the physical microphone is attached '
          'and trained, and that MODE_VR3 has been selected. For phone voice '
          'in MODE_APP, check microphone permission, language selection, '
          'and speech recognition availability.',
    },
    {
      'question': 'Can I use the application without voice control?',
      'answer':
          'Yes. Select MODE_APP and use the manual gesture buttons. '
          'MODE_VR3 listens to the external VR3 microphone instead.',
    },
    {
      'question': 'Does the application support both hands?',
      'answer':
          'Yes. The system is designed to control both left and right '
          'prosthetic hands. Individual poses can be selected for each '
          'hand, while poses 6–10 are intended for both hands.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: AppBar(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(24),
            ),
          ),
          title: const Text(
            'Frequently Asked Questions',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 10),

          // HEADER ICON
          Center(
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    primaryColor,
                    secondaryColor,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.2),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.question_answer_rounded,
                color: Colors.white,
                size: 43,
              ),
            ),
          ),

          const SizedBox(height: 22),

          // TITLE
          const Center(
            child: Text(
              'How Can We Help?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
          ),

          const SizedBox(height: 8),

          const Center(
            child: Text(
              'Find answers to common questions about '
              'the BISVARA Prosthetic Hand application.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                height: 1.6,
              ),
            ),
          ),

          const SizedBox(height: 30),

          // SECTION TITLE
          const Text(
            'GENERAL QUESTIONS',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: secondaryColor,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 15),

          // FAQ LIST
          ...List.generate(questions.length, (index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.045),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                  splashColor: secondaryColor.withOpacity(0.06),
                  highlightColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 7,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    18, 0, 18, 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  collapsedShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),

                  leading: Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      color: secondaryColor.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: secondaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  title: Text(
                    questions[index]['question']!,
                    style: const TextStyle(
                      color: Color(0xFF263238),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),

                  trailing: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: primaryColor,
                    size: 25,
                  ),

                  children: [
                    const Divider(
                      color: Color(0xFFEEEEEE),
                      height: 15,
                    ),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        questions[index]['answer']!,
                        textAlign: TextAlign.justify,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 15),

          // FOOTER CARD
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  primaryColor,
                  secondaryColor,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.back_hand_rounded,
                  color: Colors.white,
                  size: 32,
                ),
                SizedBox(height: 10),
                Text(
                  'BISVARA PROSTHETIC HAND',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Innovation begins with a small step.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Text(
              'BISVARA PROSTHETIC HAND © 2026',
              style: TextStyle(
                color: Colors.black38,
                fontSize: 11,
              ),
            ),
          ),

          const SizedBox(height: 15),
        ],
      ),
    );
  }
}
