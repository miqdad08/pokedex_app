import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pokedex_app/core/error/failure.dart';

import '../../../../core/constants/api_constants.dart';
import '../entities/pokemon.dart';
import '../repositories/pokemon_repository.dart';

class GetPokemonList {
  final PokemonRepository _repository;

  GetPokemonList(this._repository);

  Future<Either<Failure, PokemonPage>> call(PageParams params) {
    return _repository.getPokemonList(
      offset: params.offset,
      limit: params.limit,
    );
  }
}

class PageParams extends Equatable {
  const PageParams({required this.offset, this.limit = ApiConstants.pageLimit});

  final int offset;
  final int limit;

  @override
  List<Object?> get props => [offset, limit];
}
