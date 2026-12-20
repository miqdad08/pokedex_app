import 'package:pokedex_app/core/utils/extensions.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';

class PokemonListResponseModel {
  final int count;
  final String? next;
  final List<PokemonModel> results;

  const PokemonListResponseModel({
    required this.count,
    required this.next,
    required this.results,
  });

  factory PokemonListResponseModel.fromJson(Map<String, dynamic> json) =>
      PokemonListResponseModel(
        count: json['count'] as int,
        next: json['next'] as String?,
        results: (json['results'] as List<dynamic>)
            .map((e) => PokemonModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  PokemonPage toEntity() => PokemonPage(
    items: results.map((e) => e.toEntity()).toList(),
    hasMore: next != null,
  );
}

class PokemonModel {
  final String name;
  final String url;

  const PokemonModel({required this.name, required this.url});

  factory PokemonModel.fromJson(Map<String, dynamic> json) =>
      PokemonModel(name: json['name'] as String, url: json['url'] as String);

  Pokemon toEntity() => Pokemon(id: url.idFromUrl, name: name, url: url);
}
