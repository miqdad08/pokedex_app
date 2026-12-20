import 'package:pokedex_app/core/utils/extensions.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_detail.dart';

class PokemonDetailModel {
  const PokemonDetailModel({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.types,
    required this.stats,
    required this.abilities,
  });

  factory PokemonDetailModel.fromJson(Map<String, dynamic> json) {
    final typeList = (json['types'] as List<dynamic>).cast<Map<String, dynamic>>().toList()
      ..sort((a, b) => (a['slot'] as int).compareTo(b['slot'] as int));

    return PokemonDetailModel(
      id: json['id'] as int,
      name: json['name'] as String,
      height: json['height'] as int,
      weight: json['weight'] as int,
      types: typeList.map((t) => (t['type'] as Map<String, dynamic>)['name'] as String).toList(),
      stats: (json['stats'] as List<dynamic>).cast<Map<String, dynamic>>().map((s) {
        return PokemonStat(
          name: (s['stat'] as Map<String, dynamic>)['name'] as String,
          value: s['base_stat'] as int,
        );
      }).toList(),
      abilities: (json['abilities'] as List<dynamic>).cast<Map<String, dynamic>>().map((a) {
        return PokemonAbility(
          name: (a['ability'] as Map<String, dynamic>)['name'] as String,
          isHidden: a['is_hidden'] as bool,
        );
      }).toList(),
    );
  }

  final int id;
  final String name;

  /// Desimeter (dm) dari API.
  final int height;

  /// Hektogram (hg) dari API.
  final int weight;
  final List<String> types;
  final List<PokemonStat> stats;
  final List<PokemonAbility> abilities;

  PokemonDetail toEntity({
    PokemonSpeciesModel? species,
    List<EvolutionStage> evolutions = const [],
  }) =>
      PokemonDetail(
        id: id,
        name: name,
        heightMeters: height / 10,
        weightKg: weight / 10,
        types: types,
        stats: stats,
        abilities: abilities,
        evolutions: evolutions,
        genus: species?.genus,
        description: species?.description,
      );
}

/// Response GET /pokemon-species/{id}
class PokemonSpeciesModel {
  const PokemonSpeciesModel({this.genus, this.description, this.evolutionChainUrl});

  factory PokemonSpeciesModel.fromJson(Map<String, dynamic> json) {
    bool isEnglish(Map<String, dynamic> e) =>
        (e['language'] as Map<String, dynamic>)['name'] == 'en';

    final genera = (json['genera'] as List<dynamic>).cast<Map<String, dynamic>>();
    final flavors = (json['flavor_text_entries'] as List<dynamic>).cast<Map<String, dynamic>>();
    final genus = genera.where(isEnglish).firstOrNull?['genus'] as String?;
    final flavor = flavors.where(isEnglish).firstOrNull?['flavor_text'] as String?;
    final chain = json['evolution_chain'] as Map<String, dynamic>?;

    return PokemonSpeciesModel(
      genus: genus,
      // Teks dari game berisi \n dan \f, rapikan jadi satu baris.
      description: flavor?.replaceAll(RegExp(r'[\n\f\r]+'), ' ').trim(),
      evolutionChainUrl: chain?['url'] as String?,
    );
  }

  final String? genus;
  final String? description;
  final String? evolutionChainUrl;
}

/// Response GET /evolution-chain/{id}, diratakan jadi list.
class EvolutionChainModel {
  const EvolutionChainModel(this.stages);

  factory EvolutionChainModel.fromJson(Map<String, dynamic> json) {
    final stages = <EvolutionStage>[];

    // Telusuri pohon evolusi (bisa bercabang, contoh: Eevee).
    void walk(Map<String, dynamic> node) {
      final species = node['species'] as Map<String, dynamic>;
      final details = (node['evolution_details'] as List<dynamic>).cast<Map<String, dynamic>>();
      stages.add(
        EvolutionStage(
          id: (species['url'] as String).idFromUrl,
          name: species['name'] as String,
          minLevel: details.firstOrNull?['min_level'] as int?,
        ),
      );
      for (final next in (node['evolves_to'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        walk(next);
      }
    }

    walk(json['chain'] as Map<String, dynamic>);
    return EvolutionChainModel(stages);
  }

  final List<EvolutionStage> stages;
}