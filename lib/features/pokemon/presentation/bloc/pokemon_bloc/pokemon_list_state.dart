part of 'pokemon_list_bloc.dart';

abstract class PokemonListState extends Equatable {
  final String? selectedType;

  const PokemonListState({this.selectedType});

  @override
  List<Object?> get props => [selectedType];
}

class PokemonListInitial extends PokemonListState {
  const PokemonListInitial();
}

class PokemonListLoading extends PokemonListState {
  const PokemonListLoading({super.selectedType});
}

class PokemonListFailed extends PokemonListState {
  final String message;

  const PokemonListFailed({required this.message, super.selectedType});

  @override
  List<Object?> get props => [message, selectedType];
}

class PokemonListSuccess extends PokemonListState {
  final List<Pokemon> data;
  final bool hasMore;
  final bool isLoadingMore;

  final String? loadMoreError;
  final String query;

  const PokemonListSuccess({
    required this.data,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.query = '',
    super.selectedType,
  });

  List<Pokemon> get visibleData {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return data;
    return data.where((p) => p.name.contains(q)).toList();
  }

  bool get canPaginate => selectedType == null && query.trim().isEmpty;

  PokemonListSuccess copyWith({
    List<Pokemon>? data,
    bool? hasMore,
    bool? isLoadingMore,
    String? Function()? loadMoreError,
    String? query,
  }) {
    return PokemonListSuccess(
      data: data ?? this.data,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: loadMoreError != null
          ? loadMoreError()
          : this.loadMoreError,
      query: query ?? this.query,
      selectedType: selectedType,
    );
  }

  @override
  List<Object?> get props => [
    data,
    hasMore,
    isLoadingMore,
    loadMoreError,
    query,
    selectedType,
  ];
}
