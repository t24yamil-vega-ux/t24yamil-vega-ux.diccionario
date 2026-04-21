import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const DiccionarioApp());
}

class DiccionarioApp extends StatelessWidget {
  const DiccionarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UTBIS Word Master',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const PantallaBusqueda(),
    );
  }
}

class PantallaBusqueda extends StatefulWidget {
  const PantallaBusqueda({super.key});

  @override
  State<PantallaBusqueda> createState() => _PantallaBusquedaState();
}

class _PantallaBusquedaState extends State<PantallaBusqueda> {
  final TextEditingController _controller = TextEditingController();
  String _definicion = "Search for a word to get started...";
  String _ejemplo = "";
  String _fonetica = "";
  bool _cargando = false;

  Future<void> buscarPalabra(String palabra) async {
    if (palabra.isEmpty) return;
    setState(() {
      _cargando = true;
      _ejemplo = "";
      _fonetica = "";
    });

    final url = Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$palabra');
    try {
      final respuesta = await http.get(url);
      if (respuesta.statusCode == 200) {
        final List<dynamic> data = json.decode(respuesta.body);
        setState(() {
          _fonetica = data[0]['phonetic'] ?? "No phonetics available";
          _definicion = data[0]['meanings'][0]['definitions'][0]['definition'];
          _ejemplo = data[0]['meanings'][0]['definitions'][0]['example'] ?? "No example available.";
        });
      } else {
        setState(() => _definicion = "Word not found.");
      }
    } catch (e) {
      setState(() => _definicion = "Connection error.");
    } finally {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    appBar: AppBar(
        // Aumentamos a 280 para que quepa todo sin desbordarse
        toolbarHeight: 280, 
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        flexibleSpace: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min, // Esto ayuda a que no intente ocupar espacio infinito
            children: [
              // Espacio superior
              const SizedBox(height: 40), 
              
              // BANNER PERFECTO
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/wordmaster.png',
                    width: MediaQuery.of(context).size.width,
                    fit: BoxFit.fitWidth, 
                  ),
                ),
              ),
              
              const SizedBox(height: 15),
              
              // FIRMA "by Vega"
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD97924).withAlpha(40),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFD97924), width: 1),
                ),
                child: const Text(
                  "by Vega",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                    color: Color(0xFFD97924),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              cursorColor: const Color(0xFF00796B),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Search Word",
                labelStyle: const TextStyle(color: Colors.grey),
                floatingLabelStyle: const TextStyle(color: Color(0xFF00796B)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  color: const Color(0xFF00796B),
                  onPressed: () => buscarPalabra(_controller.text),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF00796B), width: 2),
                ),
              ),
              onSubmitted: (value) => buscarPalabra(value),
            ),
            const SizedBox(height: 25),
            _cargando 
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF00796B))) 
              : Expanded(
                  child: SingleChildScrollView(
                    child: Card(
                      color: const Color(0xFF1E1E1E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: Color(0xFF333333), width: 1),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(25.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _controller.text.isEmpty ? "RESULT" : _controller.text.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF00796B),
                              ),
                            ),
                            Text(_fonetica, style: const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
                            const Divider(height: 40, color: Color(0xFF454545)),
                            const Text(
                              "DEFINITION:", 
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF919191))
                            ),
                            const SizedBox(height: 8),
                            Text(_definicion, style: const TextStyle(fontSize: 18, color: Color(0xFFE0E0E0))),
                            const SizedBox(height: 25),
                            const Text(
                              "EXAMPLE:", 
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD97924))
                            ),
                            const SizedBox(height: 8),
                            Text(_ejemplo, style: const TextStyle(fontSize: 17, fontStyle: FontStyle.italic, color: Color(0xFFBDBDBD))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}