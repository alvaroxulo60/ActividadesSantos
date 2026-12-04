import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../model/hero_item.dart';

class HeroApiService {
  HeroApiService({http.Client? client, String? projectUrl, String? publishableKey})
      : _client = client ?? http.Client(),
        projectUrl = projectUrl ?? const String.fromEnvironment('SUPABASE_URL'),
        publishableKey = publishableKey ??
            const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  final http.Client _client;
  final String projectUrl;
  final String publishableKey;

  // RETO UD3 A1: GET HTTPS, cabeceras, estado, lista JSON y HeroItem.fromJson.
  Future<List<HeroItem>> fetchCatalog() async {
    if(projectUrl.isEmpty || publishableKey.isEmpty){
      throw StateError('Faltan SUPABASE_URL o SUPABASE_PUBLISHABLE_KEY');
    }

    final baseUrl = projectUrl.endsWith("/")
    ? projectUrl.substring(0, projectUrl.length -1)
        : projectUrl;


    final uri = Uri.parse("$baseUrl/rest/v1/hero_extras").replace(
      queryParameters: {
        'select' : 'hero_id,nombre,imagen_url,estadisticas,team,extra_info',
        'order' : 'nombre.asc,hero_id.asc'
      }
    );

    final response = await _client.get(
      uri,
      headers: {
        'apikey': publishableKey,
        'Accept': 'application/json'
      }
    );

    if(response.statusCode != 200){
      throw HttpException("Error al cargar el catalogo (HTTP ${response.statusCode}",
      uri: uri);
    }

    final decodedBody = utf8.decode(response.bodyBytes);
    final decodedJson = jsonDecode(decodedBody);

    if (decodedJson is! List) {
      throw const FormatException('La respuesta de Supabase no es una lista JSON');
    }

    return decodedJson
        .map((item) => HeroItem.fromJson(item as Map<String, dynamic>))
        .toList();

  }

  void close() => _client.close();
}
