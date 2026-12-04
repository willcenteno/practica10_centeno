
class Estudiante {
  final int? id;
  final String nombre;
  final int edad;
  final String carrera;
  final String celular;

  Estudiante({
    this.id,
    required this.nombre,
    required this.edad,
    required this.carrera,
    required this.celular,
  });

  // Convertir el objeto Estudiante en un Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'edad': edad,
      'carrera': carrera,
      'celular': celular,
    };
  }

  // Convertir un Map en un objeto Estudiante
  factory Estudiante.fromMap(Map<String, dynamic> map) {
    return Estudiante(
      id: map['id'],
      nombre: map['nombre'],
      edad: map['edad'],
      carrera: map['carrera'],
      celular: map['celular'],
    );
  }
}
