import 'package:dio/dio.dart';
import 'package:pokedex_app/features/pokemon/data/models/pokemon_model.dart';

import '../../../../core/error/exception.dart';
import '../models/pokemon_detail_model.dart';

abstract interface class PokemonRemoteDatasource {
  Future<PokemonListResponseModel> getPokemonList({
    required int offset,
    required int limit,
  });

  Future<List<PokemonModel>> getPokemonByType(String type);

  Future<PokemonDetailModel> getPokemonDetail(int id);

  Future<PokemonSpeciesModel> getPokemonSpecies(int id);

  Future<EvolutionChainModel> getEvolutionChain(String url);
}

class PokemonRemoteDatasourceImpl implements PokemonRemoteDatasource {
  final Dio _dio;

  PokemonRemoteDatasourceImpl(this._dio);

  @override
  Future<PokemonListResponseModel> getPokemonList({
    required int offset,
    required int limit,
  }) async {
    final json = await _get(
      'pokemon',
      query: {'offset': offset, 'limit': limit},
    );
    return PokemonListResponseModel.fromJson(json);
  }

  @override
  Future<List<PokemonModel>> getPokemonByType(String type) async {
    final json = await _get("type/$type");
    return (json['pokemon'] as List<dynamic>)
        .map(
          (e) => PokemonModel.fromJson(
            (e as Map<String, dynamic>)['pokemon'] as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  @override
  Future<PokemonDetailModel> getPokemonDetail(int id) async {
    final json = await _get("pokemon/$id");
    return PokemonDetailModel.fromJson(json);
  }

  @override
  Future<PokemonSpeciesModel> getPokemonSpecies(int id) async {
    final json = await _get("pokemon-species/$id");
    return PokemonSpeciesModel.fromJson(json);
  }

  @override
  Future<EvolutionChainModel> getEvolutionChain(String url) async {
    final json = await _get(url);
    return EvolutionChainModel.fromJson(json);
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: query,
      );
      final data = response.data;
      if (data == null) throw const ServerException('Response kosong');
      return data;
    } on DioException catch (e) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          throw const NetworkException();
        // ignore: no_default_cases
        default:
          throw ServerException(e.message);
      }
    }
  }
}
