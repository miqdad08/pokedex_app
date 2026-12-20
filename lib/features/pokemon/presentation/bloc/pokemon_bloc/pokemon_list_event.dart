part of 'pokemon_list_bloc.dart';

abstract class PokemonListEvent extends Equatable {
  const PokemonListEvent();

  @override
  List<Object?> get props => [];
}

class FetchPokemonList extends PokemonListEvent {
  const FetchPokemonList();
}

class RefreshPokemonList extends PokemonListEvent {
  final Completer<void>? completer;

  const RefreshPokemonList({this.completer});
}

class LoadMorePokemonList extends PokemonListEvent {
  const LoadMorePokemonList();
}

class SearchPokemonList extends PokemonListEvent {
  final String query;

  const SearchPokemonList({required this.query});

  @override
  List<Object?> get props => [query];
}

class FilterPokemonList extends PokemonListEvent {
  final String? type;

  const FilterPokemonList({this.type});

  @override
  List<Object?> get props => [type];
}
