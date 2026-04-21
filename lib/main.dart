import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'dart:developer' as developer;

// Importa tus propios archivos
import 'models/people_model.dart';
import 'services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Firebase List App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          elevation: 2,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// --- PANTALLA 1: LA LISTA DE PERSONAS ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Material App Bar'),
      ),
      body: StreamBuilder<List<People>>(
        stream: _firebaseService.getPeopleStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error al cargar datos: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No hay nombres registrados."));
          }

          final peopleList = snapshot.data!;
          return ListView.builder(
            itemCount: peopleList.length,
            itemBuilder: (context, index) {
              final person = peopleList[index];
              
              // --- DISMISSIBLE: PARA LA ANIMACIÓN DE BORRADO ---
              return Dismissible(
                key: Key(person.id),
                direction: DismissDirection.endToStart, // Deslizar de derecha a izquierda
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                // MENSAJE DE CONFIRMACIÓN
                confirmDismiss: (direction) async {
                  return await showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('¿Estás seguro?'),
                      content: Text('Vas a eliminar a "${person.name}".'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('CANCELAR'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text('ELIMINAR'),
                        ),
                      ],
                    ),
                  );
                },
                onDismissed: (direction) async {
                  // Borrado real en Firebase
                  await _firebaseService.deletePerson(person.id);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('"${person.name}" eliminado.')),
                    );
                  }
                },
                child: ListTile(
                  title: Text(
                    person.name,
                    style: const TextStyle(fontSize: 16),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddNameScreen(
                          personId: person.id,
                          currentName: person.name,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddNameScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// --- PANTALLA 2: FORMULARIO PARA AGREGAR / EDITAR ---
class AddNameScreen extends StatefulWidget {
  final String? personId;
  final String? currentName;

  const AddNameScreen({super.key, this.personId, this.currentName});

  @override
  State<AddNameScreen> createState() => _AddNameScreenState();
}

class _AddNameScreenState extends State<AddNameScreen> {
  final TextEditingController _nameController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.currentName != null) {
      _nameController.text = widget.currentName!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.personId != null ? 'Edit Name' : 'Add Name'),
        leading: const BackButton(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'Miguel',
                border: UnderlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: () async {
                      final name = _nameController.text;
                      if (name.isEmpty) return;

                      setState(() => _isLoading = true);

                      try {
                        if (widget.personId != null) {
                          await _firebaseService.updatePerson(widget.personId!, name);
                        } else {
                          await _firebaseService.addPerson(name);
                        }
                        
                        if (mounted) Navigator.pop(context);
                      } catch (e) {
                        developer.log("Error en el proceso", error: e);
                        if (mounted) {
                          setState(() => _isLoading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      shape: const RoundedRectangleBorder(), 
                    ),
                    child: const Text('Guardar'),
                  ),
          ],
        ),
      ),
    );
  }
}