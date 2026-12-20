import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex_app/core/constants/api_constants.dart';
import 'package:pokedex_app/core/di/injection.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/core/theme/app_theme.dart';
import 'package:pokedex_app/core/utils/extensions.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_image.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/stat_bar.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/state_views.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/type_chip.dart';

import '../bloc/pokemon_detail_bloc/pokemon_detail_bloc.dart';

class PokemonDetailPage extends StatelessWidget {
  const PokemonDetailPage({required this.pokemon, super.key});

  static const routeName = 'pokemon-detail';

  final Pokemon pokemon;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PokemonDetailBloc>()..add(FetchPokemonDetail(id: pokemon.id)),
      child: _DetailView(pokemon: pokemon),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.pokemon});
  final Pokemon pokemon;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PokemonDetailBloc, PokemonDetailState>(
      builder: (context, state) {
        final loaded = state is PokemonDetailSuccess ? state.data : null;
        final colors = AppColors.ofType(loaded?.primaryType);

        return Scaffold(
          backgroundColor: AppColors.surface,
          body: Column(
            children: [
              _Header(pokemon: pokemon, colors: colors),
              const SizedBox(height: 20),
              Text(pokemon.name.capitalize, style: AppTheme.heading(30)),
              Expanded(
                child: switch (state) {
                  PokemonDetailSuccess(:final data) => _DetailContent(detail: data, colors: colors),
                  PokemonDetailFailed(:final message) => ErrorView(
                    message: message,
                    onRetry: () => context
                        .read<PokemonDetailBloc>()
                        .add(FetchPokemonDetail(id: pokemon.id)),
                  ),
                // Initial & Loading. State pakai abstract class, jadi wajib ada default (_).
                  _ => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.pokemon, required this.colors});

  final Pokemon pokemon;
  final TypeColors colors;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton.filled(
                    tooltip: 'Kembali',
                    onPressed: () => context.pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.textPrimary,
                      fixedSize: const Size(44, 44),
                    ),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  ),
                  Text(
                    pokemon.id.dexNumber,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.foreground),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: 188,
                height: 188,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.65),
                  shape: BoxShape.circle,
                ),
                child: Hero(
                  tag: pokemonHeroTag(pokemon.id),
                  child: PokemonImage(url: pokemon.imageUrl, size: 160, iconColor: colors.accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.detail, required this.colors});

  final PokemonDetail detail;
  final TypeColors colors;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          if (detail.genus != null) ...[
            const SizedBox(height: 4),
            Text(detail.genus!, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: detail.types.map((t) => TypeChip(t, large: true)).toList(),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                indicator: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                splashBorderRadius: BorderRadius.circular(10),
                labelColor: AppColors.textPrimary,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                tabs: const [Tab(text: 'Tentang'), Tab(text: 'Stats'), Tab(text: 'Evolusi')],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _AboutTab(detail: detail),
                _StatsTab(detail: detail, colors: colors),
                _EvolutionTab(detail: detail, colors: colors),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutTab extends StatelessWidget {
  const _AboutTab({required this.detail});
  final PokemonDetail detail;

  String _format(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (detail.description != null) ...[
          Text(
            detail.description!,
            style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF3B3E44)),
          ),
          const SizedBox(height: 16),
        ],
        Row(
          children: [
            Expanded(child: _InfoBox(label: 'Tinggi', value: '${_format(detail.heightMeters)} m')),
            const SizedBox(width: 12),
            Expanded(child: _InfoBox(label: 'Berat', value: '${_format(detail.weightKg)} kg')),
          ],
        ),
        const SizedBox(height: 16),
        const Text('Abilities', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: detail.abilities.map((a) {
            final label = a.isHidden ? '${a.name.capitalize} (hidden)' : a.name.capitalize;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(label, style: const TextStyle(fontSize: 13)),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFECECEF)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _StatsTab extends StatelessWidget {
  const _StatsTab({required this.detail, required this.colors});
  final PokemonDetail detail;
  final TypeColors colors;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final stat in detail.stats)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: StatBar(label: statLabel(stat.name), value: stat.value, color: colors.accent),
          ),
        const Divider(color: Color(0xFFECECEF)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            Text('${detail.totalStats}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }
}

class _EvolutionTab extends StatelessWidget {
  const _EvolutionTab({required this.detail, required this.colors});
  final PokemonDetail detail;
  final TypeColors colors;

  void _open(BuildContext context, EvolutionStage stage) {
    if (stage.id == detail.id) return;
    final pokemon = Pokemon(
      id: stage.id,
      name: stage.name,
      url: '${ApiConstants.baseUrl}pokemon/${stage.id}/',
    );
    context.pushReplacementNamed(PokemonDetailPage.routeName, extra: pokemon);
  }

  @override
  Widget build(BuildContext context) {
    final stages = detail.evolutions;
    if (stages.length < 2) {
      return const Center(
        child: Text('Pokémon ini tidak berevolusi.', style: TextStyle(color: AppColors.textSecondary)),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 16,
          children: [
            for (var i = 0; i < stages.length; i++) ...[
              if (i > 0) _EvolutionArrow(minLevel: stages[i].minLevel),
              _EvolutionStageTile(
                stage: stages[i],
                isCurrent: stages[i].id == detail.id,
                colors: colors,
                onTap: () => _open(context, stages[i]),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _EvolutionArrow extends StatelessWidget {
  const _EvolutionArrow({required this.minLevel});
  final int? minLevel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.arrow_forward, size: 20, color: AppColors.textSecondary),
        if (minLevel != null)
          Text('Lv. $minLevel', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _EvolutionStageTile extends StatelessWidget {
  const _EvolutionStageTile({
    required this.stage,
    required this.isCurrent,
    required this.colors,
    required this.onTap,
  });

  final EvolutionStage stage;
  final bool isCurrent;
  final TypeColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.background,
                shape: BoxShape.circle,
                border: isCurrent ? Border.all(color: colors.accent, width: 2) : null,
              ),
              child: PokemonImage(url: stage.imageUrl, size: 56, iconColor: colors.accent),
            ),
            const SizedBox(height: 6),
            Text(stage.name.capitalize, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}