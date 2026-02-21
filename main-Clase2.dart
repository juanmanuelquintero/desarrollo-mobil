import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adivina el Número',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB2DFDB), // Pastel Mint/Teal
          primary: const Color(0xFF80CBC4),
          secondary: const Color(0xFFFFCC80), // Pastel Orange
          surface: const Color(0xFFF5F5F5),
          brightness: Brightness.light,
        ),
        fontFamily: 'Poppins',
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  late int _numeroSecreto;
  int _intentosCount = 0;
  int _intentosRestantes = 6;
  String _mensaje = '¡Bienvenido! ¿Podrás adivinar el número?';
  final TextEditingController _controller = TextEditingController();
  bool _juegoTerminado = false;
  bool _juegoPerdido = false;

  // Modern Pastel Colors
  final Color pastelMint = const Color(0xFFE0F2F1);
  final Color pastelBlue = const Color(0xFFE3F2FD);
  final Color pastelPink = const Color(0xFFFCE4EC);
  final Color pastelYellow = const Color(0xFFFFF9C4);

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutBack,
          ),
        );

    _iniciarJuego();
  }

  void _iniciarJuego() {
    setState(() {
      _numeroSecreto = Random().nextInt(100) + 1;
      _intentosCount = 0;
      _intentosRestantes = 6;
      _mensaje = '✨ He pensado un número entre 1 y 100...';
      _juegoTerminado = false;
      _juegoPerdido = false;
      _controller.clear();
    });
    _animationController.reset();
    _animationController.forward();
  }

  void _verificarAdivinanza() {
    if (_juegoTerminado || _juegoPerdido) return;

    final String texto = _controller.text.trim();
    if (texto.isEmpty) {
      _mostrarSnack('📝 ¡Escribe un número!', pastelPink);
      return;
    }

    final int? adivinanza = int.tryParse(texto);
    if (adivinanza == null || adivinanza < 1 || adivinanza > 100) {
      _mostrarSnack('⚠️ Solo números entre 1 y 100', pastelPink);
      return;
    }

    setState(() {
      _intentosCount++;
      _intentosRestantes--;
      _controller.clear();

      if (adivinanza == _numeroSecreto) {
        _mensaje =
            '🌈 ¡CORRECTO! 🌈\nLo lograste en $_intentosCount ${_intentosCount == 1 ? 'intento' : 'intentos'}';
        _juegoTerminado = true;
      } else if (_intentosRestantes == 0) {
        _mensaje = '😢 GAME OVER 😢\nEl número era $_numeroSecreto';
        _juegoPerdido = true;
      } else {
        String direccion = adivinanza < _numeroSecreto
            ? '🔼 Más alto'
            : '🔽 Más bajo';
        _mensaje = '$direccion... (Quedan $_intentosRestantes)';

        // Agregar pista automáticamente si han pasado 3 intentos
        if (_intentosCount >= 3) {
          String tipo = _numeroSecreto % 2 == 0 ? 'PAR' : 'IMPAR';
          _mensaje += '\n💡 Pista: El número es $tipo';
        }
      }
    });

    _animationController.reset();
    _animationController.forward();
  }

  void _mostrarSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.black87)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pastelBlue,
      appBar: AppBar(
        title: const Text(
          'Adivina el Número',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey),
        ),
        backgroundColor: pastelMint,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [pastelMint, pastelBlue],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Avatar decorativo pastel
                      Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.teal.withOpacity(0.05),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        child: Icon(
                          _juegoTerminado
                              ? Icons.emoji_events
                              : Icons.psychology,
                          size: 70,
                          color: Colors.teal.shade200,
                        ),
                      ),
                      const SizedBox(height: 35),

                      // Tarjeta de Mensaje
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Text(
                          _mensaje,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 35),

                      // Contador de intentos con estilo pastel
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: _intentosRestantes <= 3
                              ? pastelPink
                              : pastelYellow,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 18,
                              color: Colors.orange.shade300,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Intentos: $_intentosRestantes / 6',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 35),

                      // Entrada de texto
                      if (!_juegoTerminado && !_juegoPerdido) ...[
                        TextField(
                          controller: _controller,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            hintText: '¿Cuál es?',
                            hintStyle: const TextStyle(color: Colors.grey),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onSubmitted: (_) => _verificarAdivinanza(),
                        ),
                        const SizedBox(height: 25),
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: _verificarAdivinanza,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal.shade200,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'ADIVINAR',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],

                      // Botón de reinicio
                      if (_juegoTerminado || _juegoPerdido)
                        OutlinedButton.icon(
                          onPressed: _iniciarJuego,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Intentar de nuevo'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.teal,
                            side: const BorderSide(color: Colors.teal),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 30,
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
