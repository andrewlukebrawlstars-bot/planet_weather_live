
import 'dart:async';
import 'dart:convert';
import '../services/planet_service.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart'
    as http;


class LivePlanetCompareScreen
    extends StatefulWidget {

  const LivePlanetCompareScreen({
    super.key,
  });

  @override
  State<LivePlanetCompareScreen>
      createState() =>
          _LivePlanetCompareScreenState();
}

class _LivePlanetCompareScreenState
    extends State<
        LivePlanetCompareScreen> {

  double? latitude;
  double? longitude;

  Timer? refreshTimer;

  final List<Map<String, dynamic>>
      liveObjects = [];

  @override
  void initState() {

    super.initState();

    loadLocation();

    refreshTimer = Timer.periodic(

      const Duration(
        seconds: 30,
      ),

      (_) {

        loadLiveAstronomy();
      },
    );
  }

  @override
  void dispose() {

    refreshTimer?.cancel();

    super.dispose();
  }

  Future<void> loadLocation() async {

    await Geolocator
        .requestPermission();

    final pos =
        await Geolocator
            .getCurrentPosition(

      desiredAccuracy:
          LocationAccuracy.high,
    );

    setState(() {

      latitude = pos.latitude;

      longitude = pos.longitude;
    });

    loadLiveAstronomy();
  }

  Future<void>
      loadLiveAstronomy() async {

    if (latitude == null ||
        longitude == null) {

      return;
    }

    try {

      final url = Uri.parse(

        'https://api.sunrisesunset.io/json'
        '?lat=$latitude'
        '&lng=$longitude'
        '&date=today',
      );

      final response =
          await http.get(url);

      final data =
          jsonDecode(response.body);

      final results =
          data['results'];
          final planets =
    await PlanetService
        .fetchPlanetData(

  lat: latitude!,

  lon: longitude!,
);


      setState(() {

        liveObjects.clear();

        liveObjects.addAll([

          {
            'name': 'Sun',
            'emoji': '☀️',
            'rise':
                results['sunrise'],
            'set':
                results['sunset'],
            'status':
                'Live Solar Data',
          },

          {
            'name': 'Moon',
            'emoji': '🌕',
            'rise':
                results['moonrise'],
            'set':
                results['moonset'],
            'status':
                'Live Lunar Data',
          },

          {
            'name': 'Mercury',
            'emoji': '⚪',
            'rise':
    '${planets['data'][2]['altitude'].toStringAsFixed(1)}° Alt',

'set':
    '${planets['data'][2]['azimuth'].toStringAsFixed(1)}° Az',
            'status':
                'Tracking Planet',
          },

          {
            'name': 'Venus',
            'emoji': '🟠',
            'rise': '--',
            'set': '--',
            'status':
                'Tracking Planet',
          },

          {
            'name': 'Mars',
            'emoji': '🔴',
            'rise': '--',
            'set': '--',
            'status':
                'Tracking Planet',
          },

          {
            'name': 'Jupiter',
            'emoji': '🟤',
            'rise': '--',
            'set': '--',
            'status':
                'Tracking Planet',
          },

          {
            'name': 'Saturn',
            'emoji': '🪐',
            'rise': '--',
            'set': '--',
            'status':
                'Tracking Planet',
          },

          {
            'name':
                'Andromeda Galaxy',
            'emoji': '🌌',
            'rise': '--',
            'set': '--',
            'status':
                'Deep Sky Object',
          },

          {
            'name': 'Orion',
            'emoji': '🏹',
            'rise': '--',
            'set': '--',
            'status':
                'Constellation',
          },
        ]);
      });

    } catch (_) {}
  }

  @override
  Widget build(
      BuildContext context) {

    final ready =
        latitude != null &&
            longitude != null;

    return Scaffold(

      body: Container(

        decoration:
            const BoxDecoration(

          gradient:
              LinearGradient(

            colors: [

              Color(0xFF030712),

              Color(0xFF08111F),

              Color(0xFF000000),
            ],

            begin:
                Alignment.topCenter,

            end: Alignment
                .bottomCenter,
          ),
        ),

        child: SafeArea(

          child: !ready

              ? const Center(
                  child:
                      CircularProgressIndicator(),
                )

              : ListView(

                  padding:
                      const EdgeInsets
                          .all(20),

                  children: [

                    Row(

                      children: [

                        IconButton(

                          onPressed: () {

                            Navigator.pop(
                                context);
                          },

                          icon:
                              const Icon(
                            Icons
                                .arrow_back_ios_new,
                          ),
                        ),

                        const Expanded(

                          child: Text(

                            'Live Planet Center',

                            style:
                                TextStyle(

                              fontSize:
                                  30,

                              fontWeight:
                                  FontWeight
                                      .w900,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                        height: 12),

                    Text(

                      'Current Location: '
                      '${latitude!.toStringAsFixed(2)}, '
                      '${longitude!.toStringAsFixed(2)}',

                      style: TextStyle(

                        color: Colors
                            .white
                            .withOpacity(
                                0.7),
                      ),
                    ),

                    const SizedBox(
                        height: 24),

                    for (final object
                        in liveObjects)

                      Container(

                        margin:
                            const EdgeInsets
                                .only(
                          bottom: 16,
                        ),

                        padding:
                            const EdgeInsets
                                .all(20),

                        decoration:
                            BoxDecoration(

                          borderRadius:
                              BorderRadius
                                  .circular(
                                      24),

                          color: Colors
                              .white
                              .withOpacity(
                                  0.05),

                          border:
                              Border.all(

                            color: Colors
                                .white
                                .withOpacity(
                                    0.08),
                          ),
                        ),

                        child: Row(

                          children: [

                            Text(

                              object[
                                      'emoji']
                                  as String,

                              style:
                                  const TextStyle(
                                fontSize:
                                    44,
                              ),
                            ),

                            const SizedBox(
                                width: 18),

                            Expanded(

                              child:
                                  Column(

                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [

                                  Text(

                                    object[
                                            'name']
                                        as String,

                                    style:
                                        const TextStyle(

                                      fontSize:
                                          24,

                                      fontWeight:
                                          FontWeight
                                              .bold,
                                    ),
                                  ),

                                  const SizedBox(
                                      height:
                                          10),

                                  Text(

                                    'Rise: ${object['rise']}',

                                    style:
                                        const TextStyle(
                                      fontSize:
                                          16,
                                    ),
                                  ),

                                  Text(

                                    'Set: ${object['set']}',

                                    style:
                                        const TextStyle(
                                      fontSize:
                                          16,
                                    ),
                                  ),

                                  const SizedBox(
                                      height:
                                          8),

                                  Text(

                                    object[
                                            'status']
                                        as String,

                                    style:
                                        TextStyle(

                                      color: Colors
                                          .cyanAccent
                                          .withOpacity(
                                              0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

