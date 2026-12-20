import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/usecases/get_pokemon_by_type.dart';
import 'package:pokedex_app/features/pokemon/domain/usecases/get_pokemon_list.dart';

part 'pokemon_list_event.dart';

part 'pokemon_list_state.dart';

class PokemonListBloc extends Bloc<PokemonListEvent, PokemonListState> {
  final GetPokemonList getPokemonList;
  final GetPokemonByType getPokemonByType;

  String _query = '';

  PokemonListBloc({
    required this.getPokemonList,
    required this.getPokemonByType,
  }) : super(const PokemonListInitial()) {
    on<FetchPokemonList>(onFetchPokemonList, transformer: restartable());
    on<RefreshPokemonList>(onRefreshPokemonList, transformer: restartable());
    on<FilterPokemonList>(onFilterPokemonList, transformer: restartable());
    on<LoadMorePokemonList>(onLoadMorePokemonList, transformer: droppable());
    on<SearchPokemonList>(onSearchPokemonList);
  }

  Future<void> onFetchPokemonList(
    FetchPokemonList event,
    Emitter<PokemonListState> emit,
  ) async {
    emit(PokemonListLoading(selectedType: state.selectedType));
    await _loadFirstPage(emit, type: state.selectedType);
  }

  Future<void> onRefreshPokemonList(
    RefreshPokemonList event,
    Emitter<PokemonListState> emit,
  ) async {
    try {
      await _loadFirstPage(emit, type: state.selectedType);
    } finally {
      event.completer?.complete();
    }
  }

  Future<void> onFilterPokemonList(
    FilterPokemonList event,
    Emitter<PokemonListState> emit,
  ) async {
    if (event.type == state.selectedType) return;
    emit(PokemonListLoading(selectedType: event.type));
    await _loadFirstPage(emit, type: event.type);
  }

  Future<void> onLoadMorePokemonList(
    LoadMorePokemonList event,
    Emitter<PokemonListState> emit,
  ) async {
    final current = state;
    if (current is! PokemonListSuccess ||
        !current.hasMore ||
        !current.canPaginate) {
      return;
    }

    final offset = current.data.length;
    emit(current.copyWith(isLoadingMore: true, loadMoreError: () => null));

    final result = await getPokemonList(PageParams(offset: offset));
    if (emit.isDone) return;

    final latest = state;
    if (latest is! PokemonListSuccess) return;
    if (latest.data.length != offset || !latest.canPaginate) {
      emit(latest.copyWith(isLoadingMore: false));
      return;
    }

    result.fold(
      (failure) => emit(
        latest.copyWith(
          isLoadingMore: false,
          loadMoreError: () => failure.message,
        ),
      ),
      (data) => emit(
        latest.copyWith(
          isLoadingMore: false,
          data: [...latest.data, ...data.items],
          hasMore: data.hasMore,
        ),
      ),
    );
  }

  void onSearchPokemonList(
    SearchPokemonList event,
    Emitter<PokemonListState> emit,
  ) {
    _query = event.query;
    final current = state;
    if (current is PokemonListSuccess) {
      emit(current.copyWith(query: event.query));
    }
  }

  Future<void> _loadFirstPage(
    Emitter<PokemonListState> emit, {
    String? type,
  }) async {
    if (type != null) {
      final result = await getPokemonByType(type);
      if (emit.isDone) return;
      result.fold(
        (failure) => emit(
          PokemonListFailed(message: failure.message, selectedType: type),
        ),
        (data) => emit(
          PokemonListSuccess(
            data: data,
            hasMore: false,
            query: _query,
            selectedType: type,
          ),
        ),
      );
      return;
    }

    final result = await getPokemonList(const PageParams(offset: 0));
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(PokemonListFailed(message: failure.message)),
      (data) => emit(
        PokemonListSuccess(
          data: data.items,
          hasMore: data.hasMore,
          query: _query,
        ),
      ),
    );
  }
}
