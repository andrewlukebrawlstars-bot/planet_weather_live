import 'dart:convert';

import 'package:http/http.dart'
    as http;

class PlanetService {

  static Future<
      Map<String, dynamic>>
      fetchPlanetData({

    required double lat,

    required double lon,

  }) async {

    final url = Uri.parse(

      'https://api.visibleplanets.dev/v3'
      '?latitude=$lat'
      '&longitude=$lon',
    );

    final response =
        await http.get(url);
     
    print(response.body);

return jsonDecode(
    response.body);
  }
}