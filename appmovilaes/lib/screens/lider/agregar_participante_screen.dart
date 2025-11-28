import 'package:appmovilaes/models/participante_disponible_model.dart';
import 'package:appmovilaes/services/grupo_pequeno_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AgregarParticipanteScreen extends StatefulWidget {
  final int eventoGeneralId;
  final Function(int) onParticipanteAgregado;

  const AgregarParticipanteScreen({
    super.key,
    required this.eventoGeneralId,
    required this.onParticipanteAgregado,
  });

  @override
  State<AgregarParticipanteScreen> createState() => _AgregarParticipanteScreenState();
}

class _AgregarParticipanteScreenState extends State<AgregarParticipanteScreen> {
  late Future<List<ParticipanteDisponible>> _participantesFuture;
  final GrupoPequenoService _grupoService = GrupoPequenoService();
  final List<Color> _avatarColors = [
    Colors.blue.shade700,
    Colors.green.shade600,
    Colors.orange.shade700,
    Colors.purple.shade600,
    Colors.red.shade600,
    Colors.teal.shade600,
  ];

  @override
  void initState() {
    super.initState();
    _participantesFuture = _loadParticipantesDisponibles();
  }

  Future<List<ParticipanteDisponible>> _loadParticipantesDisponibles() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      throw Exception('Token no encontrado');
    }
    final participantes = await _grupoService.getParticipantesDisponibles(widget.eventoGeneralId, token);
    // Filtrar para mostrar solo los que no están inscritos
    return participantes.where((p) => !p.yaInscrito).toList();
  }

  void _refrescarParticipantes() {
    setState(() {
      _participantesFuture = _loadParticipantesDisponibles();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar Participante'),
        backgroundColor: Colors.blue.shade800,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(25),
            bottomRight: Radius.circular(25),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refrescarParticipantes,
            tooltip: 'Refrescar',
          ),
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: FutureBuilder<List<ParticipanteDisponible>>(
        future: _participantesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red.shade600),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${snapshot.error}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _refrescarParticipantes,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade800,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.group_off, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'No hay participantes disponibles',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Todos los participantes ya están inscritos en este grupo',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final participantes = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: participantes.length,
            itemBuilder: (context, index) {
              final participante = participantes[index];
              final color = _avatarColors[index % _avatarColors.length];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.2),
                    foregroundColor: color,
                    child: Text(
                      participante.nombreCompleto.isNotEmpty
                          ? participante.nombreCompleto[0].toUpperCase()
                          : '?',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    participante.nombreCompleto,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    participante.documento ?? 'Sin documento',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  trailing: Container(
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: IconButton(
                      icon: Icon(Icons.add_circle, color: Colors.green.shade700),
                      onPressed: () {
                        widget.onParticipanteAgregado(participante.personaId);
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}