import 'package:flutter/material.dart';
import '../../config/theme.dart';

class TechHeaderBackground extends StatelessWidget {
  final Widget child;

  const TechHeaderBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        /// =========================
        /// BASE GRADIENT
        /// =========================
        /// =========================
        /// BACKGROUND IMAGE
        /// =========================
        Positioned.fill(
          child: Image.asset(
            'assets/image tech.png',
            fit: BoxFit.cover,
          ),
        ),

        /// =========================
        /// BLUE OVERLAY GRADIENT
        /// =========================
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).primaryColor.withOpacity(0.9),
                Theme.of(context).primaryColor.withOpacity(0.8),
              ],
            ),
          ),
        ),

        /// =========================
        /// TECH OBJECTS — LAYER 1
        /// =========================
        Positioned(
          top: -30,
          left: -20,
          child: _techIcon(Icons.memory, 90, 0.08),
        ),
        Positioned(
          top: 80,
          right: -40,
          child: _techIcon(Icons.devices_other, 130, 0.07),
        ),

        /// =========================
        /// TECH OBJECTS — LAYER 2
        /// =========================
        Positioned(
          top: 180,
          left: 30,
          child: _techIcon(Icons.settings, 70, 0.10),
        ),
        Positioned(
          top: 260,
          right: 60,
          child: _techIcon(Icons.storage_rounded, 60, 0.10),
        ),

        /// =========================
        /// TECH OBJECTS — LAYER 3
        /// =========================
        Positioned(
          bottom: 160,
          left: -10,
          child: _techIcon(Icons.qr_code_rounded, 80, 0.07),
        ),
        Positioned(
          bottom: 110,
          right: -20,
          child: _techIcon(Icons.router, 90, 0.06),
        ),
        Positioned(
          bottom: 40,
          left: 60,
          child: _techIcon(Icons.usb_rounded, 52, 0.12),
        ),
        Positioned(
          bottom: 20,
          right: 90,
          child: _techIcon(Icons.developer_board, 58, 0.11),
        ),

        /// =========================
        /// ABSTRACT TECH DOTS
        /// =========================
        Positioned(
          top: 140,
          left: 120,
          child: _dot(6),
        ),
        Positioned(
          top: 200,
          left: 150,
          child: _dot(4),
        ),
        Positioned(
          bottom: 140,
          right: 140,
          child: _dot(5),
        ),
        Positioned(
          bottom: 190,
          right: 110,
          child: _dot(3),
        ),

        /// =========================
        /// CONTENT (LOGIN / REGISTER)
        /// =========================
        child,
      ],
    );
  }

  /// ICON BUILDER
  Widget _techIcon(IconData icon, double size, double opacity) {
    return Icon(
      icon,
      size: size,
      color: Colors.white.withOpacity(opacity),
    );
  }

  /// DOT BUILDER (CIRCUIT EFFECT)
  Widget _dot(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        shape: BoxShape.circle,
      ),
    );
  }
}
