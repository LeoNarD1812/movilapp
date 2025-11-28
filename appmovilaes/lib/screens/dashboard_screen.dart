import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- MODELOS ---
import 'package:appmovilaes/models/menu_group_model.dart';
import 'package:appmovilaes/models/menu_item_model.dart';
import 'package:appmovilaes/models/user_model.dart';

// --- SERVICIOS ---
import 'package:appmovilaes/services/asistencia_service.dart';
import 'package:appmovilaes/services/menu_service.dart';

// --- PANTALLAS (INTEGRANTE) ---
import 'package:appmovilaes/screens/integrante/mis_asistencias_screen.dart';
import 'package:appmovilaes/screens/integrante/qr_scanner_screen.dart';
import 'package:appmovilaes/screens/integrante/mi_perfil_screen.dart';
import 'package:appmovilaes/screens/login_screen.dart';

// --- PANTALLAS (LIDER) ---
import 'package:appmovilaes/screens/lider/mis_grupos_screen.dart';
import 'package:appmovilaes/screens/lider/registrar_asistencia_lider_screen.dart';
import 'package:appmovilaes/screens/lider/ver_asistencias_lider_screen.dart';
import 'package:appmovilaes/screens/lider/ver_participantes_screen.dart';

class DashboardScreen extends StatefulWidget {
  final UserModel user;
  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<dynamic>> _menuFuture;
  final MenuService _menuService = MenuService();
  final AsistenciaService _asistenciaService = AsistenciaService();

  final List<Color> _menuColors = [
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
    _menuFuture = _getFlatMenu();
  }

  Future<List<dynamic>> _getFlatMenu() async {
    final menuGroups = await _menuService.getMenuByUser(widget.user.username);
    final List<dynamic> flatList = [];

    for (var group in menuGroups) {
      final String groupPath = group.path?.trim().toLowerCase() ?? '';
      if (groupPath.isNotEmpty) {
        if (groupPath != '/dashboard') {
          flatList.add(group);
        }
      } else {
        for (var item in group.items) {
          final String itemPath = item.path.trim().toLowerCase();
          if (itemPath != '/dashboard') {
            flatList.add(item);
          }
        }
      }
    }
    return flatList;
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  Future<void> _escanearYRegistrar() async {
    if (!mounted) return;
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    final qrCode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const QrScannerScreen()),
    );

    if (qrCode == null) return;

    try {
      final qrData = json.decode(qrCode);

      // --- INICIO DE LA NUEVA VALIDACIÓN DE ZONA HORARIA ---
      final int tolerancia = qrData['toleranciaMinutos'] ?? 0;
      final DateTime ahora = DateTime.now();
      late final DateTime horaLimite;

      // Se prioriza el nuevo campo 'horaFinISO' que incluye zona horaria
      if (qrData['horaFinISO'] != null) {
        // DateTime.parse maneja automáticamente el formato ISO 8601
        final DateTime horaFinDesdeISO = DateTime.parse(qrData['horaFinISO']);
        horaLimite = horaFinDesdeISO.add(Duration(minutes: tolerancia));
      } else {
        // Lógica de respaldo para QR antiguos (menos precisa)
        final String? fechaStr = qrData['fecha'];
        final String? horaFinStr = qrData['horaFin'];
        if (fechaStr == null || horaFinStr == null) {
          throw const FormatException('El QR no contiene una fecha/hora válida.');
        }
        final DateTime fechaQr = DateTime.parse(fechaStr.split('T')[0]);
        final partsHoraFin = horaFinStr.split(':');
        final DateTime horaFinLocal = DateTime(
          fechaQr.year,
          fechaQr.month,
          fechaQr.day,
          int.parse(partsHoraFin[0]),
          int.parse(partsHoraFin[1]),
        );
        horaLimite = horaFinLocal.add(Duration(minutes: tolerancia));
      }

      // La comparación final es la misma, pero ahora 'horaLimite' es precisa
      if (ahora.isAfter(horaLimite)) {
        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text('La sesión ha finalizado. No se puede registrar asistencia.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      // --- FIN DE LA NUEVA VALIDACIÓN ---

      final eventoId = int.tryParse(qrData['eventoEspecificoId'].toString());
      if (eventoId == null) {
        throw const FormatException('ID de evento no válido en el QR.');
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        scaffoldMessenger.showSnackBar(const SnackBar(
            content: Text('Error: Sesión no válida. Por favor, inicie sesión de nuevo.')));
        if (mounted) Navigator.pop(context);
        return;
      }

      final resultado = await _asistenciaService.registrarAsistenciaPorQR(
        eventoEspecificoId: eventoId,
        personaId: widget.user.id,
        token: token,
        latitud: null,
        longitud: null,
      );

      if (mounted) Navigator.pop(context);

      final mensaje = resultado['message'] ??
          (resultado['success'] == true
              ? '¡Asistencia registrada!'
              : 'Error desconocido.');
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor:
              resultado['success'] == true ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Error: El código QR no es válido o está corrupto. $e')));
      return;
    }
  }

  // --- FUNCIONES DE NAVEGACIÓN ---
  void _navegarAPerfil() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => MiPerfilScreen(user: widget.user)));
  }

  void _navegarAAsistencias() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => MisAsistenciasScreen(user: widget.user)));
  }

  void _navegarAMisGrupos() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => MisGruposScreen(user: widget.user)));
  }

  void _navegarARegistrarAsistenciaLider() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => RegistrarAsistenciaLiderScreen(user: widget.user)));
  }

  void _navegarAVerAsistenciasLider() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => VerAsistenciasLiderScreen(user: widget.user)));
  }

  void _navegarAVerParticipantes() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => VerParticipantesScreen(user: widget.user)));
  }

  // --- LÓGICA DE ICONOS ORIGINAL ---
  IconData _getIconByPath(String path) {
    final p = path.trim().toLowerCase();

    if (p == '/matriculas') return Icons.assignment_ind_rounded;
    if (p.contains('importar')) return Icons.upload_file_rounded;
    if (p == '/sedes') return Icons.business_rounded;
    if (p == '/facultades') return Icons.account_balance_rounded;
    if (p == '/programas') return Icons.school_rounded;
    if (p == '/usuarios') return Icons.people_alt_rounded;
    if (p == '/roles') return Icons.admin_panel_settings_rounded;
    if (p.contains('configuracion')) return Icons.settings_rounded;
    if (p == '/grupos-generales') return Icons.groups_rounded;
    if (p == '/grupos-pequenos') return Icons.diversity_3_rounded;
    if (p == '/eventos-generales') return Icons.event_available_rounded;
    if (p.contains('eventos-especificos')) return Icons.access_time_filled_rounded;
    if (p == '/reportes') return Icons.bar_chart_rounded;
    if (p.contains('grupos-pequenos/lider') || p.contains('mis grupos')) return Icons.groups_3_rounded;
    if (p.contains('registrar')) return Icons.playlist_add_check_circle_rounded;
    if (p == '/asistencias') return Icons.analytics_rounded;
    if (p.contains('participantes')) return Icons.manage_accounts_rounded;
    if (p.contains('persona') || p.contains('historial') || p.contains('my-profile')) {
      if (p.contains('asistencias')) return Icons.history_edu_rounded;
      return Icons.person_rounded;
    }
    if (p.contains('escanear')) return Icons.qr_code_scanner_rounded;
    if (p.contains('perfil')) return Icons.person_rounded;
    if (p.contains('periodos')) return Icons.date_range_rounded;

    return Icons.circle_notifications_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'PANEL DE ${widget.user.nombreRol?.toUpperCase() ?? 'USUARIO'}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            color: Colors.white,
            tooltip: 'Cerrar Sesión',
            onPressed: _logout,
          ),
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _menuFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error al cargar el menú: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No se encontraron opciones de menú.'));
                }

                final flatMenuItems = snapshot.data!;

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: flatMenuItems.length,
                  itemBuilder: (context, index) {
                    final item = flatMenuItems[index];
                    final color = _menuColors[index % _menuColors.length];

                    String label;
                    String path;

                    if (item is MenuGroupModel) {
                      label = item.name;
                      path = item.path!;
                    } else if (item is MenuItemModel) {
                      label = item.label;
                      path = item.path;
                    } else {
                      return const SizedBox.shrink();
                    }

                    VoidCallback? onTap;
                    final lowerCasePath = path.trim().toLowerCase();
                    final IconData iconToUse = _getIconByPath(path);

                    switch (lowerCasePath) {
                      case '/asistencias/escanear':
                        onTap = _escanearYRegistrar;
                        break;
                      case '/asistencias/persona':
                        onTap = _navegarAAsistencias;
                        break;
                      case '/personas/my-profile':
                        onTap = _navegarAPerfil;
                        break;
                      case '/grupos-pequenos/lider':
                        onTap = _navegarAMisGrupos;
                        break;
                      case '/asistencias/registrar':
                        onTap = _navegarARegistrarAsistenciaLider;
                        break;
                      case '/asistencias':
                        onTap = _navegarAVerAsistenciasLider;
                        break;
                      case '/participantes':
                        onTap = _navegarAVerParticipantes;
                        break;
                      default:
                        onTap = () => print('Acción no definida para: $path');
                    }

                    return _buildMenuCard(
                      label: label,
                      icon: iconToUse,
                      color: color,
                      onTap: onTap,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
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
            widget.user.nombreCompleto ?? 'Usuario',
            style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
          const SizedBox(height: 5),
          Text(
            widget.user.codigoEstudiante ?? 'Sin código',
            style: const TextStyle(fontSize: 15, color: Colors.white70),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoChip('Documento', widget.user.documento ?? 'N/A'),
              _buildInfoChip('Periodo', widget.user.periodo ?? 'N/A'),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildMenuCard(
      {required String label,
        required IconData icon,
        required Color color,
        required VoidCallback? onTap}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}