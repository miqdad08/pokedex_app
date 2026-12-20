import 'package:go_router/go_router.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';

import '../../features/pokemon/presentation/pages/pokemon_detail_page.dart';
import '../../features/pokemon/presentation/pages/pokemon_list_page.dart';

class AppRoutes {
  static final GoRouter router = GoRouter(
    routes: [
      ///Pokemon
      GoRoute(
        path: '/${PokemonListPage.routeName}',
        name: PokemonListPage.routeName,
        builder: (context, state) {
          return const PokemonListPage();
        },
      ),
      GoRoute(
        path: '/${PokemonDetailPage.routeName}',
        name: PokemonDetailPage.routeName,
        builder: (context, state) {
          return PokemonDetailPage(pokemon: state.extra! as Pokemon);
        },
      ),
    ],
    initialLocation: '/${PokemonListPage.routeName}',
    debugLogDiagnostics: true,
  );
}
