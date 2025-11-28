import 'package:appmovilaes/models/participante_asistencia_model.dart';
import 'package:appmovilaes/models/sesion_model.dart';
import 'package:appmovilaes/services/asistencia_service.dart';
import 'package:flutter/material.dart';

class ListaAsistenciaPage extends StatefulWidget {
  final Sesion sesion;
  final int liderId;
  final String token; // FIX: Added token

  const ListaAsistenciaPage(
      {super.key,
      required this.sesion,
      required this.liderId,
      required this.token}); // FIX: Added token

  @override
  State<ListaAsistenciaPage> createState() => _ListaAsistenciaPageState();
}

class _ListaAsistenciaPageState extends State<ListaAsistenciaPage> {
  List<ParticipanteAsistencia> _listaLlamado = [];
  List<ParticipanteAsistencia> _filteredList = [];
  bool _loading = true;
  String? _error;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarLista();
    _searchController.addListener(_filterList);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterList);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _cargarLista() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });
      // FIX: Use named parameters and pass token
      final data = await AsistenciaService().getListaLlamado(
          eventoEspecificoId: widget.sesion.idEventoEspecifico,
          liderId: widget.liderId,
          token: widget.token);
      setState(() {
        _listaLlamado = data;
        _filteredList = data;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al cargar la lista: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _filterList() {
    final searchTerm = _searchController.text.toLowerCase();
    setState(() {
      _filteredList = _listaLlamado.where((p) {
        final nombre = p.nombreCompleto.toLowerCase();
        final codigo = p.codigoEstudiante?.toLowerCase() ?? '';
        final documento = p.documento?.toLowerCase() ?? '';
        return nombre.contains(searchTerm) ||
            codigo.contains(searchTerm) ||
            documento.contains(searchTerm);
      }).toList();
    });
  }

  Future<void> _handleMarcarAsistencia(int personaId, String estado) async {
    String observacion = 'Marcado por líder como: $estado';

    if (estado == 'JUSTIFICADO') {
      final motivo = await _showJustificacionDialog();
      if (motivo == null || motivo.isEmpty) return; // User cancelled
      observacion = 'JUSTIFICADO: $motivo';
    }

    final payload = {
      'eventoEspecificoId': widget.sesion.idEventoEspecifico,
      'personaId': personaId,
      'liderId': widget.liderId,
      'estado': estado,
      'observacion': observacion,
    };

    try {
      // FIX: Pass token as the second argument
      final result =
          await AsistenciaService().marcarAsistenciaManual(payload, widget.token);
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Asistencia actualizada con éxito.'),
            backgroundColor: Colors.green,
          ),
        );
        await _cargarLista(); // Reload the list to see the change
      } else {
        throw Exception(result['message'] ?? 'Error desconocido');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo marcar la asistencia: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<String?> _showJustificacionDialog() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Motivo de Justificación'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Ingrese el motivo'),
        ),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text('Aceptar'),
            onPressed: () {
              Navigator.pop(context, controller.text);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEstadoBadge(String? estado) {
    Color color;
    String text;
    switch (estado) {
      case 'PRESENTE':
        color = Colors.green;
        text = 'Presente';
        break;
      case 'TARDE':
        color = Colors.orange;
        text = 'Tarde';
        break;
      case 'AUSENTE':
        color = Colors.red;
        text = 'Ausente';
        break;
      case 'JUSTIFICADO':
        color = Colors.blue;
        text = 'Justificado';
        break;
      default:
        color = Colors.grey;
        text = 'Pendiente';
    }
    return Chip(
      label: Text(text, style: const TextStyle(color: Colors.white)),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      labelPadding: EdgeInsets.zero,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lista: ${widget.sesion.nombreSesion}'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Buscar participante...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Expanded(child: Center(child: Text(_error!)))
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _cargarLista,
                child: ListView.builder(
                  itemCount: _filteredList.length,
                  itemBuilder: (context, index) {
                    final p = _filteredList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(p.nombreCompleto,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      Text(p.codigoEstudiante ??
                                          p.documento ??
                                          ''),
                                      Text(p.grupoPequenoNombre ??
                                          'Sin grupo'),
                                    ],
                                  ),
                                ),
                                _buildEstadoBadge(p.estadoAsistencia),
                              ],
                            ),
                            const Divider(),
                            Wrap(
                              spacing: 4.0,
                              alignment: WrapAlignment.center,
                              children: [
                                _buildActionButton(
                                    'PRESENTE',
                                    Icons.check_circle,
                                    Colors.green,
                                    p),
                                _buildActionButton('TARDE',
                                    Icons.hourglass_bottom, Colors.orange, p),
                                _buildActionButton(
                                    'AUSENTE', Icons.cancel, Colors.red, p),
                                _buildActionButton('JUSTIFICADO',
                                    Icons.description, Colors.blue, p),
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
      String estado, IconData icon, Color color, ParticipanteAsistencia p) {
    final bool isCurrentState = p.estadoAsistencia == estado;
    return ElevatedButton.icon(
      icon: Icon(icon, size: 16),
      label: Text(estado),
      onPressed: isCurrentState
          ? null
          : () => _handleMarcarAsistencia(p.personaId, estado),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        disabledBackgroundColor: color.withOpacity(0.5),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }
}
