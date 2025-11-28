// mis_asistencias_screen.dart - VERSIÓN CORREGIDA
import 'package:appmovilaes/models/user_model.dart';
import 'package:appmovilaes/models/asistencia.dart';
import 'package:appmovilaes/services/asistencia_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MisAsistenciasScreen extends StatefulWidget {
  final UserModel user;

  const MisAsistenciasScreen({super.key, required this.user});

  @override
  State<MisAsistenciasScreen> createState() => _MisAsistenciasScreenState();
}

class _MisAsistenciasScreenState extends State<MisAsistenciasScreen> {
  late Future<List<Asistencia>> _asistenciasFuture;
  final AsistenciaService _asistenciaService = AsistenciaService();

  @override
  void initState() {
    super.initState();
    _asistenciasFuture = _loadAsistencias();
  }

  Future<List<Asistencia>> _loadAsistencias() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      throw Exception('Token no encontrado');
    }
    return _asistenciaService.getHistorialAsistencias(widget.user.id, token);
  }

  Color _getEstadoColor(String estado) {
    switch (estado.toUpperCase()) {
      case 'PUNTUAL':
      case 'PRESENTE':
        return Colors.green.shade600;
      case 'TARDE':
      case 'TARDANZA':
        return Colors.orange.shade600;
      case 'AUSENTE':
        return Colors.red.shade600;
      case 'JUSTIFICADO':
        return Colors.blue.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData _getEstadoIcon(String estado) {
    switch (estado.toUpperCase()) {
      case 'PUNTUAL':
      case 'PRESENTE':
        return Icons.check_circle;
      case 'TARDE':
      case 'TARDANZA':
        return Icons.watch_later;
      case 'AUSENTE':
        return Icons.cancel;
      case 'JUSTIFICADO':
        return Icons.assignment_turned_in;
      default:
        return Icons.help_outline;
    }
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }

  Future<void> _recargarAsistencias() async {
    setState(() {
      _asistenciasFuture = _loadAsistencias();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Asistencias'),
        backgroundColor: Colors.blue.shade800,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _recargarAsistencias,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Header informativo
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.shade800,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Historial de Asistencias',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Consulta tu registro de asistencia a eventos',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Lista de asistencias
          Expanded(
            child: FutureBuilder<List<Asistencia>>(
              future: _asistenciasFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Cargando asistencias...',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error al cargar asistencias',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _recargarAsistencias,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade800,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_available_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tienes asistencias registradas',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tu historial de asistencias aparecerá aquí',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final asistencias = snapshot.data!;

                return RefreshIndicator(
                  onRefresh: _recargarAsistencias,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: asistencias.length,
                    itemBuilder: (context, index) {
                      final asistencia = asistencias[index];
                      final estadoColor = _getEstadoColor(asistencia.estado);

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Fila superior: Estado y fecha
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: estadoColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: estadoColor.withOpacity(0.3),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          _getEstadoIcon(asistencia.estado),
                                          color: estadoColor,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          asistencia.estado,
                                          style: TextStyle(
                                            color: estadoColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    _formatearFecha(asistencia.fecha),
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // Nombre del evento
                              Text(
                                asistencia.nombreEvento,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade800, // CORREGIDO: sin const
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),

                              const SizedBox(height: 8),

                              // Información adicional en columnas
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Lugar
                                  if (asistencia.lugar != null && asistencia.lugar!.isNotEmpty)
                                    _buildInfoRow(
                                      icon: Icons.location_on,
                                      text: asistencia.lugar!,
                                    ),

                                  // Programa
                                  if (asistencia.programa != null && asistencia.programa!.isNotEmpty)
                                    _buildInfoRow(
                                      icon: Icons.school,
                                      text: asistencia.programa!,
                                    ),

                                  // Periodo
                                  if (asistencia.periodo != null && asistencia.periodo!.isNotEmpty)
                                    _buildInfoRow(
                                      icon: Icons.calendar_today,
                                      text: asistencia.periodo!,
                                    ),
                                ],
                              ),

                              // Observación si existe
                              if (asistencia.observacion != null && asistencia.observacion!.isNotEmpty)
                                Column(
                                  children: [
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.info_outline,
                                            color: Colors.blue.shade600,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              asistencia.observacion!,
                                              style: TextStyle(
                                                color: Colors.grey.shade700,
                                                fontSize: 12,
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({required IconData icon, required String text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.grey.shade600,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}