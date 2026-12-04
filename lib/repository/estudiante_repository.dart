import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/estudiante.dart';

class EstudianteRepository {
  final DatabaseHelper databaseHelper = DatabaseHelper.instance;

  // Registrar estudiante
  Future<int> insertar(Estudiante estudiante) async {
    final db = await databaseHelper.database;

    return await db.insert(
      'estudiantes',
      estudiante.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Listar todos los estudiantes
  Future<List<Estudiante>> listar() async {
    final db = await databaseHelper.database;

    final resultado = await db.query('estudiantes');

    return resultado.map((e) => Estudiante.fromMap(e)).toList();
  }

  // Buscar por nombre o código
  Future<List<Estudiante>> buscar(String texto) async {
    final db = await databaseHelper.database;

    final resultado = await db.query(
      'estudiantes',
      where: 'nombre LIKE ? OR CAST(id AS TEXT) LIKE ?',
      whereArgs: ['%$texto%', '%$texto%'],
    );

    return resultado.map((e) => Estudiante.fromMap(e)).toList();
  }

  // Actualizar estudiante
  Future<int> actualizar(Estudiante estudiante) async {
    final db = await databaseHelper.database;

    return await db.update(
      'estudiantes',
      estudiante.toMap(),
      where: 'id = ?',
      whereArgs: [estudiante.id],
    );
  }

  // Eliminar estudiante
  Future<int> eliminar(int id) async {
    final db = await databaseHelper.database;

    return await db.delete(
      'estudiantes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}