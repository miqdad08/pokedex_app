import 'package:fpdart/fpdart.dart';
import 'package:pokedex_app/core/error/failure.dart';

import '../entities/pokemon.dart';
import '../entities/pokemon_detail.dart';

abstract interface class PokemonRepository {
  Future<Either<Failure, PokemonPage>> getPokemonList({
    required int offset,
    required int limit,
  });

  Future<Either<Failure, List<Pokemon>>> getPokemonByType(String type);

  Future<Either<Failure, PokemonDetail>> getPokemonDetail(int id);
}
