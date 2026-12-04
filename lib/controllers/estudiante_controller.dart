import 'package:flutter/material.dart';
import '../models/estudiante.dart';
import '../repository/estudiante_repository.dart';

class EstudianteController extends ChangeNotifier {
  final EstudianteRepository repository = EstudianteRepository();

  List<Estudiante> estudiantes = [];
  bool cargando = false;

  // Listar estudiantes
  Future<void> cargarEstudiantes() async {
    cargando = true;
    notifyListeners();

    estudiantes = await repository.listar();

    cargando = false;
    notifyListeners();
  }

  // Registrar estudiante
  Future<void> insertar(Estudiante estudiante) async {
    await repository.insertar(estudiante);
    await cargarEstudiantes();
  }

  // Buscar estudiantes
  Future<void> buscar(String texto) async {
    estudiantes = texto.isEmpty
        ? await repository.listar()
        : await repository.buscar(texto);

    notifyListeners();
  }

  // Actualizar estudiante
  Future<void> actualizar(Estudiante estudiante) async {
    await repository.actualizar(estudiante);
    await cargarEstudiantes();
  }

  // Eliminar estudiante
  Future<void> eliminar(int id) async {
    await repository.eliminar(id);
    await cargarEstudiantes();
  }
}