import 'package:flutter/material.dart';
import '../models/estudiante.dart';
import '../controllers/estudiante_controller.dart';

class EstudianteScreen extends StatefulWidget {
  const EstudianteScreen({super.key});

  @override
  State<EstudianteScreen> createState() => _EstudianteScreenState();
}

class _EstudianteScreenState extends State<EstudianteScreen> {
  late EstudianteController controller;
  final TextEditingController buscadorController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = EstudianteController();
    controller.cargarEstudiantes();
  }

  @override
  void dispose() {
    buscadorController.dispose();
    controller.dispose();
    super.dispose();
  }

  // Formulario para registrar y editar
  void mostrarFormulario({Estudiante? estudiante}) {
    final nombreController =
        TextEditingController(text: estudiante?.nombre ?? '');
    final edadController =
        TextEditingController(text: estudiante?.edad.toString() ?? '');
    final carreraController =
        TextEditingController(text: estudiante?.carrera ?? '');
    final celularController =
        TextEditingController(text: estudiante?.celular ?? '');

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          estudiante == null ? 'Registrar estudiante' : 'Editar estudiante',
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nombreController,
                  decoration: const InputDecoration(labelText: 'Nombres y apellidos'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Ingrese el nombre'
                          : null,
                ),
                TextFormField(
                  controller: edadController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Edad'),
                  validator: (value) =>
                      int.tryParse(value ?? '') == null
                          ? 'Ingrese una edad válida'
                          : null,
                ),
                TextFormField(
                  controller: carreraController,
                  decoration: const InputDecoration(labelText: 'Carrera profesional'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Ingrese la carrera'
                          : null,
                ),
                TextFormField(
                  controller: celularController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Número de celular'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Ingrese el celular'
                          : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;

              final nuevoEstudiante = Estudiante(
                id: estudiante?.id,
                nombre: nombreController.text.trim(),
                edad: int.parse(edadController.text),
                carrera: carreraController.text.trim(),
                celular: celularController.text.trim(),
              );

              if (estudiante == null) {
                await controller.insertar(nuevoEstudiante);
              } else {
                await controller.actualizar(nuevoEstudiante);
              }

              if (!context.mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    ).then((_) {
      nombreController.dispose();
      edadController.dispose();
      carreraController.dispose();
      celularController.dispose();
    });
  }

  // Confirmar eliminación
  void confirmarEliminar(Estudiante estudiante) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar estudiante'),
        content: Text(
          '¿Desea eliminar a ${estudiante.nombre}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await controller.eliminar(estudiante.id!);

              if (!context.mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de estudiantes'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => mostrarFormulario(),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Buscador
            TextField(
              controller: buscadorController,
              onChanged: controller.buscar,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o código...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // Listado de estudiantes
            Expanded(
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, child) {
                  if (controller.cargando) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (controller.estudiantes.isEmpty) {
                    return const Center(
                      child: Text('No hay estudiantes registrados'),
                    );
                  }

                  return ListView.builder(
                    itemCount: controller.estudiantes.length,
                    itemBuilder: (context, index) {
                      final estudiante = controller.estudiantes[index];

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            child: Text('${estudiante.id}'),
                          ),
                          title: Text(estudiante.nombre),
                          subtitle: Text(
                            'Edad: ${estudiante.edad}\n'
                            'Carrera: ${estudiante.carrera}\n'
                            'Celular: ${estudiante.celular}',
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (opcion) {
                              if (opcion == 'editar') {
                                mostrarFormulario(
                                  estudiante: estudiante,
                                );
                              } else if (opcion == 'eliminar') {
                                confirmarEliminar(estudiante);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'editar',
                                child: Text('Editar'),
                              ),
                              const PopupMenuItem(
                                value: 'eliminar',
                                child: Text('Eliminar'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}