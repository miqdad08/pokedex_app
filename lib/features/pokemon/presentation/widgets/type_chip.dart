import 'package:flutter/material.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/core/utils/extensions.dart';

class TypeChip extends StatelessWidget {
  const TypeChip(this.type, {super.key, this.large = false});

  final String type;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.ofType(type);
    return Container(
      height: large ? 26 : 20,
      padding: EdgeInsets.symmetric(horizontal: large ? 12 : 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        type.capitalize,
        style: TextStyle(
          fontSize: large ? 12 : 11,
          fontWeight: FontWeight.w600,
          color: colors.foreground,
        ),
      ),
    );
  }
}