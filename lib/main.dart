import 'dart:convert';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:particles_flutter/particles_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:camera/camera.dart';
import 'screens/moon_phase_screen.dart';
import 'screens/meteor_shower_screen.dart';
import 'screens/iss_tracker_screen.dart';
import 'screens/real_sky_engine_screen.dart';
import  'screens/live_planet_compare_screen.dart';
import 'moon_ar_screen.dart';


Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();

  const androidSettings =
      AndroidInitializationSettings(
    '@mipmap/ic_launcher',
  );

  const settings =
      InitializationSettings(
    android: androidSettings,
  );

  await notificationsPlugin.initialize(
    settings,
  );

  runApp(
    const PlanetWeatherLiveApp(),
  );
}
final FlutterLocalNotificationsPlugin
    notificationsPlugin =
        FlutterLocalNotificationsPlugin();

class PlanetWeatherLiveApp extends StatelessWidget {
  const PlanetWeatherLiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Planet Weather Live',
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF050712),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C4DFF),
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class Planet {
  final String name;
  final String subtitle;
  final String temperature;
  final String gravity;
  final String atmosphere;
  final String liveFeeling;
  final List<Color> colors;

  const Planet({
    required this.name,
    required this.subtitle,
    required this.temperature,
    required this.gravity,
    required this.atmosphere,
    required this.liveFeeling,
    required this.colors,
  });
}

const planets = <Planet>[
  Planet(
    name: 'Mercury',
    subtitle: 'Extreme heat & frozen nights',
    temperature: '-180°C to 430°C',
    gravity: '0.38 g',
    atmosphere: 'Almost none',
    liveFeeling:
        'Mercury is a world of extremes. The sky would be black, the Sun would look huge, and temperatures would change violently between day and night.',
    colors: [Color(0xFF8D8D8D), Color(0xFFE0E0E0), Color(0xFF424242)],
  ),
  Planet(
    name: 'Venus',
    subtitle: 'Acid clouds & crushing pressure',
    temperature: '~465°C',
    gravity: '0.90 g',
    atmosphere: 'CO2 and sulfuric acid clouds',
    liveFeeling:
        'Venus would feel like standing inside an orange inferno. The air pressure would crush you, and the atmosphere is filled with toxic clouds.',
    colors: [Color(0xFFFFB74D), Color(0xFFFF7043), Color(0xFFFFF176)],
  ),
  Planet(
    name: 'Earth',
    subtitle: 'Blue planet, our home',
    temperature: '~15°C average',
    gravity: '1.00 g',
    atmosphere: 'Nitrogen and oxygen',
    liveFeeling:
        'Earth is the only planet here where you can breathe, hear the wind normally, see oceans, forests, clouds, and a blue sky.',
    colors: [Color(0xFF2196F3), Color(0xFF4CAF50), Color(0xFFFFFFFF)],
  ),
  Planet(
    name: 'Mars',
    subtitle: 'Dust storms & red skies',
    temperature: '~ -63°C average',
    gravity: '0.38 g',
    atmosphere: 'Thin CO2 atmosphere',
    liveFeeling:
        'Mars would feel cold and silent. You would see red deserts, orange skies, weak sunlight, and dust storms covering the horizon.',
    colors: [Color(0xFFFF7043), Color(0xFFBF360C), Color(0xFFFFAB91)],
  ),
  Planet(
    name: 'Jupiter',
    subtitle: 'Giant storms & no surface',
    temperature: '~ -145°C cloud tops',
    gravity: '2.53 g',
    atmosphere: 'Hydrogen and helium',
    liveFeeling:
        'Jupiter has no solid surface. You would fall through endless clouds, lightning, violent winds, and storms larger than Earth.',
    colors: [Color(0xFFFFCC80), Color(0xFF8D6E63), Color(0xFFFFE0B2)],
  ),
  Planet(
    name: 'Saturn',
    subtitle: 'Rings above alien clouds',
    temperature: '~ -178°C',
    gravity: '1.07 g',
    atmosphere: 'Hydrogen and helium',
    liveFeeling:
        'Saturn would look unreal. Its rings would stretch across the sky like a glowing cosmic bridge above golden clouds.',
    colors: [Color(0xFFFFE0B2), Color(0xFFD7CCC8), Color(0xFFFFF3E0)],
  ),
  Planet(
    name: 'Uranus',
    subtitle: 'Ice giant, tilted world',
    temperature: '~ -224°C',
    gravity: '0.89 g',
    atmosphere: 'Hydrogen, helium, methane',
    liveFeeling:
        'Uranus is a pale cyan ice giant. The cold would be extreme, and the planet spins sideways through space.',
    colors: [Color(0xFF80DEEA), Color(0xFF4DD0E1), Color(0xFFE0F7FA)],
  ),
  Planet(
    name: 'Neptune',
    subtitle: 'Supersonic winds',
    temperature: '~ -214°C',
    gravity: '1.14 g',
    atmosphere: 'Hydrogen, helium, methane',
    liveFeeling:
        'Neptune is dark, blue, freezing, and violent. Its winds are among the fastest in the Solar System.',
    colors: [Color(0xFF1E88E5), Color(0xFF0D47A1), Color(0xFF90CAF9)],
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<NasaApod?> apodFuture;
  String searchText = '';

  @override
  void initState() {
    super.initState();
    apodFuture = NasaService.fetchApod();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const StarField(),
          ParticleLayer(
  color: Colors.white.withOpacity(0.35),
  count: 140,
),
          ParticleLayer(color: Colors.white.withOpacity(0.28), count: 55),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Planet Weather Live',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Explore every planet like you are standing there.',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.white.withOpacity(0.72),
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(

  onChanged: (value) {

    setState(() {

      searchText = value;
    });
  },

  decoration: InputDecoration(

    hintText: 'Search planets...',

    prefixIcon: const Icon(
      Icons.search,
    ),

    filled: true,

    fillColor:
        Colors.white.withOpacity(0.08),

    border: OutlineInputBorder(

      borderRadius:
          BorderRadius.circular(22),

      borderSide: BorderSide.none,
    ),
  ),
),

const SizedBox(height: 16),
                      
                        const SpaceWeatherCard(),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const GalaxyScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.travel_explore),
                          label: const Text('Explore Galaxies'),
                          
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            minimumSize: const Size(double.infinity, 54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

FilledButton.icon(

  onPressed: () {

    Navigator.push(

      context,

      MaterialPageRoute(
        builder: (_) =>
            const SolarSystemScreen(),
      ),
    );
  },

  icon: const Icon(
    Icons.blur_circular,
  ),

  label: const Text(
    'Solar System Simulator',
  ),
),
const SizedBox(height: 12),

FilledButton.icon(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SpaceDataCenterScreen(),
      ),
    );
  },
  icon: const Icon(Icons.satellite_alt),
  label: const Text('Space Data Center'),
),
const SizedBox(height: 12),

FilledButton.icon(

  onPressed: () {

    Navigator.push(

      context,

      MaterialPageRoute(
        builder: (_) =>
            const LaunchCenterScreen(),
      ),
    );
  },

  icon: const Icon(
    Icons.rocket_launch,
  ),

  label: const Text(
    'Launch Center',
  ),
),
const SizedBox(height: 12),

FilledButton.icon(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RealSkyEngineScreen(),
      ),
    );
  },
 
  icon: const Icon(Icons.auto_awesome),
  label: const Text('Real Sky Engine V1'),
),
const SizedBox(height: 12),

FilledButton.icon(

  onPressed: () {

    Navigator.push(

      context,

      MaterialPageRoute(
        builder: (_) =>
            const MeteorShowerScreen(),
      ),
    );
  },

  icon: const Icon(Icons.auto_awesome),

  label: const Text(
    'Meteor Shower Tracker',
  ),
),
const SizedBox(height: 12),

FilledButton.icon(

  onPressed: () {

    Navigator.push(

      context,

      MaterialPageRoute(
        builder: (_) =>
            const ISSTrackerScreen(),
      ),
    );
  },

  icon: const Icon(Icons.public),

  label: const Text(
    'ISS Live Tracker',
  ),
),
const SizedBox(height: 12),

FilledButton.icon(

  onPressed: () {

    Navigator.push(

      context,

      MaterialPageRoute(
        builder: (_) =>
            const CameraARScreen(),
      ),
    );
  },

  icon: const Icon(Icons.camera_alt),

  label: const Text(
    'Camera AR Mode',
  ),
),
const SizedBox(height: 12),

FilledButton.icon(

  onPressed: () {

    Navigator.push(

      context,

      MaterialPageRoute(
        builder: (_) =>
            const SkyARScreen(),
      ),
    );
  },

  icon: const Icon(Icons.explore),

  label: const Text(
    'Sky AR Mode',
  ),
),
const SizedBox(height: 12),

FilledButton.icon(

  onPressed: () {

    Navigator.push(

      context,

      MaterialPageRoute(
        builder: (_) =>
            const SkyMapScreen(),
      ),
    );
  },

  icon: const Icon(Icons.public),

  label: const Text(
    'Sky Map Live',
  ),
),
const SizedBox(height: 12),

FilledButton.icon(

  onPressed: () {

    Navigator.push(

      context,

      MaterialPageRoute(
        builder: (_) =>
            const MoonPhaseScreen(),
      ),
    );
  },

  icon: const Icon(Icons.dark_mode),

  label: const Text(
    'Moon Phase Live',
  ),
),
FilledButton.icon(

  onPressed: () {

    Navigator.push(

      context,

      MaterialPageRoute(

        builder: (_) =>
            const LivePlanetCompareScreen(),
      ),
    );
  },

  icon: const Icon(
    Icons.public,
  ),

  label: const Text(
    'Deep Space Live',
  ),
),
                        const SizedBox(height: 18),
                        FutureBuilder<NasaApod?>(
                          future: apodFuture,
                          builder: (context, snapshot) {
                            return NasaApodCard(
                              apod: snapshot.data,
                              loading: snapshot.connectionState ==
                                  ConnectionState.waiting,
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Live Planet Views',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {

  final filteredPlanets = planets
      .where(
        (planet) => planet.name
            .toLowerCase()
            .contains(
              searchText.toLowerCase(),
            ),
      )
      .toList();

  return PlanetCard(
    planet: filteredPlanets[index],
  );
},
                      childCount: planets
    .where(
      (planet) => planet.name
          .toLowerCase()
          .contains(
            searchText.toLowerCase(),
          ),
    )
    .length,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.78,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SpaceWeatherCard extends StatelessWidget {
  const SpaceWeatherCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF311B92), Color(0xFF0D47A1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurpleAccent.withOpacity(0.25),
            blurRadius: 28,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.solar_power, size: 42),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Solar Activity',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Quiet now • Aurora chance low • CME monitor active',
                  style: TextStyle(color: Colors.white.withOpacity(0.76)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NasaApodCard extends StatelessWidget {
  final NasaApod? apod;
  final bool loading;

  const NasaApodCard({
    super.key,
    required this.apod,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: Colors.white.withOpacity(0.08),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome),
              const SizedBox(width: 10),
              const Text(
                'NASA Daily Space',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (loading)
                const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (apod?.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                apod!.imageUrl!,
                height: 170,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            apod?.title ?? 'Loading today\'s cosmic image...',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            apod?.description ??
                'Connect NASA API to show real daily astronomy content.',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }
}

class PlanetCard extends StatelessWidget {
  final Planet planet;

  const PlanetCard({super.key, required this.planet});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PlanetDetailScreen(planet: planet),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          color: Colors.white.withOpacity(0.075),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: Hero(
                  tag: planet.name,
                  child: AnimatedPlanet(
                    colors: planet.colors,
                    size: 92,
                    showRing: planet.name == 'Saturn',
                  ),
                ),
              ),
            ),
            Text(
              planet.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              planet.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlanetDetailScreen extends StatefulWidget {
  final Planet planet;

  const PlanetDetailScreen({super.key, required this.planet});

  @override
  State<PlanetDetailScreen> createState() => _PlanetDetailScreenState();
}

class _PlanetDetailScreenState extends State<PlanetDetailScreen> {
  final FlutterTts flutterTts = FlutterTts();
  final AudioPlayer audioPlayer = AudioPlayer();

  bool isSpeaking = false;

  Future<void> speakPlanet() async {
    setState(() => isSpeaking = true);

    flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => isSpeaking = false);
    });

    try {
      await audioPlayer.play(AssetSource('sounds/space.mp3'));
    } catch (_) {}

    await flutterTts.setLanguage('en-US');
    await flutterTts.setSpeechRate(0.45);
    await flutterTts.setPitch(1.0);
    await flutterTts.speak(widget.planet.liveFeeling);
  }

  @override
  void dispose() {
    flutterTts.stop();
    audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const StarField(),
          ParticleLayer(color: widget.planet.colors.first.withOpacity(0.45), count: 90),
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.2,
                colors: [
                  widget.planet.colors.first.withOpacity(0.34),
                  const Color(0xFF050712),
                ],
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new),
                    ),
                    const Spacer(),
                    const Icon(Icons.sensors, color: Colors.greenAccent),
                    const SizedBox(width: 6),
                    Text(
                      isSpeaking ? 'AI SPEAKING' : 'LIVE SIM',
                      style: TextStyle(
                        color: isSpeaking
                            ? Colors.cyanAccent
                            : Colors.white.withOpacity(0.75),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Center(
                  child: Hero(
                    tag: widget.planet.name,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: isSpeaking
                            ? [
                                BoxShadow(
                                  color: Colors.blueAccent.withOpacity(0.9),
                                  blurRadius: 50,
                                  spreadRadius: 12,
                                ),
                                BoxShadow(
                                  color: Colors.cyanAccent.withOpacity(0.6),
                                  blurRadius: 90,
                                  spreadRadius: 20,
                                ),
                              ]
                            : [],
                      ),
                      child: AnimatedPlanet(
                        colors: widget.planet.colors,
                        size: 230,
                        showRing: widget.planet.name == 'Saturn',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  widget.planet.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  widget.planet.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    StatPill(
                      label: 'Temp',
                      value: widget.planet.temperature,
                      icon: Icons.thermostat,
                    ),
                    StatPill(
                      label: 'Gravity',
                      value: widget.planet.gravity,
                      icon: Icons.speed,
                    ),
                    StatPill(
                      label: 'Atmosphere',
                      value: widget.planet.atmosphere,
                      icon: Icons.cloud,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    color: Colors.white.withOpacity(0.08),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'If you were there...',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.planet.liveFeeling,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.45,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: speakPlanet,
                  icon: Icon(isSpeaking ? Icons.graphic_eq : Icons.volume_up),
                  label: Text(
                    isSpeaking ? 'AI Voice Speaking...' : 'Talk With AI Voice',
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GalaxyScreen extends StatefulWidget {
  const GalaxyScreen({super.key});

  @override
  State<GalaxyScreen> createState() => _GalaxyScreenState();
}

class _GalaxyScreenState extends State<GalaxyScreen> {
  final FlutterTts flutterTts = FlutterTts();
  final AudioPlayer audioPlayer = AudioPlayer();

  Future<void> speakGalaxy(String text) async {
    try {
      await audioPlayer.play(AssetSource('sounds/space.mp3'));
    } catch (_) {}

    await flutterTts.setLanguage('en-US');
    await flutterTts.setSpeechRate(0.43);
    await flutterTts.setPitch(0.95);
    await flutterTts.speak(text);
  }

  @override
  void dispose() {
    flutterTts.stop();
    audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final galaxies = [
      GalaxyItem(
        title: 'Milky Way',
        subtitle: 'Our home galaxy with hundreds of billions of stars.',
        icon: Icons.auto_awesome,
        colors: const [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
        description:
            'The Milky Way is our home galaxy. The Solar System is located in one of its spiral arms, far from the bright galactic center.',
      ),
      GalaxyItem(
        title: 'Andromeda',
        subtitle: 'The nearest major galaxy to the Milky Way.',
        icon: Icons.blur_on,
        colors: const [Color(0xFFB388FF), Color(0xFFFF80AB)],
        description:
            'Andromeda is the nearest major galaxy to us. In the far future, it will slowly merge with the Milky Way.',
      ),
      GalaxyItem(
        title: 'Black Holes',
        subtitle: 'Regions where gravity bends spacetime.',
        icon: Icons.dark_mode,
        colors: const [Color(0xFF000000), Color(0xFF673AB7)],
        description:
            'A black hole is a region of space where gravity is so strong that not even light can escape. Near it, time and space behave in extreme ways.',
      ),
      GalaxyItem(
        title: 'Nebulae',
        subtitle: 'Huge clouds of gas, dust, and newborn stars.',
        icon: Icons.cloud,
        colors: const [Color(0xFFFF4081), Color(0xFF40C4FF)],
        description:
            'Nebulae are giant cosmic clouds. Some are stellar nurseries where new stars are born inside glowing gas and dust.',
      ),
      GalaxyItem(
        title: 'Quasars',
        subtitle: 'Extremely bright galactic cores powered by black holes.',
        icon: Icons.flash_on,
        colors: const [Color(0xFFFFD740), Color(0xFFFF6E40)],
        description:
            'Quasars are among the brightest objects in the universe. They are powered by supermassive black holes feeding on surrounding matter.',
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          const StarField(),
          ParticleLayer(color: Colors.purpleAccent.withOpacity(0.35), count: 100),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF120024),
                  Color(0xFF050712),
                  Color(0xFF001B33),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Galaxy Explorer',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Explore galaxies, nebulae, black holes and cosmic objects.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.72),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 22),
                for (final item in galaxies)
                  GalaxyCard(
                    item: item,
                    onSpeak: () => speakGalaxy(item.description),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GalaxyItem {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final List<Color> colors;

  const GalaxyItem({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.colors,
  });
}

class GalaxyCard extends StatelessWidget {
  final GalaxyItem item;
  final VoidCallback onSpeak;

  const GalaxyCard({super.key, required this.item, required this.onSpeak});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: Colors.white.withOpacity(0.08),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: item.colors.first.withOpacity(0.18),
            blurRadius: 28,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 68,
                width: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: item.colors),
                  boxShadow: [
                    BoxShadow(
                      color: item.colors.first.withOpacity(0.45),
                      blurRadius: 24,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(item.icon, size: 34),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.subtitle,
                      style: TextStyle(color: Colors.white.withOpacity(0.72)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            item.description,
            style: TextStyle(
              color: Colors.white.withOpacity(0.82),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onSpeak,
            icon: const Icon(Icons.volume_up),
            label: const Text('AI Explain'),
          ),
        ],
      ),
    );
  }
}

class ParticleLayer extends StatelessWidget {
  final Color color;
  final int count;

  const ParticleLayer({super.key, required this.color, required this.count});

  @override
  Widget build(BuildContext context) {
    return CircularParticle(
      key: UniqueKey(),
      awayRadius: 120,
      numberOfParticles: count.toDouble(),
      speedOfParticles: 1.2,
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      onTapAnimation: true,
      particleColor: color,
      awayAnimationDuration: const Duration(milliseconds: 600),
      maxParticleSize: 4,
      isRandSize: true,
      isRandomColor: false,
      connectDots: false,
    );
  }
}

class StatPill extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const StatPill({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withOpacity(0.08),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22),
          const SizedBox(height: 10),
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.62))),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class AnimatedPlanet extends StatefulWidget {
  final List<Color> colors;
  final double size;
  final bool showRing;

  const AnimatedPlanet({
    super.key,
    required this.colors,
    required this.size,
    this.showRing = false,
  });

  @override
  State<AnimatedPlanet> createState() => _AnimatedPlanetState();
}

class _AnimatedPlanetState extends State<AnimatedPlanet>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Transform.translate(

  offset: Offset(

    0,

    sin(controller.value * pi * 2) * 6,
  ),

  child: Transform.rotate(

    angle: controller.value * pi * 2,

    child: CustomPaint(

      size: Size(
        widget.size,
        widget.size,
      ),

      painter: PlanetPainter(

        colors: widget.colors,

        showRing: widget.showRing,
      ),
    ),
  ),
);
      },
    );
  }
}

class PlanetPainter extends CustomPainter {
  final List<Color> colors;
  final bool showRing;

  PlanetPainter({required this.colors, required this.showRing});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.38;

    if (showRing) {
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.055
        ..color = Colors.white.withOpacity(0.35);

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(-0.45);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * 1.05,
          height: size.height * 0.35,
        ),
        ringPaint,
      );
      canvas.restore();
    }

    final planetPaint = Paint()
      ..shader = RadialGradient(
        colors: colors,
        center: const Alignment(-0.45, -0.45),
        radius: 1.1,
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, planetPaint);
    final shadowPaint = Paint()

  ..shader = LinearGradient(

    begin: Alignment.centerLeft,

    end: Alignment.centerRight,

    colors: [

      Colors.transparent,

      Colors.black.withOpacity(0.45),
    ],
  ).createShader(

    Rect.fromCircle(
      center: center,
      radius: radius,
    ),
  );

canvas.drawCircle(
  center,
  radius,
  shadowPaint,
);

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = colors.first.withOpacity(0.20)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);

    canvas.drawCircle(center, radius + 4, glow);

    final stripePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.025
      ..color = Colors.white.withOpacity(0.14);

    for (int i = -2; i <= 2; i++) {
      canvas.drawArc(
        Rect.fromCenter(
          center: center.translate(0, i * radius * 0.25),
          width: radius * 1.8,
          height: radius * 0.42,
        ),
        0,
        pi,
        false,
        stripePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant PlanetPainter oldDelegate) => true;
}

class StarField extends StatefulWidget {

  const StarField({super.key});

  @override
  State<StarField> createState() =>
      _StarFieldState();
}

class _StarFieldState
    extends State<StarField>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  @override
  void initState() {

    super.initState();

    controller = AnimationController(

      vsync: this,

      duration: const Duration(
        seconds: 60,
      ),

    )..repeat();
  }

  @override
  void dispose() {

    controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return AnimatedBuilder(

      animation: controller,

      builder: (context, child) {

        return Transform.rotate(

          angle: controller.value * 0.02,

          child: CustomPaint(

            painter: StarPainter(),

            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

class StarPainter extends CustomPainter {
  final Random random = Random(7);

  @override
  void paint(Canvas canvas, Size size) {
    final opacity =
    0.4 + (random.nextDouble() * 0.6);

final paint = Paint()
  ..color =
      Colors.white.withOpacity(opacity);

    for (int i = 0; i < 120; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      final r = random.nextDouble() * 1.4;
      canvas.drawCircle(Offset(dx, dy), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NasaApod {
  final String title;
  final String description;
  final String? imageUrl;

  NasaApod({
    required this.title,
    required this.description,
    required this.imageUrl,
  });
}

class NasaService {
  static Future<NasaApod?> fetchApod() async {
    try {
      final uri = Uri.parse(
        'https://api.nasa.gov/planetary/apod?api_key=DEMO_KEY',
      );

      final response = await http.get(uri).timeout(
            const Duration(seconds: 8),
          );

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final mediaType = data['media_type']?.toString();

      return NasaApod(
        title: data['title']?.toString() ?? 'NASA APOD',
        description: data['explanation']?.toString() ?? '',
        imageUrl: mediaType == 'image' ? data['url']?.toString() : null,
      );
    } catch (_) {
      return null;
    }
  }
}
class SolarSystemScreen extends StatefulWidget {
  const SolarSystemScreen({super.key});

  @override
  State<SolarSystemScreen> createState() => _SolarSystemScreenState();
}

class _SolarSystemScreenState extends State<SolarSystemScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  final orbitPlanets = [
    {'name': 'Mercury', 'radius': 55.0, 'size': 7.0, 'speed': 4.8, 'color': Colors.grey},
    {'name': 'Venus', 'radius': 80.0, 'size': 10.0, 'speed': 3.5, 'color': Colors.orange},
    {'name': 'Earth', 'radius': 110.0, 'size': 11.0, 'speed': 3.0, 'color': Colors.blue},
    {'name': 'Mars', 'radius': 140.0, 'size': 9.0, 'speed': 2.4, 'color': Colors.redAccent},
    {'name': 'Jupiter', 'radius': 180.0, 'size': 20.0, 'speed': 1.4, 'color': Colors.brown},
    {'name': 'Saturn', 'radius': 225.0, 'size': 18.0, 'speed': 1.1, 'color': Colors.amber},
    {'name': 'Uranus', 'radius': 265.0, 'size': 15.0, 'speed': 0.8, 'color': Colors.cyan},
    {'name': 'Neptune', 'radius': 305.0, 'size': 15.0, 'speed': 0.6, 'color': Colors.blueAccent},
  ];

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Planet getPlanetByName(String name) {
    return planets.firstWhere((planet) => planet.name == name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const StarField(),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_new),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Solar System',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 3.5,
                    child: AnimatedBuilder(
                      animation: controller,
                      builder: (context, child) {
                        return Center(
                          child: SizedBox(
                            width: 700,
                            height: 700,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                
                                for (final item in orbitPlanets)
                                  Container(
                                    width: (item['radius'] as double) * 2,
                                    height: (item['radius'] as double) * 2,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.12),
                                      ),
                                    ),
                                  ),

                                Container(
                                  width: 55,
                                  height: 55,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const RadialGradient(
                                      colors: [
                                        Colors.yellow,
                                        Colors.orange,
                                        Colors.deepOrange,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.orange.withOpacity(0.8),
                                        blurRadius: 60,
                                        spreadRadius: 20,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.wb_sunny),
                                ),

                                for (final item in orbitPlanets)
                                  Builder(
                                    builder: (context) {
                                      final radius = item['radius'] as double;
                                      final size = item['size'] as double;
                                      final speed = item['speed'] as double;
                                      final color = item['color'] as Color;
                                      final name = item['name'] as String;

                                      final angle =
                                          controller.value * pi * 2 * speed;

                                      final x = cos(angle) * radius;
                                      final y = sin(angle) * radius;

                                      return Transform.translate(
                                        offset: Offset(x, y),
                                        child: GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    PlanetDetailScreen(
                                                  planet: getPlanetByName(name),
                                                ),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            width: size * 2,
                                            height: size * 2,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: color,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: color.withOpacity(0.6),
                                                  blurRadius: 18,
                                                  spreadRadius: 3,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Pinch to zoom • Tap a planet to explore',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class SpaceDataCenterScreen extends StatefulWidget {
  const SpaceDataCenterScreen({super.key});

  @override
  State<SpaceDataCenterScreen> createState() => _SpaceDataCenterScreenState();
}

class _SpaceDataCenterScreenState extends State<SpaceDataCenterScreen> {
  late Future<Map<String, dynamic>> dataFuture;

  @override
  void initState() {
    super.initState();
    dataFuture = SpaceDataService.fetchAll();
  }

  void refreshData() {
    setState(() {
      dataFuture = SpaceDataService.fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const StarField(),
          ParticleLayer(
            color: Colors.cyanAccent.withOpacity(0.28),
            count: 90,
          ),
          SafeArea(
            child: FutureBuilder<Map<String, dynamic>>(
              future: dataFuture,
              builder: (context, snapshot) {
                final data = snapshot.data;

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new),
                        ),
                        const Expanded(
                          child: Text(
                            'Space Data Center',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: refreshData,
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: CircularProgressIndicator(),
                        ),
                      ),

                    if (snapshot.hasError)
                      Text(
                        'Could not load live space data.',
                        style: TextStyle(
                          color: Colors.redAccent.withOpacity(0.9),
                        ),
                      ),

                    if (data != null) ...[
                      dataCard(
                        title: 'ISS Live Location',
                        icon: Icons.satellite_alt,
                        value:
                            'Lat: ${data['issLat']} • Lon: ${data['issLon']}',
                        subtitle:
                            'International Space Station current position.',
                        color: Colors.cyanAccent,
                      ),

                      dataCard(
                        title: 'Near-Earth Asteroids',
                        icon: Icons.public,
                        value: '${data['asteroidCount']} detected today',
                        subtitle:
                            'Objects listed by NASA NeoWs for today.',
                        color: Colors.orangeAccent,
                      ),

                      dataCard(
                        title: 'Solar Activity',
                        icon: Icons.solar_power,
                        value: '${data['solarEvents']} recent events',
                        subtitle:
                            'NASA DONKI solar flare / space weather activity.',
                        color: Colors.yellowAccent,
                      ),

                      const SizedBox(height: 20),

                      Text(
                        'Tap refresh to update live data.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.65),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget dataCard({
    required String title,
    required IconData icon,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: Colors.white.withOpacity(0.08),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.22),
            blurRadius: 28,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: color.withOpacity(0.18),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.65),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SpaceDataService {
  static Future<Map<String, dynamic>> fetchAll() async {
    final iss = await fetchIss();
    final asteroids = await fetchAsteroids();
    final solar = await fetchSolarEvents();

    return {
      'issLat': iss['lat'],
      'issLon': iss['lon'],
      'asteroidCount': asteroids,
      'solarEvents': solar,
    };
  }

  static Future<Map<String, String>> fetchIss() async {
    try {
      final uri = Uri.parse('http://api.open-notify.org/iss-now.json');
      final response = await http.get(uri).timeout(
            const Duration(seconds: 8),
          );

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final position = data['iss_position'] as Map<String, dynamic>;

      return {
        'lat': position['latitude'].toString(),
        'lon': position['longitude'].toString(),
      };
    } catch (_) {
      return {
        'lat': 'Unavailable',
        'lon': 'Unavailable',
      };
    }
  }

  static Future<int> fetchAsteroids() async {
    try {
      final now = DateTime.now();
      final date =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final uri = Uri.parse(
        'https://api.nasa.gov/neo/rest/v1/feed?start_date=$date&end_date=$date&api_key=DEMO_KEY',
      );

      final response = await http.get(uri).timeout(
            const Duration(seconds: 8),
          );

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['element_count'] ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<int> fetchSolarEvents() async {
    try {
      final now = DateTime.now();
      final start = now.subtract(const Duration(days: 7));

      final startDate =
          '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}';

      final endDate =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final uri = Uri.parse(
        'https://api.nasa.gov/DONKI/FLR?startDate=$startDate&endDate=$endDate&api_key=DEMO_KEY',
      );

      final response = await http.get(uri).timeout(
            const Duration(seconds: 8),
          );

      final data = jsonDecode(response.body) as List<dynamic>;
      return data.length;
    } catch (_) {
      return 0;
    }
  }
}
class LaunchCenterScreen extends StatefulWidget {

  const LaunchCenterScreen({super.key});

  @override
  State<LaunchCenterScreen> createState() =>
      _LaunchCenterScreenState();
}

class _LaunchCenterScreenState
    extends State<LaunchCenterScreen> {

  late Future<List<dynamic>> launchesFuture;

  @override
  void initState() {

    super.initState();

    launchesFuture =
        LaunchService.fetchLaunches();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Stack(

        children: [

          const StarField(),

          ParticleLayer(
            color: Colors.orangeAccent
                .withOpacity(0.35),
            count: 120,
          ),

          SafeArea(

            child: FutureBuilder<List<dynamic>>(

              future: launchesFuture,

              builder: (context, snapshot) {

                final launches =
                    snapshot.data ?? [];

                return ListView(

                  padding:
                      const EdgeInsets.all(20),

                  children: [

                    Row(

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

                            'Launch Center',

                            style: TextStyle(
                              fontSize: 30,
                              fontWeight:
                                  FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    if (snapshot.connectionState ==
                        ConnectionState.waiting)

                      const Center(

                        child:
                            CircularProgressIndicator(),
                      ),

                    for (final launch in launches)

                      launchCard(launch),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget launchCard(dynamic launch) {

    final mission =
        launch['name'] ?? 'Unknown Mission';

    final provider =
        launch['launch_service_provider']
                ?['name'] ??
            'Unknown';

    final location =
        launch['pad']?['location']
                ?['name'] ??
            'Unknown Site';

    final image =
        launch['image'];

    final status =
        launch['status']?['name'] ??
            'Unknown';

    final net =
        launch['net'] ?? '';

    DateTime? launchTime;

    try {

      launchTime =
          DateTime.parse(net).toLocal();

    } catch (_) {}

    final remaining = launchTime != null
        ? launchTime.difference(
            DateTime.now(),
          )
        : null;
        if (remaining != null &&
    remaining.inMinutes <= 20 &&
    !remaining.isNegative) {

  NotificationService
      .showLaunchNotification(

    title: '🚀 Launch Incoming',

    body:
        '$mission launches in ${remaining.inHours}h ${(remaining.inMinutes % 60)}m',
  );
}

    return Container(

      margin:
          const EdgeInsets.only(bottom: 20),

      decoration: BoxDecoration(

        borderRadius:
            BorderRadius.circular(30),

        color:
            Colors.white.withOpacity(0.08),

        border: Border.all(
          color:
              Colors.white.withOpacity(0.12),
        ),
      ),

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          if (image != null)

            ClipRRect(

              borderRadius:
                  const BorderRadius.vertical(
                top: Radius.circular(30),
              ),

              child: Image.network(

                image,

                height: 200,

                width: double.infinity,

                fit: BoxFit.cover,

                errorBuilder:
                    (_, __, ___) =>
                        const SizedBox(),
              ),
            ),

          Padding(

            padding:
                const EdgeInsets.all(18),

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Row(

                  children: [

                    Expanded(

                      child: Text(

                        mission,

                        style:
                            const TextStyle(
                          fontSize: 22,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),

                    Container(

                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),

                      decoration:
                          BoxDecoration(

                        borderRadius:
                            BorderRadius
                                .circular(20),

                        color: status ==
                                'Go for Launch'
                            ? Colors.green
                                .withOpacity(
                                    0.2)
                            : Colors.orange
                                .withOpacity(
                                    0.2),
                      ),

                      child: Text(

                        status,

                        style: TextStyle(

                          color: status ==
                                  'Go for Launch'
                              ? Colors.greenAccent
                              : Colors.orangeAccent,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Text(
                  'Provider: $provider',
                ),

                const SizedBox(height: 6),

                Text(
                  'Launch Site: $location',
                ),

                const SizedBox(height: 14),

                if (remaining != null)

                  Text(

                    remaining.isNegative
                        ? '🚀 Launch Started'
                        : 'T - ${remaining.inHours}h ${(remaining.inMinutes % 60)}m',

                    style: const TextStyle(

                      fontSize: 18,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LaunchService {

  static Future<List<dynamic>>
      fetchLaunches() async {

    try {

      final uri = Uri.parse(

        'https://ll.thespacedevs.com/2.2.0/launch/upcoming/?limit=10',
      );

      final response =
          await http.get(uri).timeout(

        const Duration(seconds: 10),
      );

      final data = jsonDecode(
        response.body,
      );

      return data['results'] ?? [];

    } catch (_) {

      return [];
    }
  }
}
class NotificationService {

  static Future<void> showLaunchNotification({

    required String title,
    required String body,

  }) async {

    const androidDetails =
        AndroidNotificationDetails(

      'launch_channel',

      'Rocket Launches',

      importance: Importance.max,

      priority: Priority.high,
    );

    const details =
        NotificationDetails(
      android: androidDetails,
    );

    await notificationsPlugin.show(

      0,

      title,

      body,

      details,
    );
  }
}
class SkyARScreen extends StatefulWidget {

  const SkyARScreen({super.key});

  @override
  State<SkyARScreen> createState() =>
      _SkyARScreenState();
}

class _SkyARScreenState
    extends State<SkyARScreen> {

  double heading = 0;
  

  @override
  void initState() {

    super.initState();

    FlutterCompass.events?.listen(

      (event) {

        setState(() {

          heading = event.heading ?? 0;
        });
      },
    );
  }

  String getDirection() {

    if (heading >= 315 || heading < 45) {
      return 'North';
    }

    if (heading >= 45 && heading < 135) {
      return 'East';
    }

    if (heading >= 135 && heading < 225) {
      return 'South';
    }

    return 'West';
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Stack(

        children: [

          const StarField(),

          ParticleLayer(

            color: Colors.cyanAccent
                .withOpacity(0.28),

            count: 120,
          ),

          SafeArea(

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

                          'Sky AR Mode',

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

                Transform.rotate(

                  angle: heading *
                      (pi / 180) *
                      -1,

                  child: Container(

                    width: 220,

                    height: 220,

                    decoration: BoxDecoration(

                      shape: BoxShape.circle,

                      border: Border.all(
                        color: Colors.white
                            .withOpacity(0.3),
                      ),
                    ),

                    child: Center(

                      child: Column(

                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,

                        children: [

                          const Icon(

                            Icons.navigation,

                            size: 60,

                            color:
                                Colors.cyanAccent,
                          ),

                          const SizedBox(
                              height: 12),

                          Text(

                            '${heading.toStringAsFixed(0)}°',

                            style:
                                const TextStyle(

                              fontSize: 34,

                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                              height: 8),

                          Text(

                            getDirection(),

                            style:
                                const TextStyle(

                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                Padding(

                  padding:
                      const EdgeInsets.all(20),

                  child: Container(

                    padding:
                        const EdgeInsets.all(
                            18),

                    decoration: BoxDecoration(

                      borderRadius:
                          BorderRadius
                              .circular(28),

                      color: Colors.white
                          .withOpacity(0.08),
                    ),

                    child: Column(

                      children: [

                        const Text(

                          'Detected Sky Objects',

                          style: TextStyle(

                            fontSize: 20,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(
                            height: 18),

                        skyObject(
                          '🪐 Jupiter',
                        ),

                        skyObject(
                          '⭐ Sirius',
                        ),

                        skyObject(
                          '🌙 Moon',
                        ),

                        skyObject(
                          '🌌 Orion',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget skyObject(String name) {

    return Container(

      margin:
          const EdgeInsets.only(bottom: 12),

      padding:
          const EdgeInsets.all(14),

      decoration: BoxDecoration(

        borderRadius:
            BorderRadius.circular(20),

        color:
            Colors.white.withOpacity(0.06),
      ),

      child: Row(

        children: [

          Expanded(
            child: Text(name),
          ),

          const Icon(
            Icons.arrow_forward_ios,
            size: 16,
          ),
        ],
      ),
    );
  }
}
class SkyMapScreen extends StatefulWidget {

  const SkyMapScreen({super.key});

  @override
  State<SkyMapScreen> createState() =>
      _SkyMapScreenState();
}

class _SkyMapScreenState
    extends State<SkyMapScreen> {

  double heading = 0;
  

  @override
  void initState() {

    super.initState();

    FlutterCompass.events?.listen(

      (event) {

        setState(() {

          heading =
              event.heading ?? 0;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Stack(

        children: [

          const StarField(),

          SafeArea(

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

                          'Sky Map Live',

                          style: TextStyle(

                            fontSize: 30,

                            fontWeight:
                                FontWeight
                                    .w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(

                  child: Center(

                    child: Transform.rotate(

                      angle:
                          -heading *
                              pi /
                              180,

                      child: Container(

                        width: 340,

                        height: 340,

                        decoration:
                            BoxDecoration(

                          shape:
                              BoxShape.circle,

                          border: Border.all(

                            color: Colors.white
                                .withOpacity(
                                    0.25),
                          ),
                        ),

                        child: Stack(

                          children: [

                            
                            const Positioned(

                              top: 10,
                              left: 150,

                              child: Text(
                                'N',
                              ),
                            ),

                            const Positioned(

                              bottom: 10,
                              left: 150,

                              child: Text(
                                'S',
                              ),
                            ),

                            const Positioned(

                              top: 150,
                              left: 10,

                              child: Text(
                                'W',
                              ),
                            ),

                            const Positioned(

                              top: 150,
                              right: 10,

                              child: Text(
                                'E',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                Padding(

                  padding:
                      const EdgeInsets.all(20),

                  child: Text(

                    'Move your phone to explore the sky.',

                    style: TextStyle(

                      color: Colors.white
                          .withOpacity(0.65),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget skyPlanet(

    String emoji,
    String name,
    double left,
    double top,

  ) {

    return Positioned(

      left: left,
      top: top,

      child: Column(

        children: [

          Text(
            emoji,
            style: const TextStyle(
              fontSize: 26,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            name,
            style: const TextStyle(
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
class CameraARScreen extends StatefulWidget {

  const CameraARScreen({super.key});

  @override
  State<CameraARScreen> createState() =>
      _CameraARScreenState();
}

class _CameraARScreenState
    extends State<CameraARScreen> {
    

  CameraController? controller;

  @override
  void initState() {

    super.initState();

    initCamera();
  }

  Future<void> initCamera() async {

    final cameras =
        await availableCameras();

    final backCamera =
        cameras.first;

    controller = CameraController(

      backCamera,

      ResolutionPreset.high,

      enableAudio: false,
    );

    await controller!.initialize();

    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {

    controller?.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: controller == null ||
              !controller!.value.isInitialized

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : Stack(

              children: [

                CameraPreview(
                  controller!,
                ),
                Positioned(
  top: 200,
  left: 150,

  child: Column(
    children: [

      Container(
        padding: const EdgeInsets.all(10),

        decoration: BoxDecoration(
          shape: BoxShape.circle,

          color: Colors.white.withOpacity(0.15),

          boxShadow: [
            BoxShadow(
              color: Colors.white.withOpacity(0.8),
              blurRadius: 40,
            ),
          ],
        ),

        child: const Text(
          '🌕',
          style: TextStyle(
            fontSize: 65,
          ),
        ),
      ),

      const SizedBox(
        height: 8,
      ),

      const Text(
        'Moon',
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  ),
),

                SafeArea(

                  child: Column(

                    children: [

                      Padding(

                        padding:
                            const EdgeInsets
                                .all(20),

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

                                color:
                                    Colors.white,
                              ),
                            ),

                            const Expanded(

                              child: Text(

                                'Camera AR Mode',

                                style:
                                    TextStyle(

                                  fontSize: 28,

                                  fontWeight:
                                      FontWeight
                                          .w900,

                                  color:
                                      Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      PositionedObject(
                        left: 90,
                        top: 220,
                        emoji: '🪐',
                        name: 'Saturn',
                      ),

                      PositionedObject(
                        left: 220,
                        top: 300,
                        emoji: '🌙',
                        name: 'Moon',
                      ),

                      PositionedObject(
                        left: 170,
                        top: 150,
                        emoji: '🔴',
                        name: 'Mars',
                      ),

                      const Spacer(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class PositionedObject
    extends StatelessWidget {

  final double left;
  final double top;

  final String emoji;
  final String name;

  const PositionedObject({

    super.key,

    required this.left,
    required this.top,
    required this.emoji,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {

    return Stack(

      children: [

        Positioned(

          left: left,
          top: top,

          child: Column(

            children: [

              Text(
                emoji,
                style: const TextStyle(
                  fontSize: 42,
                ),
              ),

              Container(

                padding:
                    const EdgeInsets.symmetric(

                  horizontal: 10,
                  vertical: 4,
                ),

                decoration: BoxDecoration(

                  color: Colors.black
                      .withOpacity(0.55),

                  borderRadius:
                      BorderRadius.circular(
                          14),
                ),

                child: Text(

                  name,

                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
