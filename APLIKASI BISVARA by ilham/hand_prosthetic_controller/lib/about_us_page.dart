
import 'package:flutter/material.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  static const Color primaryColor = Color(0xFF28357A);
  static const Color secondaryColor = Color(0xFF009688);
  static const Color cyanColor = Color(0xFF10BFC6);
  static const Color backgroundColor = Color(0xFFF5F7FB);
  static const Color textColor = Color(0xFF334155);

  // ============================================================
  // GALLERY IMAGE
  // ============================================================

  Widget _buildGalleryItem(
    BuildContext context,
    String imagePath,
  ) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          barrierColor: Colors.black87,
          builder: (dialogContext) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.all(18),
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 250,
                            color: Colors.white,
                            alignment: Alignment.center,
                            child: const Text(
                              'Gambar tidak dapat dimuat',
                              style: TextStyle(color: Colors.red),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },

      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('Gagal memuat: $imagePath');
                  debugPrint('$error');

                  return Container(
                    color: const Color(0xFFE8EDF3),
                    alignment: Alignment.center,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image_not_supported_outlined,
                          size: 38,
                          color: Colors.blueGrey,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Image unavailable',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // ICON ZOOM
              Positioned(
                right: 9,
                top: 9,
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.zoom_in_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // INFORMATION CARD
  // ============================================================

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE8EDF3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFE7F8F8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: secondaryColor,
              size: 25,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  description,
                  textAlign: TextAlign.justify,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: primaryColor,
            letterSpacing: 0.2,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            height: 1.5,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // MAIN PAGE
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // APP BAR
      appBar: AppBar(
        toolbarHeight: 65,
        elevation: 0,
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(22),
          ),
        ),
        title: const Text(
          'ABOUT US',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),

      // BODY
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ==================================================
            // HERO SECTION
            // ==================================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 35, 24, 35),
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
                  bottom: Radius.circular(30),
                ),
              ),

              child: Column(
                children: [
                  Container(
                    width: 105,
                    height: 105,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.13),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.back_hand_rounded,
                      size: 58,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'BISVARA',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                    ),
                  ),

                  const Text(
                    'PROSTHETIC HAND',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Container(
                    width: 55,
                    height: 4,
                    decoration: BoxDecoration(
                      color: cyanColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Innovation begins with a small step.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'SMART GESTURE & VOICE-CONTROLLED '
                    'PROSTHETIC HAND SYSTEM',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      letterSpacing: 1.3,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            // ==================================================
            // MAIN CONTENT
            // ==================================================

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // WHO WE ARE
                  _buildSectionTitle(
                    'Who We Are',
                    'A little introduction about us.',
                  ),

                  const SizedBox(height: 15),

                  _buildInfoCard(
                    icon: Icons.groups_rounded,
                    title: 'Our Team',
                    description:
                        'We are a team developing a voice-controlled '
                        'prosthetic hand as our first step toward '
                        'creating technology that supports people '
                        'with limb differences.',
                  ),

                  const SizedBox(height: 25),

                  // OUR PROJECT
                  _buildSectionTitle(
                    'Our Project',
                    'Technology meets human-centered innovation.',
                  ),

                  const SizedBox(height: 15),

                  _buildInfoCard(
                    icon: Icons.precision_manufacturing_rounded,
                    title: 'Voice-Controlled Prosthetic Hand',
                    description:
                        'This project integrates voice recognition, '
                        'Bluetooth communication, and embedded '
                        'systems to control a prosthetic hand. '
                        'Users can operate hand movements through '
                        'voice commands or manual controls.',
                  ),

                  const SizedBox(height: 25),

                  // OUR GOAL
                  _buildSectionTitle(
                    'Our Goal',
                    'What we want to achieve.',
                  ),

                  const SizedBox(height: 15),

                  _buildInfoCard(
                    icon: Icons.emoji_objects_rounded,
                    title: 'Building a Better Future',
                    description:
                        'To explore accessible, innovative, and '
                        'human-centered technology that can '
                        'contribute to the development of '
                        'prosthetic devices in the future.',
                  ),

                  const SizedBox(height: 30),

                  // ==================================================
                  // OUR JOURNEY
                  // ==================================================

                  _buildSectionTitle(
                    'Our Journey',
                    'A glimpse into our process, experiments, '
                    'and development journey.',
                  ),

                  const SizedBox(height: 18),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 13,
                    mainAxisSpacing: 13,
                    childAspectRatio: 1,
                    children: [
                      _buildGalleryItem(
                        context,
                        'assets/icon/images/foto1.jpg',
                      ),
                      _buildGalleryItem(
                        context,
                        'assets/icon/images/foto2.jpg',
                      ),
                      _buildGalleryItem(
                        context,
                        'assets/icon/images/foto3.jpg',
                      ),
                      _buildGalleryItem(
                        context,
                        'assets/icon/images/foto4.jpg',
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  // ==================================================
                  // FOOTER
                  // ==================================================

                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 45,
                          height: 3,
                          decoration: BoxDecoration(
                            color: cyanColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),

                        const SizedBox(height: 18),

                        const Icon(
                          Icons.back_hand_rounded,
                          color: primaryColor,
                          size: 30,
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          'BISVARA PROSTHETIC HAND',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: primaryColor,
                          ),
                        ),

                        const SizedBox(height: 6),

                        const Text(
                          'Our first step towards innovation.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          '© 2026 BISVARA PROJECT',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
