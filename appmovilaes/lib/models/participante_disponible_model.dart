class ParticipanteDisponible {
  final int personaId;
  final String nombreCompleto;
  final String? codigoEstudiante;
  final String? documento;
  final String? correo;
  final bool yaInscrito;

  ParticipanteDisponible({
    required this.personaId,
    required this.nombreCompleto,
    this.codigoEstudiante,
    this.documento,
    this.correo,
    required this.yaInscrito,
  });

  factory ParticipanteDisponible.fromJson(Map<String, dynamic> json) {
    return ParticipanteDisponible(
      personaId: json['personaId'] ?? 0,
      nombreCompleto: json['nombreCompleto'] ?? 'Sin Nombre',
      codigoEstudiante: json['codigoEstudiante'],
      documento: json['documento'],
      correo: json['correo'],
      yaInscrito: json['yaInscrito'] ?? true,
    );
  }
}
