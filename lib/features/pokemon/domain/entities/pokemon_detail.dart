import 'package:equatable/equatable.dart';

import '../../../../core/constants/api_constants.dart';

class PokemonDetail extends Equatable {
  final int id;
  final String name;
  final double heightMeters;
  final double weightKg;
  final List<String> types;
  final List<PokemonStat> stats;
  final List<PokemonAbility> abilities;
  final List<EvolutionStage> evolutions;
  final String? genus;
  final String? description;

  String get imageUrl => ApiConstants.artworkUrl(id);
  String? get primaryType => types.isEmpty ? null : types.first;
  int get totalStats => stats.fold(0, (sum, s) => sum + s.value);

  const PokemonDetail({
    required this.id,
    required this.name,
    required this.heightMeters,
    required this.weightKg,
    required this.types,
    required this.stats,
    required this.abilities,
    required this.evolutions,
    this.genus,
    this.description,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    heightMeters,
    weightKg,
    types,
    stats,
    abilities,
    evolutions,
    genus,
    description,
  ];
}

class PokemonStat extends Equatable {
  final String name;
  final int value;

  const PokemonStat({required this.name, required this.value});

  @override
  List<Object?> get props => [name, value];
}

class PokemonAbility extends Equatable {
  final String name;
  final bool isHidden;

  const PokemonAbility({required this.name, required this.isHidden});

  @override
  List<Object?> get props => [name, isHidden];
}

class EvolutionStage extends Equatable {
  final int id;
  final String name;
  final int? minLevel;

  const EvolutionStage({
    required this.id,
    required this.name,
    required this.minLevel,
  });

  String get imageUrl => ApiConstants.artworkUrl(id);

  @override
  List<Object?> get props => [id, name, minLevel];
}
