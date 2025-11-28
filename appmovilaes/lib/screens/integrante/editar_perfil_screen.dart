// editar_perfil_screen.dart - VERSIÓN MEJORADA
import 'package:appmovilaes/models/user_model.dart';
import 'package:appmovilaes/services/user_service.dart';
import 'package:flutter/material.dart';

class EditarPerfilScreen extends StatefulWidget {
  final UserModel user;
  final String token;
  final Function(UserModel) onPerfilEditado;

  const EditarPerfilScreen({
    super.key,
    required this.user,
    required this.token,
    required this.onPerfilEditado,
  });

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _documentoController;
  late TextEditingController _correoController;
  late TextEditingController _celularController;
  late TextEditingController _correoInstitucionalController;
  late TextEditingController _codigoEstudianteController;
  late TextEditingController _paisController;
  late TextEditingController _religionController;
  late TextEditingController _fechaNacimientoController;

  final UserService _userService = UserService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.user.nombreCompleto);
    _documentoController = TextEditingController(text: widget.user.documento);
    _correoController = TextEditingController(text: widget.user.correo);
    _celularController = TextEditingController(text: widget.user.celular);
    _correoInstitucionalController =
        TextEditingController(text: widget.user.correoInstitucional);
    _codigoEstudianteController =
        TextEditingController(text: widget.user.codigoEstudiante);
    _paisController = TextEditingController(text: widget.user.pais);
    _religionController = TextEditingController(text: widget.user.religion);
    _fechaNacimientoController =
        TextEditingController(text: widget.user.fechaNacimiento);
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _documentoController.dispose();
    _correoController.dispose();
    _celularController.dispose();
    _correoInstitucionalController.dispose();
    _codigoEstudianteController.dispose();
    _paisController.dispose();
    _religionController.dispose();
    _fechaNacimientoController.dispose();
    super.dispose();
  }

  Future<void> _guardarCambios() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;

    setState(() {
      _isLoading = true;
    });

    final userActualizado = UserModel(
      id: widget.user.id,
      username: widget.user.username,
      token: widget.token,
      nombreCompleto: _nombreController.text,
      documento: _documentoController.text,
      correo: _correoController.text,
      celular: _celularController.text,
      correoInstitucional: _correoInstitucionalController.text,
      codigoEstudiante: _codigoEstudianteController.text,
      pais: _paisController.text,
      religion: _religionController.text,
      fechaNacimiento: _fechaNacimientoController.text,
      nombreRol: widget.user.nombreRol,
      periodo: widget.user.periodo,
      tipoPersona: widget.user.tipoPersona,
    );

    final resultado = await _userService.actualizarPerfil(
      userId: widget.user.id,
      user: userActualizado,
      token: widget.token,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    final mensaje = resultado['message'] ??
        (resultado['success'] == true
            ? '¡Perfil actualizado exitosamente!'
            : 'Error desconocido.');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: resultado['success'] == true
            ? Colors.green.shade600
            : Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );

    if (resultado['success'] == true) {
      widget.onPerfilEditado(userActualizado);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Perfil'),
        backgroundColor: Colors.blue.shade800,
        elevation: 0,
        actions: [
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
      backgroundColor: Colors.grey.shade50,
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Header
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
                    radius: 40,
                    backgroundColor: Colors.white.withOpacity(0.9),
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.blue.shade800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Edita tu información personal',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            // Formulario
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSectionTitle('Información Principal'),
                  _buildTextField(
                    controller: _nombreController,
                    label: 'Nombre Completo',
                    icon: Icons.person,
                    isRequired: true,
                  ),
                  _buildTextField(
                    controller: _documentoController,
                    label: 'Documento',
                    icon: Icons.credit_card,
                    isRequired: true,
                  ),

                  _buildSectionTitle('Información Académica'),
                  _buildTextField(
                    controller: _codigoEstudianteController,
                    label: 'Código de Estudiante',
                    icon: Icons.school,
                  ),
                  _buildTextField(
                    controller: _correoInstitucionalController,
                    label: 'Correo Institucional',
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  _buildSectionTitle('Información de Contacto'),
                  _buildTextField(
                    controller: _correoController,
                    label: 'Correo Personal',
                    icon: Icons.alternate_email,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  _buildTextField(
                    controller: _celularController,
                    label: 'Celular',
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                  ),

                  _buildSectionTitle('Información Personal'),
                  _buildTextField(
                    controller: _paisController,
                    label: 'País',
                    icon: Icons.public,
                  ),
                  _buildTextField(
                    controller: _religionController,
                    label: 'Religión',
                    icon: Icons.psychology,
                  ),
                  _buildTextField(
                    controller: _fechaNacimientoController,
                    label: 'Fecha de Nacimiento (YYYY-MM-DD)',
                    icon: Icons.calendar_today,
                    keyboardType: TextInputType.datetime,
                  ),

                  const SizedBox(height: 30),
                  _buildSaveButton(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blue.shade700),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade400),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        keyboardType: keyboardType,
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            return 'Este campo es obligatorio';
          }
          if (keyboardType == TextInputType.emailAddress && value!.isNotEmpty) {
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Ingrese un correo válido';
            }
          }
          return null;
        },
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _guardarCambios,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade800,
          foregroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: _isLoading
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : const Text(
          'Guardar Cambios',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}