import 'package:appmovilaes/models/user_model.dart';
import 'package:appmovilaes/services/auth_service.dart';
import 'package:appmovilaes/screens/dashboard_screen.dart';
import 'package:appmovilaes/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  String _username = '';
  String _nombreCompleto = '';
  String _correo = '';
  String _documento = '';
  String _clave = '';
  String _confirmarClave = '';

  bool _isLoading = false;
  bool _obscureClave = true;
  bool _obscureConfirmarClave = true;
  String? _errorMessage;

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (_clave != _confirmarClave) {
        setState(() {
          _errorMessage = 'Las contraseñas no coinciden.';
        });
        return;
      }

      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final result = await _authService.register(
        user: _username,
        nombreCompleto: _nombreCompleto,
        correo: _correo,
        documento: _documento,
        clave: _clave,
      );

      setState(() {
        _isLoading = false;
      });

      if (result['success'] && result['data'] != null) {
        final user = result['data'] as UserModel;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', user.token);

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DashboardScreen(user: user)),
          );
        }
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Ocurrió un error durante el registro.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Fondo con imagen específica para Registro
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/register.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // 2. Gradiente oscuro para legibilidad (Igual que Login)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.6),
                  Colors.black.withOpacity(0.4),
                  Colors.black.withOpacity(0.6),
                ],
              ),
            ),
          ),
          // 3. Contenido
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildAppLogo(),
                    _buildRegisterCard(),
                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppLogo() {
    return Container(
      margin: const EdgeInsets.only(bottom: 30),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 5)
                ),
              ],
            ),
            child: Icon(Icons.person_add, size: 50, color: Colors.blue.shade700),
          ),
          const SizedBox(height: 20),
          Text(
            'ESCUELA SABÁTICA',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.5,
              shadows: [
                Shadow(blurRadius: 10, color: Colors.black.withOpacity(0.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterCard() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15), // Fondo traslúcido
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Text(
              'Crear Cuenta',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Completa tus datos para registrarte',
              style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 15),
            ),
            const SizedBox(height: 24),

            // Campo Usuario
            _buildTextField(
              label: 'Usuario',
              icon: Icons.person_outline,
              onSaved: (value) => _username = value!,
              validator: (value) => value!.isEmpty ? 'Por favor, ingrese un usuario' : null,
            ),
            const SizedBox(height: 16),

            // Campo Nombre Completo
            _buildTextField(
              label: 'Nombre Completo',
              icon: Icons.badge_outlined,
              onSaved: (value) => _nombreCompleto = value!,
              validator: (value) => value!.isEmpty ? 'Por favor, ingrese su nombre completo' : null,
            ),
            const SizedBox(height: 16),

            // Campo Correo Electrónico
            _buildTextField(
              label: 'Correo Electrónico',
              icon: Icons.email_outlined,
              inputType: TextInputType.emailAddress,
              onSaved: (value) => _correo = value!,
              validator: (value) => value!.isEmpty || !value.contains('@') ? 'Por favor, ingrese un correo válido' : null,
            ),
            const SizedBox(height: 16),

            // Campo Documento
            _buildTextField(
              label: 'Documento (DNI)',
              icon: Icons.credit_card_outlined,
              inputType: TextInputType.number,
              onSaved: (value) => _documento = value!,
              validator: (value) => value!.isEmpty ? 'Por favor, ingrese su documento' : null,
            ),
            const SizedBox(height: 16),

            // Campo Clave
            _buildPasswordField(
              label: 'Clave',
              obscureText: _obscureClave,
              onToggleVisibility: () => setState(() => _obscureClave = !_obscureClave),
              onSaved: (value) => _clave = value!,
              validator: (value) => value!.isEmpty || value.length < 6 ? 'Mínimo 6 caracteres' : null,
            ),
            const SizedBox(height: 16),

            // Campo Confirmar Clave
            _buildPasswordField(
              label: 'Confirmar Clave',
              obscureText: _obscureConfirmarClave,
              onToggleVisibility: () => setState(() => _obscureConfirmarClave = !_obscureConfirmarClave),
              onSaved: (value) => _confirmarClave = value!,
              validator: (value) => value!.isEmpty ? 'Confirme su clave' : null,
            ),
            const SizedBox(height: 32),

            // Botón de Registro
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 5,
                  shadowColor: Colors.blue.shade900.withOpacity(0.5),
                ),
                child: _isLoading
                    ? const SizedBox(
                  height: 20, width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                )
                    : const Text('Registrarme', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ),

            // Mensaje de error
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade300, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_errorMessage!, style: TextStyle(color: Colors.red.shade100, fontSize: 14)),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Enlace para ir al Login
            TextButton(
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen())),
              child: RichText(
                text: TextSpan(
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
                  children: [
                    const TextSpan(text: '¿Ya tienes una cuenta? '),
                    TextSpan(
                      text: 'Inicia Sesión',
                      style: TextStyle(color: Colors.blue.shade200, fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper para campos de texto normales
  Widget _buildTextField({
    required String label,
    required IconData icon,
    required FormFieldSetter<String> onSaved,
    required FormFieldValidator<String> validator,
    TextInputType inputType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 3))],
      ),
      child: TextFormField(
        style: const TextStyle(color: Colors.white, fontSize: 16),
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Container(margin: const EdgeInsets.all(12), child: Icon(icon, color: Colors.white.withOpacity(0.8))),
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.3))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          errorStyle: TextStyle(color: Colors.red.shade200),
        ),
        validator: validator,
        onSaved: onSaved,
      ),
    );
  }

  // Helper para campos de contraseña
  Widget _buildPasswordField({
    required String label,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    required FormFieldSetter<String> onSaved,
    required FormFieldValidator<String> validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 3))],
      ),
      child: TextFormField(
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Container(margin: const EdgeInsets.all(12), child: Icon(Icons.lock_outline, color: Colors.white.withOpacity(0.8))),
          suffixIcon: IconButton(
            icon: Icon(obscureText ? Icons.visibility_off : Icons.visibility, color: Colors.white.withOpacity(0.7)),
            onPressed: onToggleVisibility,
          ),
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.3))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          errorStyle: TextStyle(color: Colors.red.shade200),
        ),
        obscureText: obscureText,
        validator: validator,
        onSaved: onSaved,
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Text(
            'Sistema de Gestión',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'Versión 1.0',
            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
          ),
        ],
      ),
    );
  }
}