import 'package:bloc/bloc.dart';

import 'pokemon_list_event.dart';
import 'pokemon_list_state.dart';

class PokemonListBloc extends Bloc<PokemonListEvent, PokemonListState> {
  PokemonListBloc() : super(PokemonListState().init()) {
    on<InitEvent>(_init);
  }

  void _init(InitEvent event, Emitter<PokemonListState> emit) async {
    emit(state.clone());
  }
}
