part of 'pokemon_detail_bloc.dart';

abstract class PokemonDetailState extends Equatable {
  const PokemonDetailState();

  @override
  List<Object?> get props => [];
}

class PokemonDetailInitial extends PokemonDetailState {
  const PokemonDetailInitial();
}

class PokemonDetailLoading extends PokemonDetailState {
  const PokemonDetailLoading();
}

class PokemonDetailFailed extends PokemonDetailState {
  final String message;

  const PokemonDetailFailed({required this.message});

  @override
  List<Object?> get props => [message];
}

class PokemonDetailSuccess extends PokemonDetailState {
  final PokemonDetail data;

  const PokemonDetailSuccess({required this.data});

  @override
  List<Object?> get props => [data];
}
