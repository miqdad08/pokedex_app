import 'package:flutter/material.dart';

class TypeColors {
  const TypeColors(this.background, this.foreground, this.accent);

  final Color background;

  final Color foreground;

  final Color accent;
}

class AppColors {
  const AppColors._();

  static const primary = Color(0xFFD3311F);
  static const background = Color(0xFFF6F6F8);
  static const surface = Colors.white;
  static const border = Color(0xFFE4E4E8);
  static const muted = Color(0xFFF2F2F5);
  static const skeleton = Color(0xFFEDEDF0);
  static const textPrimary = Color(0xFF17181B);
  static const textSecondary = Color(0xFF5B5F66);
  static const errorSoft = Color(0xFFFCE5E2);
  static const error = Color(0xFFB3261E);

  static const _fallback = TypeColors(Color(0xFFEDEDF0), Color(0xFF3B3E44), Color(0xFF6B6F76));

  static const _types = <String, TypeColors>{
    'normal': TypeColors(Color(0xFFEFEFE8), Color(0xFF55553E), Color(0xFF8A8A6A)),
    'fire': TypeColors(Color(0xFFFDE8DC), Color(0xFF9A3A0B), Color(0xFFC2501A)),
    'water': TypeColors(Color(0xFFE0EEFC), Color(0xFF1D5AA0), Color(0xFF2F74C0)),
    'grass': TypeColors(Color(0xFFE3F3E5), Color(0xFF1F6B2B), Color(0xFF2E8B3E)),
    'electric': TypeColors(Color(0xFFFCF3D2), Color(0xFF7A5D00), Color(0xFFC99A00)),
    'ice': TypeColors(Color(0xFFDFF5F5), Color(0xFF1C6B6B), Color(0xFF3A9C9C)),
    'fighting': TypeColors(Color(0xFFF8E0DE), Color(0xFF8E2620), Color(0xFFB8372E)),
    'poison': TypeColors(Color(0xFFF1E4F6), Color(0xFF6B2E86), Color(0xFF8E44AD)),
    'ground': TypeColors(Color(0xFFF6EBD9), Color(0xFF7A5420), Color(0xFFB07B34)),
    'flying': TypeColors(Color(0xFFE8EAFB), Color(0xFF3D4AA6), Color(0xFF5B68C9)),
    'psychic': TypeColors(Color(0xFFFCE3EC), Color(0xFF9C2457), Color(0xFFD6457F)),
    'bug': TypeColors(Color(0xFFEEF4D9), Color(0xFF55661A), Color(0xFF7F9A26)),
    'rock': TypeColors(Color(0xFFF2EEDD), Color(0xFF6B5E26), Color(0xFF9C8A3E)),
    'ghost': TypeColors(Color(0xFFEAE5F3), Color(0xFF4A3A73), Color(0xFF6B58A0)),
    'dragon': TypeColors(Color(0xFFE6E2FB), Color(0xFF3F2C99), Color(0xFF5E45D1)),
    'dark': TypeColors(Color(0xFFE9E6E3), Color(0xFF4A3F36), Color(0xFF6E5E50)),
    'steel': TypeColors(Color(0xFFE9EDF1), Color(0xFF45525F), Color(0xFF6B7B8C)),
    'fairy': TypeColors(Color(0xFFFBE6F2), Color(0xFF8E2C64), Color(0xFFD164A0)),
  };

  static TypeColors ofType(String? type) => _types[type] ?? _fallback;
}