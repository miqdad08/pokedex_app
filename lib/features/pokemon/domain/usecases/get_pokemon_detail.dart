import 'package:fpdart/fpdart.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/features/pokemon/domain/repositories/pokemon_repository.dart';

import '../../../../core/error/failure.dart';

class GetPokemonDetail {
  const GetPokemonDetail(this._repository);

  final PokemonRepository _repository;

  Future<Either<Failure, PokemonDetail>> call(int id) =>
      _repository.getPokemonDetail(id);
}
