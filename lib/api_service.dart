import 'dart:convert';
import 'package:http/http.dart' as http;
import 'model.dart'; 

class ApiService {
  final String baseUrl = "https://pokeapi.co/api/v2";


  final Map<String, PokemonDetail> _detailCache = {};


  Future<List<PokemonDetail>> fetchPokemonList({int limit = 20, int offset = 0}) async {
    final response = await http.get(
      Uri.parse("$baseUrl/pokemon?limit=$limit&offset=$offset"),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List results = data["results"];
      return results.map((json) => PokemonDetail.fromJson(json)).toList();
    } else {
      throw Exception(
        "Failed to load Pokémon list (Status: ${response.statusCode})\n${response.body}",
      );
    }
  }

  
  Future<PokemonDetail> fetchPokemonDetail(String idOrName) async {

    if (_detailCache.containsKey(idOrName)) {
      return _detailCache[idOrName]!;
    }

    final response = await http.get(
      Uri.parse("$baseUrl/pokemon/$idOrName"),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final detail = PokemonDetail.fromJson(data);

   
      _detailCache[idOrName] = detail;

      return detail;
    } else {
      throw Exception(
        "Failed to load Pokémon detail (Status: ${response.statusCode})\n${response.body}",
      );
    }
  }
}
