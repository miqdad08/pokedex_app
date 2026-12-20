import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/features/pokemon/domain/usecases/get_pokemon_detail.dart';

part 'pokemon_detail_event.dart';
part 'pokemon_detail_state.dart';

class PokemonDetailBloc extends Bloc<PokemonDetailEvent, PokemonDetailState> {
  final GetPokemonDetail getPokemonDetail;

  PokemonDetailBloc({required this.getPokemonDetail}) : super(const PokemonDetailInitial()) {
    on<FetchPokemonDetail>(onFetchPokemonDetail, transformer: restartable());
  }

  Future<void> onFetchPokemonDetail(
      FetchPokemonDetail event,
      Emitter<PokemonDetailState> emit,
      ) async {
    emit(const PokemonDetailLoading());
    final result = await getPokemonDetail(event.id);
    if (emit.isDone) return;
    result.fold(
          (failure) => emit(PokemonDetailFailed(message: failure.message)),
          (data) => emit(PokemonDetailSuccess(data: data)),
    );
  }
}