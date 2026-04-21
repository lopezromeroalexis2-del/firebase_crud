import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/people_model.dart'; // Importa tu modelo

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. OBTENER DATOS (Stream - ¡Magia en tiempo real!)
  // Esto devuelve un flujo continuo de la lista de personas.
  Stream<List<People>> getPeopleStream() {
    return _db.collection('people').snapshots().map((snapshot) {
      // Convierte cada documento de Firebase a un objeto People
      return snapshot.docs.map((doc) {
        return People.fromFirestore(doc.id, doc.data());
      }).toList();
    });
  }

  // 2. GUARDAR DATOS (Future)
  Future<void> addPerson(String name) async {
    try {
      if (name.trim().isEmpty) return; // No guardar si está vacío

      await _db.collection('people').add({
        'name': name.trim(), // Elimina espacios extra
      });
      
      debugPrint("✅ Guardado exitosamente");
    } catch (e) {
      debugPrint("❌ Error al guardar en Service: $e");
      // Opcional: lanzar el error para manejarlo en la UI
      throw Exception("Error de Firestore: $e");
    }
  }

  // 3. ACTUALIZAR DATO (Update)
Future<void> updatePerson(String id, String newName) async {
  try {
    await _db.collection('people').doc(id).update({
      'name': newName.trim(),
    });
    debugPrint("✅ Dato actualizado");
  } catch (e) {
    debugPrint("❌ Error al actualizar: $e");
  }

 }

 // 4. BORRAR DATO (Delete)
Future<void> deletePerson(String id) async {
  try {
    // Apuntamos al documento exacto con su ID y lo borramos
    await _db.collection('people').doc(id).delete();
    debugPrint("✅ Dato borrado de Firestore");
  } catch (e) {
    debugPrint("❌ Error al borrar: $e");
    // Opcional: lanzar error para manejarlo en la UI
    throw Exception("Error de Firestore: $e");
  }
}
}