import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const CaminhadasApp());
}

class CaminhadasApp extends StatefulWidget {
  const CaminhadasApp({super.key});

  @override
  State<CaminhadasApp> createState() => _CaminhadasAppState();
}

class _CaminhadasAppState extends State<CaminhadasApp> {
  bool escuro = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        brightness: escuro ? Brightness.dark : Brightness.light,
        useMaterial3: true,
      ),
      home: SplashScreen(
        escuro: escuro,
        trocarTema: () => setState(() => escuro = !escuro),
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  final bool escuro;
  final VoidCallback trocarTema;

  const SplashScreen({
    super.key,
    required this.escuro,
    required this.trocarTema,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.directions_walk,
                size: 100,
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 20),
              const Text(
                'Caminhadas',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Controle suas caminhadas e calorias',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              OutlinedButton.icon(
                onPressed: trocarTema,
                icon: Icon(
                  escuro ? Icons.light_mode : Icons.dark_mode,
                ),
                label: Text(
                  escuro ? 'Tema claro' : 'Tema escuro',
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HomeScreen(),
                      ),
                    );
                  },
                  child: const Text('Entrar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> caminhadas = [];

  @override
  void initState() {
    super.initState();
    carregarCaminhadas();
  }

  Future<void> carregarCaminhadas() async {
    final prefs = await SharedPreferences.getInstance();
    final dados = prefs.getString('caminhadas');

    if (dados != null) {
      setState(() {
        caminhadas = List<Map<String, dynamic>>.from(
          jsonDecode(dados),
        );
      });
    }
  }

  Future<void> salvarCaminhadas() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'caminhadas',
      jsonEncode(caminhadas),
    );
  }

  double calcularCalorias(double distancia, double peso) {
    return 0.7 * distancia * peso;
  }

  void adicionarCaminhada() {
    mostrarFormulario();
  }

  void editarCaminhada(int index) {
    mostrarFormulario(index: index);
  }

  void excluirCaminhada(int index) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir caminhada'),
        content: const Text(
          'Deseja realmente excluir esta caminhada?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      setState(() {
        caminhadas.removeAt(index);
      });

      await salvarCaminhadas();
    }
  }

  void mostrarFormulario({int? index}) {
    final editando = index != null;
    final caminhada = editando ? caminhadas[index] : null;

    final partidaController = TextEditingController(
      text: caminhada?['partida'] ?? '',
    );

    final chegadaController = TextEditingController(
      text: caminhada?['chegada'] ?? '',
    );

    final distanciaController = TextEditingController(
      text: caminhada?['distancia']?.toString() ?? '',
    );

    final pesoController = TextEditingController(
      text: caminhada?['peso']?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            editando
                ? 'Editar caminhada'
                : 'Nova caminhada',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: partidaController,
                  decoration: const InputDecoration(
                    labelText: 'Partida',
                    prefixIcon: Icon(Icons.trip_origin),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: chegadaController,
                  decoration: const InputDecoration(
                    labelText: 'Chegada',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: distanciaController,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Distância (km)',
                    prefixIcon: Icon(Icons.straighten),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: pesoController,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Peso atual (kg)',
                    prefixIcon: Icon(Icons.monitor_weight),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final partida =
                    partidaController.text.trim();

                final chegada =
                    chegadaController.text.trim();

                final distancia = double.tryParse(
                  distanciaController.text.replaceAll(',', '.'),
                );

                final peso = double.tryParse(
                  pesoController.text.replaceAll(',', '.'),
                );

                if (partida.isEmpty ||
                    chegada.isEmpty ||
                    distancia == null ||
                    peso == null ||
                    distancia <= 0 ||
                    peso <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Preencha todos os campos corretamente.',
                      ),
                    ),
                  );
                  return;
                }

                final novaCaminhada = {
                  'partida': partida,
                  'chegada': chegada,
                  'distancia': distancia,
                  'peso': peso,
                };

                setState(() {
                  if (editando) {
                    caminhadas[index] = novaCaminhada;
                  } else {
                    caminhadas.add(novaCaminhada);
                  }
                });

                await salvarCaminhadas();

                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: Text(
                editando ? 'Salvar' : 'Adicionar',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double distanciaTotal = 0;
    double caloriasTotal = 0;

    for (final caminhada in caminhadas) {
      final distancia =
          (caminhada['distancia'] as num).toDouble();

      final peso =
          (caminhada['peso'] as num).toDouble();

      distanciaTotal += distancia;
      caloriasTotal += calcularCalorias(
        distancia,
        peso,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de caminhadas'),
        centerTitle: true,
      ),
      body: caminhadas.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.directions_walk,
                    size: 70,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Nenhuma caminhada cadastrada',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 5),
                  Text('Clique no + para adicionar'),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(Icons.directions_walk),
                              const SizedBox(height: 5),
                              Text(
                                '${caminhadas.length}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text('Caminhadas'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(Icons.straighten),
                              const SizedBox(height: 5),
                              Text(
                                '${distanciaTotal.toStringAsFixed(1)} km',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text('Distância'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.local_fire_department,
                          color: Colors.deepOrange,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${caloriasTotal.toStringAsFixed(1)} kcal',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('Calorias gastas'),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                ...List.generate(
                  caminhadas.length,
                  (index) {
                    final c = caminhadas[index];

                    final distancia =
                        (c['distancia'] as num).toDouble();

                    final peso =
                        (c['peso'] as num).toDouble();

                    final kcal =
                        calcularCalorias(distancia, peso);

                    return Card(
                      margin: const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: ListTile(
                        onTap: () =>
                            editarCaminhada(index),
                        leading: const CircleAvatar(
                          child: Icon(
                            Icons.directions_walk,
                          ),
                        ),
                        title: Text(
                          '${c['partida']} → ${c['chegada']}',
                        ),
                        subtitle: Text(
                          '${distancia.toStringAsFixed(1)} km • '
                          '${peso.toStringAsFixed(1)} kg\n'
                          '${kcal.toStringAsFixed(1)} kcal',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () =>
                              excluirCaminhada(index),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: adicionarCaminhada,
        child: const Icon(Icons.add),
      ),
    );
  }
}