import 'package:appmovilaes/models/user_model.dart';
import 'package:flutter/material.dart';

class VerAsistenciasLiderScreen extends StatelessWidget {
  final UserModel user;

  const VerAsistenciasLiderScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ver Asistencias'),
        backgroundColor: Colors.blue.shade800,
      ),
      body: const Center(
        child: Text('Pantalla para Ver Asistencias (Líder)'),
      ),
    );
  }
}
