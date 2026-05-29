
import 'dart:convert';

import 'package:http/http.dart'
    as http;

class AstronomyService {

  static Future<Map<String,
      dynamic>> getSunMoonData({

    required double lat,

    required double lon,

  }) async {

    final url = Uri.parse(

      'https://api.sunrisesunset.io/json'
      '?lat=$lat'
      '&lng=$lon'
      '&date=today',
    );

    final response =
        await http.get(url);

    final data =
        jsonDecode(response.body);

    return data;
  }
}

