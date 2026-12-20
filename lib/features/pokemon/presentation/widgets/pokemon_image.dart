import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';

String pokemonHeroTag(int id) => 'pokemon-image-$id';

class PokemonImage extends StatelessWidget {
  const PokemonImage({
    required this.url,
    required this.size,
    this.iconColor = AppColors.textSecondary,
    super.key,
  });

  final String url;
  final double size;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      placeholder: (_, _) => Icon(
        Icons.catching_pokemon,
        size: size * 0.5,
        color: iconColor.withValues(alpha: 0.35),
      ),
      errorWidget: (_, _, _) => Icon(
        Icons.catching_pokemon,
        size: size * 0.5,
        color: iconColor,
      ),
    );
  }
}