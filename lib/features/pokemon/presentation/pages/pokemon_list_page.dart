import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/core/di/injection.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/core/theme/app_theme.dart';
import 'package:pokedex_app/core/utils/extensions.dart';
import 'package:pokedex_app/features/pokemon/presentation/pages/pokemon_detail_page.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_card.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/state_views.dart';

import '../bloc/pokemon_bloc/pokemon_list_bloc.dart';

class PokemonListPage extends StatelessWidget {
  const PokemonListPage({super.key});

  static const routeName = 'pokemon-list';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PokemonListBloc>()..add(const FetchPokemonList()),
      child: const _PokemonListView(),
    );
  }
}

class _PokemonListView extends StatefulWidget {
  const _PokemonListView();

  @override
  State<_PokemonListView> createState() => _PokemonListViewState();
}

class _PokemonListViewState extends State<_PokemonListView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Muat halaman berikutnya saat sisa scroll < 400 px.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 400) {
      context.read<PokemonListBloc>().add(const LoadMorePokemonList());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Header(),
            _SearchField(controller: _searchController),
            const SizedBox(height: 12),
            const _TypeFilter(),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<PokemonListBloc, PokemonListState>(
                builder: _buildBody,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PokemonListState state) {
    final bloc = context.read<PokemonListBloc>();

    if (state is PokemonListFailed) {
      return ErrorView(
        message: state.message,
        onRetry: () => bloc.add(const FetchPokemonList()),
      );
    }
    if (state is! PokemonListSuccess) return const ShimmerList();

    final items = state.visibleData;
    if (items.isEmpty) return const EmptyView();

    final showFooter = state.canPaginate && (state.hasMore || state.loadMoreError != null);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () {
        final completer = Completer<void>();
        bloc.add(RefreshPokemonList(completer: completer));
        return completer.future;
      },
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        itemCount: items.length + (showFooter ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return _ListFooter(
              error: state.loadMoreError,
              onRetry: () => bloc.add(const LoadMorePokemonList()),
            );
          }
          final pokemon = items[index];
          return PokemonCard(
            pokemon: pokemon,
            onTap: () => context.pushNamed(PokemonDetailPage.routeName, extra: pokemon),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pokédex', style: AppTheme.heading(32)),
          const SizedBox(height: 4),
          const Text(
            'Cari Pokémon berdasarkan nama atau tipe',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PokemonListBloc>();
    const radius = BorderRadius.all(Radius.circular(14));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          controller: controller,
          onChanged: (q) => bloc.add(SearchPokemonList(query: q)),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Cari nama Pokémon',
            prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
              tooltip: 'Hapus pencarian',
              icon: const Icon(Icons.close),
              onPressed: () {
                controller.clear();
                bloc.add(const SearchPokemonList(query: ''));
              },
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            enabledBorder: const OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeFilter extends StatelessWidget {
  const _TypeFilter();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PokemonListBloc>();
    const options = <String?>[null, ...ApiConstants.types];

    return BlocSelector<PokemonListBloc, PokemonListState, String?>(
      selector: (state) => state.selectedType,
      builder: (context, selected) => SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: options.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final type = options[index];
            final isSelected = type == selected;
            return ChoiceChip(
              label: Text(type?.capitalize ?? 'Semua'),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) => bloc.add(FilterPokemonList(type: type)),
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
              shape: const StadiumBorder(),
              labelStyle: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.error, required this.onRetry});

  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return Center(
        child: TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Gagal memuat. Coba lagi'),
        ),
      );
    }
    return const SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primary),
          ),
          SizedBox(width: 10),
          Text('Memuat lebih banyak…', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}