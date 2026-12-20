import 'package:fpdart/fpdart.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/repositories/pokemon_repository.dart';

import '../../../../core/error/failure.dart';

class GetPokemonByType {
  const GetPokemonByType(this._repository);

  final PokemonRepository _repository;

  Future<Either<Failure, List<Pokemon>>> call(String type) =>
      _repository.getPokemonByType(type);
}
