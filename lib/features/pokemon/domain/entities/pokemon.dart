import 'package:equatable/equatable.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';

class Pokemon extends Equatable {
  final String name;
  final String url;
  final int id;

  const Pokemon({required this.name, required this.url, required this.id});

  String get imageUrl => ApiConstants.artworkUrl(id);

  @override
  List<Object?> get props => [name, url, id];
}

class PokemonPage extends Equatable {
  final List<Pokemon> items;
  final bool hasMore;

  const PokemonPage({required this.items, required this.hasMore});

  @override
  List<Object?> get props => [items, hasMore];
}
