// mi_perfil_screen.dart - VERSIÓN CON RESTRICCIÓN PARA INTEGRANTES
import 'package:appmovilaes/models/user_model.dart';
import 'package:appmovilaes/screens/integrante/editar_perfil_screen.dart';
import 'package:appmovilaes/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MiPerfilScreen extends StatefulWidget {
  final UserModel user;

  const MiPerfilScreen({super.key, required this.user});

  @override
  State<MiPerfilScreen> createState() => _MiPerfilScreenState();
}

class _MiPerfilScreenState extends State<MiPerfilScreen> {
  late UserModel _user;
  final UserService _userService = UserService();
  bool _isLoading = true;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _cargarPerfilCompleto();
  }

  Future<void> _cargarPerfilCompleto() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token != null) {
        final userProfileFromServer = await _userService.getMiPerfil(token);

        // DEBUG: Verificar qué datos recibimos
        print('=== DATOS RECIBIDOS DEL SERVIDOR ===');
        print('correo: ${userProfileFromServer.correo}');
        print('correoInstitucional: ${userProfileFromServer.correoInstitucional}');
        print('celular: ${userProfileFromServer.celular}');
        print('====================================');

        setState(() {
          _user = UserModel(
            id: userProfileFromServer.id,
            username: userProfileFromServer.username.isNotEmpty
                ? userProfileFromServer.username
                : _user.username,
            token: _user.token,
            nombreRol: userProfileFromServer.nombreRol ?? _user.nombreRol,
            periodo: userProfileFromServer.periodo ?? _user.periodo,
            nombreCompleto: userProfileFromServer.nombreCompleto ?? _user.nombreCompleto,
            documento: userProfileFromServer.documento ?? _user.documento,
            correo: userProfileFromServer.correo,
            celular: userProfileFromServer.celular,
            correoInstitucional: userProfileFromServer.correoInstitucional,
            codigoEstudiante: userProfileFromServer.codigoEstudiante ?? _user.codigoEstudiante,
            pais: userProfileFromServer.pais,
            religion: userProfileFromServer.religion,
            fechaNacimiento: userProfileFromServer.fechaNacimiento,
            tipoPersona: userProfileFromServer.tipoPersona,
          );
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error al cargar perfil completo: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onPerfilEditado(UserModel userActualizado) {
    setState(() {
      _user = userActualizado;
    });
  }

  Future<void> _navegarAEditarPerfil() async {
    // 🔒 RESTRICCIÓN PARA INTEGRANTES
    if (_user.nombreRol?.toUpperCase() == 'INTEGRANTE') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Contacta con el administrador para editar tu perfil.'),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    if (_isNavigating) return;

    setState(() {
      _isNavigating = true;
    });

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Error: No se pudo encontrar el token de sesión.'),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
      setState(() {
        _isNavigating = false;
      });
      return;
    }

    try {
      // Usamos el usuario actual que ya tiene los datos completos
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditarPerfilScreen(
              user: _user, // Usamos _user que ya tiene los datos completos
              token: token,
              onPerfilEditado: _onPerfilEditado,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar datos para editar: ${e.toString()}'),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        backgroundColor: Colors.blue.shade800,
        elevation: 0,
      ),
      backgroundColor: Colors.grey.shade50,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Header con información principal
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
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white.withOpacity(0.9),
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.blue.shade800,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _user.nombreCompleto ?? 'Nombre no disponible',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _user.nombreRol ?? 'Rol no disponible',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 4),
                if (_user.codigoEstudiante != null)
                  Text(
                    _user.codigoEstudiante!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Información del perfil
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildInfoSection(
                  title: 'Información Académica',
                  icon: Icons.school,
                  children: [
                    _buildInfoItem(
                      icon: Icons.person_outline,
                      label: 'Nombre de usuario',
                      value: _user.username,
                    ),
                    _buildInfoItem(
                      icon: Icons.credit_card,
                      label: 'Documento',
                      value: _user.documento ?? 'No disponible',
                    ),
                    _buildInfoItem(
                      icon: Icons.badge,
                      label: 'Código de Estudiante',
                      value: _user.codigoEstudiante ?? 'No disponible',
                    ),
                    _buildInfoItem(
                      icon: Icons.work,
                      label: 'Rol',
                      value: _user.nombreRol ?? 'No disponible',
                    ),
                    _buildInfoItem(
                      icon: Icons.calendar_today,
                      label: 'Periodo',
                      value: _user.periodo ?? 'No disponible',
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildInfoSection(
                  title: 'Información de Contacto',
                  icon: Icons.contact_mail,
                  children: [
                    _buildInfoItem(
                      icon: Icons.email,
                      label: 'Correo Personal',
                      value: _user.correo ?? 'No disponible',
                    ),
                    _buildInfoItem(
                      icon: Icons.school,
                      label: 'Correo Institucional',
                      value: _user.correoInstitucional ?? 'No disponible',
                    ),
                    _buildInfoItem(
                      icon: Icons.phone,
                      label: 'Celular',
                      value: _user.celular ?? 'No disponible',
                    ),
                  ],
                ),
                if (_user.pais != null || _user.religion != null || _user.fechaNacimiento != null) ...[
                  const SizedBox(height: 20),
                  _buildInfoSection(
                    title: 'Información Personal',
                    icon: Icons.person_pin,
                    children: [
                      if (_user.pais != null)
                        _buildInfoItem(
                          icon: Icons.public,
                          label: 'País',
                          value: _user.pais!,
                        ),
                      if (_user.religion != null)
                        _buildInfoItem(
                          icon: Icons.psychology,
                          label: 'Religión',
                          value: _user.religion!,
                        ),
                      if (_user.fechaNacimiento != null)
                        _buildInfoItem(
                          icon: Icons.cake,
                          label: 'Fecha de Nacimiento',
                          value: _user.fechaNacimiento!,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navegarAEditarPerfil,
        backgroundColor: Colors.blue.shade800,
        child: _isNavigating
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(Icons.edit, color: Colors.white),
      ),
    );
  }

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey.shade600, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}