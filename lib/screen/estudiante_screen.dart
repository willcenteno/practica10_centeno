
import 'package:flutter/material.dart';
import '../models/estudiante.dart';
import '../controllers/estudiante_controller.dart';

class EstudianteScreen extends StatefulWidget {
  const EstudianteScreen({super.key});

  @override
  State<EstudianteScreen> createState() =>
      _EstudianteScreenState();
}

class _EstudianteScreenState extends State<EstudianteScreen> {
  late EstudianteController controller;

  final TextEditingController buscadorController =
      TextEditingController();

  final List<String> carreras = const [
    'Arquitectura de Plataformas y Servicios de TI',
    'Enfermería',
    'Contabilidad',
    'Administración',
    'Producción Agropecuaria',
    'Mecánica Automotriz',
  ];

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

  // REGISTRAR Y EDITAR
  void mostrarFormulario({Estudiante? estudiante}) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return FormularioEstudiante(
          estudiante: estudiante,
          carreras: carreras,
          onGuardar: (nuevoEstudiante) async {
            if (estudiante == null) {
              await controller.insertar(nuevoEstudiante);
            } else {
              await controller.actualizar(nuevoEstudiante);
            }
          },
        );
      },
    );
  }

  // ELIMINAR ESTUDIANTE
  void confirmarEliminar(Estudiante estudiante) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar estudiante'),
          content: Text(
            '¿Desea eliminar a ${estudiante.nombre}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await controller.eliminar(estudiante.id!);

                  if (!mounted || !dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Estudiante eliminado correctamente'),
                    ),
                  );
                } catch (error) {
                  if (!mounted || !dialogContext.mounted) return;

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text('Error al eliminar: $error'),
                    ),
                  );
                }
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }

  // INTERFAZ PRINCIPAL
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
            // BUSCADOR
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

            // LISTADO DE ESTUDIANTES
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
                      child: Text(
                        'No hay estudiantes registrados',
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: controller.estudiantes.length,
                    itemBuilder: (context, index) {
                      final estudiante =
                          controller.estudiantes[index];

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

// ==========================================
// FORMULARIO INDEPENDIENTE DE ESTUDIANTES
// ==========================================

class FormularioEstudiante extends StatefulWidget {
  final Estudiante? estudiante;
  final List<String> carreras;
  final Future<void> Function(Estudiante estudiante) onGuardar;

  const FormularioEstudiante({
    super.key,
    this.estudiante,
    required this.carreras,
    required this.onGuardar,
  });

  @override
  State<FormularioEstudiante> createState() =>
      _FormularioEstudianteState();
}

class _FormularioEstudianteState
    extends State<FormularioEstudiante> {

  late TextEditingController nombreController;
  late TextEditingController edadController;
  late TextEditingController celularController;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String? carreraSeleccionada;
  bool guardando = false;

  @override
  void initState() {
    super.initState();

    nombreController = TextEditingController(
      text: widget.estudiante?.nombre ?? '',
    );

    edadController = TextEditingController(
      text: widget.estudiante?.edad.toString() ?? '',
    );

    celularController = TextEditingController(
      text: widget.estudiante?.celular ?? '',
    );

    carreraSeleccionada = widget.estudiante?.carrera;
  }

  @override
  void dispose() {
    nombreController.dispose();
    edadController.dispose();
    celularController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Conservar una carrera anterior aunque ya no esté en la lista.
    final opcionesCarreras = [
      ...widget.carreras,
      if (carreraSeleccionada != null &&
          carreraSeleccionada!.isNotEmpty &&
          !widget.carreras.contains(carreraSeleccionada))
        carreraSeleccionada!,
    ];

    return AlertDialog(
      title: Text(
        widget.estudiante == null
            ? 'Registrar estudiante'
            : 'Editar estudiante',
      ),

      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // NOMBRE
              TextFormField(
                controller: nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombres y apellidos',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingrese el nombre';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              // EDAD
              TextFormField(
                controller: edadController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Edad',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final edad = int.tryParse(value ?? '');

                  if (edad == null || edad <= 0) {
                    return 'Ingrese una edad válida';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              // CARRERA
              DropdownButtonFormField<String>(
                initialValue:
                    opcionesCarreras.contains(carreraSeleccionada)
                        ? carreraSeleccionada
                        : null,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Carrera profesional',
                  border: OutlineInputBorder(),
                ),
                items: opcionesCarreras.map((carrera) {
                  return DropdownMenuItem<String>(
                    value: carrera,
                    child: Text(
                      carrera,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    carreraSeleccionada = valor;
                  });
                },
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return 'Seleccione una carrera';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              // CELULAR
              TextFormField(
                controller: celularController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Número de celular',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingrese el celular';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),

      actions: [
        // CANCELAR
        TextButton(
          onPressed: guardando
              ? null
              : () {
                  Navigator.pop(context);
                },
          child: const Text('Cancelar'),
        ),

        // GUARDAR
        ElevatedButton(
          onPressed: guardando ? null : guardar,
          child: Text(
            guardando ? 'Guardando...' : 'Guardar',
          ),
        ),
      ],
    );
  }

  // PROCESAR REGISTRO O ACTUALIZACIÓN
  Future<void> guardar() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      guardando = true;
    });

    final nuevoEstudiante = Estudiante(
      id: widget.estudiante?.id,
      nombre: nombreController.text.trim(),
      edad: int.parse(edadController.text),
      carrera: carreraSeleccionada!,
      celular: celularController.text.trim(),
    );

    try {
      await widget.onGuardar(nuevoEstudiante);

      if (!mounted) return;

      Navigator.pop(context);

    } catch (error) {
      if (!mounted) return;

      setState(() {
        guardando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $error'),
        ),
      );
    }
  }
}
