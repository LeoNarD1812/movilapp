import 'dart:convert';
import 'package:appmovilaes/models/sesion_model.dart';
import 'package:appmovilaes/models/user_model.dart';
import 'package:appmovilaes/services/asistencia_service.dart';
import 'package:appmovilaes/widgets/lista_asistencia_page.dart';
import 'package:flutter/material.dart';

class RegistrarAsistenciaLiderScreen extends StatefulWidget {
  final UserModel user;

  const RegistrarAsistenciaLiderScreen({super.key, required this.user});

  @override
  State<RegistrarAsistenciaLiderScreen> createState() =>
      _RegistrarAsistenciaLiderScreenState();
}

class _RegistrarAsistenciaLiderScreenState
    extends State<RegistrarAsistenciaLiderScreen> {
  late Future<List<Sesion>> _sesionesFuture;
  final AsistenciaService _asistenciaService = AsistenciaService();

  @override
  void initState() {
    super.initState();
    _sesionesFuture = _cargarYFiltrarSesiones();
  }

  // --- LÓGICA DE FILTRADO PRECISO ---
  Future<List<Sesion>> _cargarYFiltrarSesiones() async {
    final todasLasSesiones = await _asistenciaService.getTodasLasSesiones(widget.user.token);
    final ahora = DateTime.now();

    return todasLasSesiones.where((sesion) {
      if (sesion.fecha == null || sesion.horaInicio == null || sesion.horaFin == null) {
        return false;
      }

      try {
        final fechaSesion = DateTime.parse(sesion.fecha!.split('T')[0]);
        
        // Ventana de VISIBILIDAD de la sesión (más amplia)
        // Ej: Aparece 30 mins antes de empezar
        final partsHoraInicio = sesion.horaInicio!.split(':');
        final ventanaInicio = DateTime(
          fechaSesion.year,
          fechaSesion.month,
          fechaSesion.day,
          int.parse(partsHoraInicio[0]),
          int.parse(partsHoraInicio[1]),
        ).subtract(const Duration(minutes: 30));

        // Ej: Desaparece 10 mins después de terminar
        final partsHoraFin = sesion.horaFin!.split(':');
        final ventanaFin = DateTime(
          fechaSesion.year,
          fechaSesion.month,
          fechaSesion.day,
          int.parse(partsHoraFin[0]),
          int.parse(partsHoraFin[1]),
        ).add(const Duration(minutes: 10));

        // La sesión solo es visible si estamos dentro de esta ventana de tiempo
        return ahora.isAfter(ventanaInicio) && ahora.isBefore(ventanaFin);

      } catch (e) {
        // ignore: avoid_print
        print('Error al parsear fecha/hora de sesión: $e');
        return false;
      }
    }).toList();
  }

  // --- NUEVA FUNCIÓN: Valida si el botón QR debe estar activo ---
  bool _esGeneracionQrPermitida(Sesion sesion) {
    if (sesion.fecha == null || sesion.horaInicio == null || sesion.horaFin == null) {
      return false;
    }
    try {
      final ahora = DateTime.now();
      final fechaSesion = DateTime.parse(sesion.fecha!.split('T')[0]);

      // Ventana para GENERAR QR (más estricta)
      // Ej: Se activa 10 mins antes de empezar
      final partsHoraInicio = sesion.horaInicio!.split(':');
      final inicioPermitido = DateTime(
        fechaSesion.year,
        fechaSesion.month,
        fechaSesion.day,
        int.parse(partsHoraInicio[0]),
        int.parse(partsHoraInicio[1]),
      ).subtract(const Duration(minutes: 10));

      // Se desactiva justo cuando termina la sesión
      final partsHoraFin = sesion.horaFin!.split(':');
      final finPermitido = DateTime(
        fechaSesion.year,
        fechaSesion.month,
        fechaSesion.day,
        int.parse(partsHoraFin[0]),
        int.parse(partsHoraFin[1]),
      );

      return ahora.isAfter(inicioPermitido) && ahora.isBefore(finPermitido);
    } catch (e) {
      return false;
    }
  }

  void _recargarSesiones() {
    setState(() {
      _sesionesFuture = _cargarYFiltrarSesiones();
    });
  }

  String _formatTime(String? timeString) {
    if (timeString == null) return '';
    try {
      final time = TimeOfDay(
        hour: int.parse(timeString.split(':')[0]),
        minute: int.parse(timeString.split(':')[1]),
      );
      return time.format(context);
    } catch (e) {
      return timeString;
    }
  }

  void _handleGenerarQR(Sesion sesion) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(sesion.nombreSesion),
          content: FutureBuilder<Map<String, dynamic>>(
            future: _asistenciaService.generarQR(
              eventoEspecificoId: sesion.idEventoEspecifico,
              liderId: widget.user.id,
              token: widget.user.token,
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Generando código QR...'),
                  ],
                );
              } else if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              } else if (snapshot.hasData &&
                  snapshot.data?['qrImageBase64'] != null) {
                final qrData = snapshot.data!;
                final base64Image = qrData['qrImageBase64'].toString().split(',').last;
                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('¡QR listo! Pide a tus integrantes que lo escaneen.'),
                      const SizedBox(height: 16),
                      Image.memory(
                        base64Decode(base64Image),
                        width: 250,
                        height: 250,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 8),
                      Text('Lugar: ${qrData['qrData']?['lugar'] ?? 'N/A'}'),
                    ],
                  ),
                );
              } else {
                return const Text('No se pudo generar el QR.');
              }
            },
          ),
          actions: [
            TextButton(
              child: const Text('Cerrar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _handleVerLista(Sesion sesion) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ListaAsistenciaPage(
          sesion: sesion,
          liderId: widget.user.id,
          token: widget.user.token,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Asistencia'),
        backgroundColor: Colors.blue.shade800,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _recargarSesiones(),
        child: FutureBuilder<List<Sesion>>(
          future: _sesionesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Buscando sesiones activas...'),
                  ],
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text('Error al cargar sesiones: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
                ),
              );
            }

            final sesionesActivas = snapshot.data ?? [];

            if (sesionesActivas.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 60, color: Colors.grey.shade600),
                      const SizedBox(height: 16),
                      const Text(
                        'No tienes sesiones activas en este momento.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                       const SizedBox(height: 8),
                      const Text(
                        '(Una sesión aparece 30 mins antes de empezar y desaparece 10 mins después de terminar)',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              itemCount: sesionesActivas.length,
              itemBuilder: (context, index) {
                final sesion = sesionesActivas[index];
                final bool qrHabilitado = _esGeneracionQrPermitida(sesion);

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sesion.nombreSesion,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Evento: ${sesion.eventoGeneralNombre}'),
                        Text(
                            'Horario: ${_formatTime(sesion.horaInicio)} - ${_formatTime(sesion.horaFin)}'),
                        Text('Lugar: ${sesion.lugar ?? 'No especificado'}'),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // --- BOTÓN QR CONDICIONAL ---
                            ElevatedButton.icon(
                              icon: const Icon(Icons.qr_code),
                              label: const Text('Generar QR'),
                              // Se deshabilita si la función devuelve false
                              onPressed: qrHabilitado ? () => _handleGenerarQR(sesion) : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: qrHabilitado ? Theme.of(context).primaryColor : Colors.grey,
                                foregroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.list_alt),
                              label: const Text('Tomar Lista'),
                              onPressed: () => _handleVerLista(sesion),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
