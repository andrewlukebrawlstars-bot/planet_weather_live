
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ISSTrackerScreen
    extends StatefulWidget {

  const ISSTrackerScreen({
    super.key,
  });

  @override
  State<ISSTrackerScreen>
      createState() =>
          _ISSTrackerScreenState();
}

class _ISSTrackerScreenState
    extends State<ISSTrackerScreen> {

  String latitude = '--';
  String longitude = '--';

  Future<void> fetchISS() async {

    try {

      final url = Uri.parse(
        'https://api.wheretheiss.at/v1/satellites/25544',
      );

      final response =
          await http.get(url);

      final data =
          jsonDecode(response.body);

      setState(() {

        latitude =
            data['latitude']
                .toStringAsFixed(2);

        longitude =
            data['longitude']
                .toStringAsFixed(2);
      });

    } catch (_) {}
  }

  @override
  void initState() {

    super.initState();

    fetchISS();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(

          gradient: LinearGradient(

            colors: [

              Color(0xFF050816),

              Color(0xFF0B1028),

              Color(0xFF000000),
            ],

            begin: Alignment.topLeft,

            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(

          child: Column(

            children: [

              Padding(

                padding:
                    const EdgeInsets.all(20),

                child: Row(

                  children: [

                    IconButton(

                      onPressed: () {

                        Navigator.pop(
                            context);
                      },

                      icon: const Icon(
                        Icons
                            .arrow_back_ios_new,
                      ),
                    ),

                    const Expanded(

                      child: Text(

                        'ISS Live Tracker',

                        style: TextStyle(

                          fontSize: 30,

                          fontWeight:
                              FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              const Text(

                '🛰️',

                style: TextStyle(
                  fontSize: 140,
                ),
              ),

              const SizedBox(height: 30),

              Text(

                'Latitude: $latitude°',

                style: const TextStyle(
                  fontSize: 22,
                ),
              ),

              const SizedBox(height: 12),

              Text(

                'Longitude: $longitude°',

                style: const TextStyle(
                  fontSize: 22,
                ),
              ),

              const SizedBox(height: 30),

              FilledButton.icon(

                onPressed: fetchISS,

                icon: const Icon(
                  Icons.refresh,
                ),

                label: const Text(
                  'Refresh ISS Position',
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

