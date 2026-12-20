class ApiConstants {
  const ApiConstants._();

  static const baseUrl = "https://pokeapi.co/api/v2/";
  static const pageLimit = 20;

  static const maxSpeciesId = 10000;

  static String artworkUrl(int id) =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';

  static const types = <String>[
    'normal', 'fire', 'water', 'grass', 'electric', 'ice',
    'fighting', 'poison', 'ground', 'flying', 'psychic', 'bug',
    'rock', 'ghost', 'dragon', 'dark', 'steel', 'fairy',
  ];
}