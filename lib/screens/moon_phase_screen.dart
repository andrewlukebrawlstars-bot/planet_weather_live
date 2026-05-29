
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:math';

class MoonPhaseScreen extends StatefulWidget {

  const MoonPhaseScreen({super.key});

  @override
  State<MoonPhaseScreen> createState() =>
      _MoonPhaseScreenState();
}

class _MoonPhaseScreenState
    extends State<MoonPhaseScreen>
    with SingleTickerProviderStateMixin {

  late String moonEmoji;
  late String moonName;

  String moonrise = '--:--';
  String moonset = '--:--';

  int illumination = 0;
  String nextFullMoon = '--';

  late AnimationController glowController;

  @override
  void initState() {

    super.initState();

    glowController = AnimationController(

      vsync: this,

      duration: const Duration(
        seconds: 3,
      ),
    )

    ..repeat(reverse: true);

    calculateMoonPhase();

    fetchMoonData();
  }

  @override
  void dispose() {

    glowController.dispose();

    super.dispose();
  }

  Future<void> fetchMoonData() async {

    try {

      final url = Uri.parse(

        'https://api.sunrisesunset.io/json?lat=46.77&lng=23.59&date=today',
      );

      final response =
          await http.get(url);

      final data =
          jsonDecode(response.body);

      final results =
          data['results'];

      setState(() {

        moonrise =
            results['moonrise'];

        moonset =
            results['moonset'];
      });

    } catch (_) {}
  }

  void calculateMoonPhase() {

    final now = DateTime.now();

    final days =
        now.difference(
          DateTime(2026, 1, 1),
        ).inDays;

    final phase =
        (days % 29.53) / 29.53;
        final daysUntilFullMoon =
    ((0.5 - phase) * 29.53);

final nextFullMoonDate = now.add(
  Duration(
    days: daysUntilFullMoon < 0
        ? (daysUntilFullMoon + 29.53).round()
        : daysUntilFullMoon.round(),
  ),
);

nextFullMoon =
    '${nextFullMoonDate.day}/${nextFullMoonDate.month}/${nextFullMoonDate.year}';

    illumination =
        (sin(phase * 3.14159) * 100)
            .abs()
            .toInt();

    if (phase < 0.03) {

      moonEmoji = '🌑';
      moonName = 'New Moon';

    } else if (phase < 0.22) {

      moonEmoji = '🌒';
      moonName = 'Waxing Crescent';

    } else if (phase < 0.28) {

      moonEmoji = '🌓';
      moonName = 'First Quarter';

    } else if (phase < 0.47) {

      moonEmoji = '🌔';
      moonName = 'Waxing Gibbous';

    } else if (phase < 0.53) {

      moonEmoji = '🌕';
      moonName = 'Full Moon';

    } else if (phase < 0.72) {

      moonEmoji = '🌖';
      moonName = 'Waning Gibbous';

    } else if (phase < 0.78) {

      moonEmoji = '🌗';
      moonName = 'Last Quarter';

    } else {

      moonEmoji = '🌘';
      moonName = 'Waning Crescent';
    }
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

                        'Moon Phase Live',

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

              AnimatedBuilder(

                animation: glowController,

                builder: (context, child) {

                  return Container(

                    width: 260,

                    height: 260,

                    decoration: BoxDecoration(

                      shape: BoxShape.circle,

                      boxShadow: [

                        BoxShadow(

                          color: Colors.white
                              .withOpacity(0.35),

                          blurRadius:
                              60 +
                              (glowController.value * 40),

                          spreadRadius:
                              20 +
                              (glowController.value * 15),
                        ),
                      ],
                    ),

                    child: Center(

                      child: Text(

                        moonEmoji,

                        style: const TextStyle(

                          fontSize: 180,

                          color: Colors.white,

                          shadows: [

                            Shadow(

                              color: Colors.white,

                              blurRadius: 30,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 40),

              Text(

                moonName,

                style: const TextStyle(

                  fontSize: 34,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              Text(

                'Live lunar phase based on current date.',

                style: TextStyle(

                  fontSize: 16,

                  color: Colors.white
                      .withOpacity(0.7),
                ),
              ),

              const SizedBox(height: 20),

              Text(

                'Moon Illumination: $illumination%',

                style: const TextStyle(
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 10),

Text(
  'Next Full Moon: $nextFullMoon',
  style: const TextStyle(
    fontSize: 18,
  ),
),

              const SizedBox(height: 10),

              Text(

                'Moonrise: $moonrise',

                style: const TextStyle(
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 10),

              Text(

                'Moonset: $moonset',

                style: const TextStyle(
                  fontSize: 18,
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




