import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pokedex_app/core/network/dio_client.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex_app/features/pokemon/data/repositories/pokemon_repository_impl.dart';
import 'package:pokedex_app/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_app/features/pokemon/domain/usecases/get_pokemon_by_type.dart';
import 'package:pokedex_app/features/pokemon/domain/usecases/get_pokemon_detail.dart';
import 'package:pokedex_app/features/pokemon/domain/usecases/get_pokemon_list.dart';
import 'package:pokedex_app/features/pokemon/presentation/bloc/pokemon_bloc/pokemon_list_bloc.dart';
import 'package:pokedex_app/features/pokemon/presentation/bloc/pokemon_detail_bloc/pokemon_detail_bloc.dart';

final sl = GetIt.instance;

void initDependencies() {
  sl
    // Core
    ..registerLazySingleton<Dio>(createDio)
    // Data
    ..registerLazySingleton<PokemonRemoteDatasource>(
      () => PokemonRemoteDatasourceImpl(sl()),
    )
    ..registerLazySingleton<PokemonRepository>(
      () => PokemonRepositoryImpl(sl()),
    )
    // Domain
    ..registerLazySingleton(() => GetPokemonList(sl()))
    ..registerLazySingleton(() => GetPokemonByType(sl()))
    ..registerLazySingleton(() => GetPokemonDetail(sl()))
    // Presentation: factory, karena tiap halaman butuh Bloc baru.
    ..registerFactory(
      () => PokemonListBloc(getPokemonList: sl(), getPokemonByType: sl()),
    )
    ..registerFactory(() => PokemonDetailBloc(getPokemonDetail: sl()));
}
