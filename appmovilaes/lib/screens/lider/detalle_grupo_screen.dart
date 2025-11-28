import 'package:appmovilaes/models/grupo_participante_model.dart';
import 'package:appmovilaes/models/grupo_pequeno_model.dart';
import 'package:appmovilaes/screens/lider/agregar_participante_screen.dart';
import 'package:appmovilaes/services/grupo_participante_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetalleGrupoScreen extends StatefulWidget {
  final GrupoPequeno grupo;

  const DetalleGrupoScreen({super.key, required this.grupo});

  @override
  State<DetalleGrupoScreen> createState() => _DetalleGrupoScreenState();
}

class _DetalleGrupoScreenState extends State<DetalleGrupoScreen> {
  final GrupoParticipanteService _participanteService = GrupoParticipanteService();
  List<GrupoParticipante> _participantes = [];
  bool _isLoading = true;
  String? _error;
  final List<Color> _avatarColors = [
    Colors.blue.shade700,
    Colors.green.shade600,
    Colors.orange.shade700,
    Colors.purple.shade600,
    Colors.red.shade600,
    Colors.teal.shade600,
  ];

  // Variable para almacenar el contador actualizado de participantes
  int _participantesActualesCount = 0;

  @override
  void initState() {
    super.initState();
    _participantesActualesCount = widget.grupo.participantesActuales;
    _refrescarDatos();
  }

  Future<void> _refrescarDatos() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) throw Exception('Token no encontrado');

      final participantes = await _participanteService.getParticipantesPorGrupo(widget.grupo.id, token);

      if (mounted) {
        setState(() {
          _participantes = participantes.where((p) => p.estado == 'ACTIVO').toList();
          // Actualizar el contador de participantes actuales
          _participantesActualesCount = _participantes.length;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _removerParticipante(GrupoParticipante participante) async {
    final bool? confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: Text('¿Estás seguro de que quieres remover a ${participante.personaNombre} del grupo?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar')
          ),
          TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Remover', style: TextStyle(color: Colors.red))
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );

    if (confirmado == true) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null) {
        _mostrarSnackBar('Error de sesión', false);
        return;
      }

      final success = await _participanteService.removerParticipante(participante.id, token);

      if (success) {
        _mostrarSnackBar('Participante removido', true);
        _refrescarDatos(); // Se actualizan todos los datos
      } else {
        _mostrarSnackBar('Error al remover participante', false);
      }
    }
  }

  Future<void> _agregarParticipante(int personaId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      _mostrarSnackBar('Error de sesión', false);
      return;
    }

    final success = await _participanteService.agregarParticipante(widget.grupo.id, personaId, token);

    if (success) {
      _mostrarSnackBar('Participante agregado', true);
      _refrescarDatos(); // Se actualizan todos los datos
    } else {
      _mostrarSnackBar('Error al agregar participante', false);
    }
  }

  void _mostrarSnackBar(String mensaje, bool esExitoso) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: esExitoso ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _navegarAAgregarParticipante() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgregarParticipanteScreen(
          eventoGeneralId: widget.grupo.eventoGeneralId,
          onParticipanteAgregado: (personaId) {
            _agregarParticipante(personaId);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final porcentaje = widget.grupo.capacidadMaxima > 0
        ? (_participantesActualesCount / widget.grupo.capacidadMaxima)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.grupo.nombre),
        backgroundColor: Colors.blue.shade800,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refrescarDatos,
            tooltip: 'Refrescar',
          ),
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: Column(
        children: [
          _buildHeader(porcentaje),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navegarAAgregarParticipante,
        backgroundColor: Colors.blue.shade800,
        child: const Icon(Icons.person_add, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade600),
            const SizedBox(height: 16),
            Text(
              'Error: $_error',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _refrescarDatos,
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
    }
    if (_participantes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.group_off, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No hay participantes activos',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Agrega participantes usando el botón +',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _participantes.length,
      itemBuilder: (context, index) {
        final participante = _participantes[index];
        final color = _avatarColors[index % _avatarColors.length];

        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              foregroundColor: color,
              child: Text(
                participante.personaNombre.isNotEmpty
                    ? participante.personaNombre[0].toUpperCase()
                    : '?',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              participante.personaNombre,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            subtitle: Text(
              'Código: ${participante.personaCodigo ?? 'N/A'}',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            trailing: Container(
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: IconButton(
                icon: Icon(Icons.delete, color: Colors.red.shade600, size: 20),
                onPressed: () => _removerParticipante(participante),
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
  }

  Widget _buildHeader(double porcentaje) {
    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.blue.shade800,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.grupo.nombre,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Líder', widget.grupo.liderNombre ?? 'No asignado'),
          const SizedBox(height: 8),
          _buildInfoRow('Capacidad', '$_participantesActualesCount / ${widget.grupo.capacidadMaxima}'),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: porcentaje,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(
              porcentaje >= 1 ? Colors.red.shade400 : Colors.green.shade400,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 8),
          Text(
            '${(porcentaje * 100).toStringAsFixed(1)}% de capacidad',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}