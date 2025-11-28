class ParticipanteAsistencia {
  final int personaId;
  final String nombreCompleto;
  final String? codigoEstudiante;
  final String? documento;
  final String? grupoPequenoNombre;
  final String? estadoAsistencia;

  ParticipanteAsistencia({
    required this.personaId,
    required this.nombreCompleto,
    this.codigoEstudiante,
    this.documento,
    this.grupoPequenoNombre,
    this.estadoAsistencia,
  });

  factory ParticipanteAsistencia.fromJson(Map<String, dynamic> json) {
    return ParticipanteAsistencia(
      personaId: json['personaId'],
      nombreCompleto: json['nombreCompleto'],
      codigoEstudiante: json['codigoEstudiante'],
      documento: json['documento'],
      grupoPequenoNombre: json['grupoPequenoNombre'],
      estadoAsistencia: json['estadoAsistencia'],
    );
  }
}
