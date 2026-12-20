import 'package:fpdart/fpdart.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/core/error/failure.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/features/pokemon/domain/repositories/pokemon_repository.dart';

import '../../../../core/error/exception.dart';

class PokemonRepositoryImpl implements PokemonRepository {
  final PokemonRemoteDatasource _remoteDatasource;

  PokemonRepositoryImpl(this._remoteDatasource);

  @override
  Future<Either<Failure, PokemonPage>> getPokemonList({
    required int offset,
    required int limit,
  }) => _guard(() async {
    final response = await _remoteDatasource.getPokemonList(
      offset: offset,
      limit: limit,
    );
    return response.toEntity();
  });

  @override
  Future<Either<Failure, List<Pokemon>>> getPokemonByType(String type) =>
      _guard(() async {
        final models = await _remoteDatasource.getPokemonByType(type);
        return models
            .map((e) => e.toEntity())
            .where((p) => p.id < ApiConstants.maxSpeciesId)
            .toList();
      });

  @override
  Future<Either<Failure, PokemonDetail>> getPokemonDetail(int id) =>
      _guard(() async {
        final detail = await _remoteDatasource.getPokemonDetail(id);
        final species = await _remoteDatasource.getPokemonSpecies(id);
        final chainUrl = species.evolutionChainUrl;
        final evolutions = chainUrl == null
            ? const <EvolutionStage>[]
            : (await _remoteDatasource.getEvolutionChain(chainUrl)).stages;
        return detail.toEntity(species: species, evolutions: evolutions);
      });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on ServerException {
      return const Left(ServerFailure());
    } on Object {
      // Error parsing JSON, dll.
      return const Left(ServerFailure());
    }
  }
}
