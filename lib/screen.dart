
import 'package:flutter/material.dart';
import 'model.dart';
import 'api_service.dart';
import 'package:fl_chart/fl_chart.dart';

class PokemonCardScreen extends StatefulWidget {
  const PokemonCardScreen({super.key});

  @override
  State<PokemonCardScreen> createState() => _PokemonCardScreenState();
}

class _PokemonCardScreenState extends State<PokemonCardScreen>
    with SingleTickerProviderStateMixin {
  int currentId = 1;
  late Future<PokemonDetail> futurePokemon;
  late AnimationController _tapController;
  late Animation<double> _scaleAnimation;
  String _swipeDirection = 'none'; // 'left', 'right', or 'none'

  @override
  void initState() {
    super.initState();
    futurePokemon = ApiService().fetchPokemonDetail("$currentId");
    // Tap scale animation setup
    _tapController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _tapController, curve: Curves.easeInOut),
    );
    _tapController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _tapController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  void loadNextPokemon() {
    setState(() {
      _swipeDirection = 'left'; // Next: slide from right
      currentId++;
      futurePokemon = ApiService().fetchPokemonDetail("$currentId");
    });
  }

  void loadPreviousPokemon() {
    if (currentId > 1) {
      setState(() {
        _swipeDirection = 'right'; // Previous: slide from left
        currentId--;
        futurePokemon = ApiService().fetchPokemonDetail("$currentId");
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You are already at the first Pokémon!"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pokémon Card",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color.fromARGB(255, 5, 19, 43),
        centerTitle: true,
      ),
      backgroundColor: Colors.blueAccent,
      body: Center(
        child: FutureBuilder<PokemonDetail>(
          future: futurePokemon,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const FadeTransition(
                opacity: AlwaysStoppedAnimation<double>(1.0),
                child: CircularProgressIndicator(color: Colors.white),
              );
            } else if (snapshot.hasError) {
              return Text("Error: ${snapshot.error}",
                  style: const TextStyle(color: Colors.white));
            } else if (!snapshot.hasData) {
              return const Text("No data",
                  style: TextStyle(color: Colors.white));
            }

            final pokemon = snapshot.data!;

            // Slide offset based on direction
            final Offset slideOffset = _swipeDirection == 'left'
                ? const Offset(-1.0, 0) // Out to left for next
                : _swipeDirection == 'right'
                    ? const Offset(1.0, 0) // Out to right for previous
                    : Offset.zero;

            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: slideOffset,
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                );
              },
              child: GestureDetector(
                key: ValueKey(pokemon.id), // Triggers animation on ID change
                onTap: () {
                  _tapController.forward(); // Scale animation
                  Future.delayed(const Duration(milliseconds: 75), () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            PokemonDetailsScreen(pokemon: pokemon),
                      ),
                    );
                  });
                },
                onHorizontalDragEnd: (details) {
                  if (details.primaryVelocity! > 0) {
                    loadPreviousPokemon();
                  } else if (details.primaryVelocity! < 0) {
                    loadNextPokemon();
                  }
                },
                child: AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        height: 470,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            colors: [
                              Color.fromARGB(255, 20, 62, 116),
                              Color.fromARGB(255, 72, 182, 250)
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Align(
                              alignment: Alignment.topRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "#${pokemon.id.toString().padLeft(3, "0")}",
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Hero animation for image
                            Hero(
                              tag: 'pokemon-image-${pokemon.id}',
                              child: Image.network(
                                pokemon.imageUrl,
                                height: 260,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.image_not_supported,
                                        size: 260, color: Colors.white54),
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Hero animation for name
                            Hero(
                              tag: 'pokemon-name-${pokemon.id}',
                              child: Material(
                                color: Colors.transparent,
                                child: Text(
                                  pokemon.name.toUpperCase(),
                                  style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class PokemonDetailsScreen extends StatelessWidget {
  final PokemonDetail pokemon;

  const PokemonDetailsScreen({super.key, required this.pokemon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(pokemon.name.toUpperCase(),
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color.fromARGB(255, 5, 19, 43),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: Colors.blueAccent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [
                      Color.fromARGB(255, 20, 62, 116),
                      Color.fromARGB(255, 72, 182, 250)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      "#${pokemon.id.toString().padLeft(3, "0")}",
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Hero animation for image (matches card)
                    Hero(
                      tag: 'pokemon-image-${pokemon.id}',
                      child: Image.network(
                        pokemon.imageUrl,
                        height: 300,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.image_not_supported,
                                size: 100, color: Colors.white54),
                      ),
                    ),
                    const SizedBox(height: 15),
                    // Hero animation for name (matches card)
                    Hero(
                      tag: 'pokemon-name-${pokemon.id}',
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          pokemon.name.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Basic Info Expansion
              Card(
                elevation: 4,
                child: ExpansionTile(
                  title: const Text(
                    "Basic Info",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                  leading: const Icon(Icons.info, color: Colors.blueAccent),
                  children: [
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow("ID", pokemon.id.toString()),
                          _buildInfoRow("Name", pokemon.name),
                          _buildInfoRow("Types", pokemon.type ?? 'Unknown'),
                          _buildInfoRow(
                              "Height", "${pokemon.height ?? 'Unknown'} m"),
                          _buildInfoRow(
                              "Weight", "${pokemon.weight ?? 'Unknown'} kg"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Abilities & Stats Expansion
              Card(
                elevation: 4,
                child: ExpansionTile(
                  title: const Text(
                    "Abilities & Stats",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                  leading: const Icon(Icons.bar_chart, color: Colors.blueAccent),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Abilities",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87),
                          ),
                          const SizedBox(height: 8),
                          if (pokemon.abilities != null &&
                              pokemon.abilities!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Text(
                                pokemon.abilities!.join(', '),
                                style: const TextStyle(
                                    fontSize: 16, color: Colors.black54),
                              ),
                            )
                          else
                            const Padding(
                              padding: EdgeInsets.only(left: 16),
                              child: Text(
                                "No abilities available.",
                                style:
                                    TextStyle(fontSize: 16, color: Colors.grey),
                              ),
                            ),
                          const SizedBox(height: 20),

                          const Text(
                            "Base Stats",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87),
                          ),
                          const SizedBox(height: 12),

                          if (pokemon.stats != null &&
                              pokemon.stats!.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Base Stats Chart",
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.25,
                                  child: BarChart(
                                    BarChartData(
                                      maxY: 255,
                                      alignment: BarChartAlignment.spaceAround,
                                      barTouchData: BarTouchData(
                                        enabled: true,
                                        touchTooltipData:
                                            BarTouchTooltipData(
                                          getTooltipItem: (group, groupIndex,
                                              rod, rodIndex) {
                                            final stat =
                                                pokemon.stats![groupIndex];
                                            return BarTooltipItem(
                                              '${stat.name.toUpperCase()}: ${stat.baseStat}',
                                              const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12),
                                            );
                                          },
                                        ),
                                      ),
                                      gridData: FlGridData(
                                        show: true,
                                        drawVerticalLine: false,
                                        horizontalInterval: 50,
                                        getDrawingHorizontalLine: (value) =>
                                            FlLine(
                                          color: Colors.grey
                                              .withValues(alpha: 0.3),
                                          strokeWidth: 1,
                                        ),
                                      ),
                                      borderData: FlBorderData(show: false),
                                      titlesData: FlTitlesData(
                                        topTitles: const AxisTitles(
                                          sideTitles: SideTitles(
                                              showTitles: false),
                                        ),
                                        rightTitles: const AxisTitles(
                                          sideTitles: SideTitles(
                                              showTitles: false),
                                        ),
                                        leftTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            interval: 50,
                                            getTitlesWidget: (value, meta) =>
                                                Text(
                                              value.toInt().toString(),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black54,
                                                fontWeight: FontWeight.bold, // Bold Y-axis as requested
                                              ),
                                            ),
                                          ),
                                        ),
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            interval: 1,
                                            getTitlesWidget: (value, meta) {
                                              final index = value.toInt();
                                              if (index < 0 ||
                                                  index >=
                                                      pokemon.stats!.length) {
                                                return const SizedBox.shrink();
                                              }
                                              final statName =
                                                  pokemon.stats![index].name;
                                              String shortName;
                                              switch (statName) {
                                                case 'hp':
                                                  shortName = 'HP';
                                                  break;
                                                case 'attack':
                                                  shortName = 'ATK';
                                                  break;
                                                case 'defense':
                                                  shortName = 'DEF';
                                                  break;
                                                case 'special-attack':
                                                  shortName = 'SPA';
                                                  break;
                                                case 'special-defense':
                                                  shortName = 'SPD';
                                                  break;
                                                case 'speed':
                                                  shortName = 'SPE';
                                                  break;
                                                default:
                                                  shortName = statName
                                                      .toUpperCase()
                                                      .substring(0, 3);
                                              }
                                              return Padding(
                                                padding:
                                                    const EdgeInsets.only(top: 8),
                                                child: Transform.rotate(
                                                  angle: -0.785,
                                                  child: Text(
                                                    shortName,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.black87,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      barGroups: List.generate(
                                        pokemon.stats!.length,
                                        (i) {
                                          final stat = pokemon.stats![i];
                                          Color barColor;
                                          switch (stat.name) {
                                            case 'hp':
                                              barColor = Colors.green;
                                              break;
                                            case 'attack':
                                              barColor = Colors.red;
                                              break;
                                            case 'defense':
                                              barColor = Colors.blue;
                                              break;
                                            case 'special-attack':
                                              barColor = Colors.orange;
                                              break;
                                            case 'special-defense':
                                              barColor = Colors.purple;
                                              break;
                                            case 'speed':
                                              barColor = Colors.yellow[700]!;
                                              break;
                                            default:
                                              barColor = Colors.blueAccent;
                                          }
                                          return BarChartGroupData(
                                            x: i,
                                            barRods: [
                                              BarChartRodData(
                                                toY: stat.baseStat.toDouble(),
                                                color: barColor,
                                                width: 16,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  "Stats Details",
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54),
                                ),
                                const SizedBox(height: 8),
                                // Stats list with progress bars (as in your code)
                                ...pokemon.stats!.map((stat) {
                                  final fullName = stat.name
                                      .replaceAll('-', ' ')
                                      .toUpperCase();
                                  Color progressColor;
                                  switch (stat.name) {
                                    case 'hp':
                                      progressColor = Colors.green;
                                      break;
                                    case 'attack':
                                      progressColor = Colors.red;
                                      break;
                                    case 'defense':
                                      progressColor = Colors.blue;
                                      break;
                                    case 'special-attack':
                                      progressColor = Colors.orange;
                                      break;
                                    case 'special-defense':
                                      progressColor = Colors.purple;
                                      break;
                                    case 'speed':
                                      progressColor = Colors.yellow[700]!;
                                      break;
                                    default:
                                      progressColor = Colors.blueAccent;
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            fullName,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Text(
                                            stat.baseStat.toString(),
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: LinearProgressIndicator(
                                            value: stat.baseStat / 255.0,
                                            backgroundColor: Colors.grey[300],
                                            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                                            minHeight: 6,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            )
                          else
                            const Padding(
                              padding: EdgeInsets.only(left: 16),
                              child: Text(
                                "No stats available.",
                                style: TextStyle(fontSize: 16, color: Colors.grey),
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              "$label: ",
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.black87),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
} 