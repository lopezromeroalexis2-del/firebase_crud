class People {
  final String id; // El ID único que genera Firebase
  final String name;

  People({required this.id, required this.name});

  // Convierte un documento de Firebase a un objeto People
  factory People.fromFirestore(String id, Map<String, dynamic> data) {
    return People(
      id: id,
      name: data['name'] ?? '', // Si no hay nombre, pone un texto vacío
    );
  }
}