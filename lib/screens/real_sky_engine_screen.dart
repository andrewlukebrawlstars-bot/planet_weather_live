
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/astronomy_service.dart';
import 'dart:async';
import 'package:flutter_compass/flutter_compass.dart';

class RealSkyEngineScreen extends StatefulWidget {

  const RealSkyEngineScreen({
    super.key,
  });

  @override
  State<RealSkyEngineScreen>
      createState() =>
          _RealSkyEngineScreenState();
}

class _RealSkyEngineScreenState
    extends State<RealSkyEngineScreen>
    with SingleTickerProviderStateMixin {

  double? latitude;
  double? longitude;
  double heading = 0;
  final random = Random();
  late AnimationController
    starsController;

StreamSubscription<CompassEvent>?
    compassSub;
  String sunRise = '--';
String sunSet = '--';

String moonRise = '--';
String moonSet = '--';

  final objects = [

    // ☀️ Solar System

    SkyObject(
      'Sun',
      '☀️',
      286.13,
      63.87,
    ),

    SkyObject(
      'Moon',
      '🌕',
      134.68,
      13.76,
    ),

    SkyObject(
      'Mercury',
      '⚪',
      310.15,
      -18.12,
    ),

    SkyObject(
      'Venus',
      '🟠',
      250.42,
      -22.51,
    ),

    SkyObject(
      'Mars',
      '🔴',
      120.11,
      24.80,
    ),

    SkyObject(
      'Jupiter',
      '🟤',
      45.33,
      15.18,
    ),

    SkyObject(
      'Saturn',
      '🪐',
      332.82,
      -11.20,
    ),

    SkyObject(
      'Uranus',
      '🔵',
      27.44,
      9.88,
    ),

    SkyObject(
      'Neptune',
      '🔷',
      356.12,
      -3.74,
    ),

    // ⭐ Stars

    SkyObject(
      'Polaris',
      '⭐',
      37.95,
      89.26,
    ),

    SkyObject(
      'Sirius',
      '⭐',
      101.28,
      -16.72,
    ),

    SkyObject(
      'Vega',
      '⭐',
      279.23,
      38.78,
    ),

    SkyObject(
      'Betelgeuse',
      '🔴',
      88.79,
      7.40,
    ),

    SkyObject(
      'Rigel',
      '🔵',
      78.63,
      -8.20,
    ),

    // 🌌 Deep Sky

    SkyObject(
      'Andromeda Galaxy',
      '🌌',
      10.68,
      41.27,
    ),

    SkyObject(
      'Orion Nebula',
      '☁️',
      83.82,
      -5.39,
    ),

    SkyObject(
      'Pleiades',
      '✨',
      56.75,
      24.12,
    ),

    // ⭐ Constellations

    SkyObject(
      'Orion',
      '🏹',
      83.00,
      -1.20,
    ),

    SkyObject(
      'Ursa Major',
      '🐻',
      165.46,
      56.38,
    ),

    SkyObject(
      'Cassiopeia',
      '👑',
      15.00,
      60.00,
    ),
  ];

  @override
  void initState() {
    @override
void dispose() {

  compassSub?.cancel();
   starsController.dispose();
  super.dispose();
}

    super.initState();
    starsController =
    AnimationController(

  vsync: this,

  duration:
      const Duration(
    seconds: 2,
  ),
)

..repeat(reverse: true);

    loadLocation();
    compassSub =
    FlutterCompass.events
        ?.listen((event) {

  setState(() {

    heading =
        event.heading ?? 0;
  });
});
Future<void>
    loadAstronomyData() async {

  final data =
      await AstronomyService
          .getSunMoonData(

    lat: latitude!,

    lon: longitude!,
  );

  setState(() {

    sunRise =
        data['sunrise'];

    sunSet =
        data['sunset'];

    moonRise =
        data['moonrise'];

    moonSet =
        data['moonset'];
  });
}


  }

  Future<void> loadLocation() async {
    Future<void>
    loadAstronomyData() async {

  final data =
      await AstronomyService
          .getSunMoonData(

    lat: latitude!,

    lon: longitude!,
  );

  setState(() {

    sunRise =
        data['sunrise'];

    sunSet =
        data['sunset'];

    moonRise =
        data['moonrise'];

    moonSet =
        data['moonset'];
  });
}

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
    loadAstronomyData();
  }
  


  double degToRad(double deg) {

    return deg * pi / 180;
  }

  double radToDeg(double rad) {

    return rad * 180 / pi;
  }

  double julianDate(
      DateTime date) {

    final utc = date.toUtc();

    final y = utc.year;

    final m = utc.month;

    final d = utc.day +

        (utc.hour +
                utc.minute / 60 +
                utc.second / 3600) /
            24;

    int yy = y;

    int mm = m;

    if (mm <= 2) {

      yy -= 1;

      mm += 12;
    }

    final a =
        (yy / 100).floor();

    final b =
        2 -
        a +
        (a / 4).floor();

    return (365.25 *
                (yy + 4716))
            .floor() +
        (30.6001 *
                (mm + 1))
            .floor() +
        d +
        b -
        1524.5;
  }

  double localSiderealTime(
    DateTime date,
    double lon,
  ) {

    final jd =
        julianDate(date);

    final d =
        jd - 2451545.0;

    double gst =
        280.46061837 +
            360.98564736629 * d;

    gst = gst % 360;

    final lst =
        (gst + lon) % 360;

    return lst < 0
        ? lst + 360
        : lst;
  }

  SkyPosition calculateAltAz(
      SkyObject object) {

    final lat =
        degToRad(latitude!);

    final dec =
        degToRad(object.dec);

    final lst =
        localSiderealTime(
      DateTime.now(),
      longitude!,
    );

    double hourAngle =
        lst - object.ra;

    if (hourAngle < 0) {

      hourAngle += 360;
    }

    final ha =
        degToRad(hourAngle);

    final altitude = asin(

      sin(dec) * sin(lat) +

          cos(dec) *
              cos(lat) *
              cos(ha),
    );

    final azimuth = atan2(

      -sin(ha),

      tan(dec) *
              cos(lat) -
          sin(lat) *
              cos(ha),
    );

    double azDeg =
        radToDeg(azimuth);

    if (azDeg < 0) {

      azDeg += 360;
    }

    return SkyPosition(

      altitude:
          radToDeg(altitude),

      azimuth: azDeg,
    );
  }

  Widget skyMapDot(
      SkyObject object) {

    final pos =
        calculateAltAz(object);

    if (pos.altitude <= 0) {

      return const SizedBox
          .shrink();
    }

    final x =
        (pos.azimuth / 360) *
            320;

    final y =
        320 -
            ((pos.altitude /
                        90) *
                    320);

    double size = 8;

    Color glow =
        Colors.white;

    if (object.name == 'Sun') {

      size = 22;

      glow =
          Colors.orangeAccent;

    } else if (object.name ==
        'Moon') {

      size = 18;

      glow = Colors.white;

    } else if (object.name ==
        'Mars') {

      glow = Colors.redAccent;

      size = 10;

    } else if (object.name ==
        'Jupiter') {

      glow = Colors.orange;

      size = 14;

    } else if (object.name ==
        'Saturn') {

      glow = Colors.amber;

      size = 13;

    } else if (object.name ==
        'Venus') {

      glow =
          Colors.yellowAccent;

      size = 12;
    }

    return Positioned(

      left: x,

      top: y,

      child: Column(

        children: [

          Container(

            width: size,

            height: size,

            decoration:
                BoxDecoration(

              shape:
                  BoxShape.circle,

              color: glow,

              boxShadow: [

                BoxShadow(

                  color:
                      glow.withOpacity(
                          0.8),

                  blurRadius: 18,

                  spreadRadius: 4,
                ),
              ],
            ),
          ),

          const SizedBox(
              height: 4),

          Text(

            object.name,

            style:
                TextStyle(

              fontSize: 9,

              color: Colors.white
                  .withOpacity(
                      0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget skyObjectCard(
      SkyObject object) {

    final pos =
        calculateAltAz(object);

    final visible =
        pos.altitude > 0;

    return Container(

      margin:
          const EdgeInsets.only(
        bottom: 14,
      ),

      padding:
          const EdgeInsets.all(
              18),

      decoration: BoxDecoration(

        borderRadius:
            BorderRadius.circular(
                24),

        color: Colors.white
            .withOpacity(0.07),

        border: Border.all(

          color: visible

              ? Colors.greenAccent
                  .withOpacity(0.5)

              : Colors.white
                  .withOpacity(
                      0.08),
        ),
      ),

      child: Row(

        children: [

          Container(

            width: 18,

            height: 18,

            decoration:
                const BoxDecoration(

              shape:
                  BoxShape.circle,

              color: Colors.white,
            ),
          ),

          const SizedBox(
              width: 16),

          Expanded(

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [

                Text(

                  object.name,

                  style:
                      const TextStyle(

                    fontSize: 20,

                    fontWeight:
                        FontWeight
                            .bold,
                  ),
                ),

                const SizedBox(
                    height: 6),

                Text(

                  visible

                      ? 'Visible now'

                      : 'Below horizon',

                  style: TextStyle(

                    color: visible

                        ? Colors
                            .greenAccent

                        : Colors.white
                            .withOpacity(
                                0.55),
                  ),
                ),

                const SizedBox(
                    height: 6),

                Text(

                  'Alt: ${pos.altitude.toStringAsFixed(1)}°  Az: ${pos.azimuth.toStringAsFixed(1)}°',

                  style: TextStyle(

                    color: Colors
                        .white
                        .withOpacity(
                            0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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

              Color(0xFF02040A),

              Color(0xFF07111F),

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

                            'Real Sky Engine V2',

                            style:
                                TextStyle(

                              fontSize:
                                  28,

                              fontWeight:
                                  FontWeight
                                      .w900,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                        height: 20),

                    Text(

                      'Location: ${latitude!.toStringAsFixed(2)}, ${longitude!.toStringAsFixed(2)}',

                      style: TextStyle(

                        color: Colors
                            .white
                            .withOpacity(
                                0.7),
                      ),
                    ),

                    const SizedBox(
                        height: 20),

                    Container(

                      height: 360,

                      decoration:
                          BoxDecoration(

                        shape:
                            BoxShape.circle,

                        color: Colors
                            .black,

                        border:
                            Border.all(

                          color: Colors
                              .white
                              .withOpacity(
                                  0.15),
                        ),

                        boxShadow: [

                          BoxShadow(

                            color: Colors
                                .blueAccent
                                .withOpacity(
                                    0.08),

                            blurRadius: 40,

                            spreadRadius: 10,
                          ),
                        ],
                      ),

                      child: Stack(

                        children: [
                          
for (int i = 0; i < 120; i++)

  AnimatedBuilder(

    animation:
        starsController,

    builder:
        (context, child) {

      final glow =
    0.3 +
        (0.7 *
            starsController
                .value);

      return Positioned(

        left:
            random.nextDouble() *
                340,

        top:
            random.nextDouble() *
                340,

        child: Container(

          width:
              random.nextDouble() *
                  2.5,

          height:
              random.nextDouble() *
                  2.5,

          decoration:
              BoxDecoration(

            shape:
                BoxShape.circle,

            color: Colors.white
                .withOpacity(
                    glow),

            boxShadow: [

              BoxShadow(

                color: Colors
                    .white
                    .withOpacity(
                        glow),

                blurRadius: 6,
              ),
            ],
          ),
        ),
      );
    },
  ),


                          Align(
  alignment:
      Alignment.topCenter,
  child: Padding(
    padding:
        const EdgeInsets.all(12),
    child: Text(
      'N',
      style: TextStyle(
        color:
            Colors.cyanAccent,
        fontSize: 20,
        fontWeight:
            FontWeight.bold,
      ),
    ),
  ),
),

                          Transform.rotate(


  angle:
      -heading * pi / 180,

  child: Stack(

    children: [

      for (final object
          in objects)

        skyMapDot(object),
    ],
  ),
),
                        ],
                      ),
                    ),
                    
Container(

  padding:
      const EdgeInsets.all(20),

  decoration: BoxDecoration(

    borderRadius:
        BorderRadius.circular(
            24),

    color: Colors.white
        .withOpacity(0.05),
  ),

  child: Column(

    crossAxisAlignment:
        CrossAxisAlignment
            .start,

    children: [

      const Text(

        'Live Astronomy',

        style: TextStyle(

          fontSize: 24,

          fontWeight:
              FontWeight.bold,
        ),
      ),

      const SizedBox(
          height: 20),

      Text(
        '☀️ Sunrise: $sunRise',
      ),

      Text(
        '🌇 Sunset: $sunSet',
      ),

      const SizedBox(
          height: 12),

      Text(
        '🌕 Moonrise: $moonRise',
      ),

      Text(
        '🌑 Moonset: $moonSet',
      ),
    ],
  ),
),



                    const SizedBox(
                        height: 24),

                    for (final object
                        in objects)

                      skyObjectCard(
                          object),
                  ],
                ),
        ),
      ),
    );
  }
}

class SkyObject {

  final String name;

  final String emoji;

  final double ra;

  final double dec;

  SkyObject(

    this.name,

    this.emoji,

    this.ra,

    this.dec,
  );
}

class SkyPosition {

  final double altitude;

  final double azimuth;

  SkyPosition({

    required this.altitude,

    required this.azimuth,
  });
}



