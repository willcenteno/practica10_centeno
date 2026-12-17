
import 'package:flutter/material.dart';
import '../models/estudiante.dart';
import '../repository/estudiante_repository.dart';

class EstudianteController extends ChangeNotifier {
  final EstudianteRepository repository = EstudianteRepository();

  List<Estudiante> estudiantes = [];
  bool cargando = false;

  bool _disposed = false;

  // Notificar solamente si el controlador sigue activo
  void _notificar() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Listar estudiantes
  Future<void> cargarEstudiantes() async {
    if (_disposed) return;

    cargando = true;
    _notificar();

    try {
      final resultado = await repository.listar();

      if (_disposed) return;

      estudiantes = resultado;
    } finally {
      if (!_disposed) {
        cargando = false;
        _notificar();
      }
    }
  }

  // Registrar estudiante
  Future<void> insertar(Estudiante estudiante) async {
    if (_disposed) return;

    await repository.insertar(estudiante);
    if (_disposed) return;

    await cargarEstudiantes();
  }

  // Buscar estudiantes
  Future<void> buscar(String texto) async {
    if (_disposed) return;

    final resultado = texto.isEmpty
        ? await repository.listar()
        : await repository.buscar(texto);

    if (_disposed) return;

    estudiantes = resultado;
    _notificar();
  }

  // Actualizar estudiante
  Future<void> actualizar(Estudiante estudiante) async {
    if (_disposed) return;

    await repository.actualizar(estudiante);
    if (_disposed) return;

    await cargarEstudiantes();
  }

  // Eliminar estudiante
  Future<void> eliminar(int id) async {
    if (_disposed) return;

    await repository.eliminar(id);
    if (_disposed) return;

    await cargarEstudiantes();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
