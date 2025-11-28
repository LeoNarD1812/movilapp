class GrupoParticipante {
  final int id;
  final int grupoPequenoId;
  final int personaId;
  final String personaNombre;
  final String? personaCodigo;
  final String? personaDocumento;
  final DateTime fechaInscripcion;
  final String estado;

  GrupoParticipante({
    required this.id,
    required this.grupoPequenoId,
    required this.personaId,
    required this.personaNombre,
    this.personaCodigo,
    this.personaDocumento,
    required this.fechaInscripcion,
    required this.estado,
  });

  factory GrupoParticipante.fromJson(Map<String, dynamic> json) {
    return GrupoParticipante(
      id: json['idGrupoParticipante'] ?? 0,
      grupoPequenoId: json['grupoPequenoId'] ?? 0,
      personaId: json['personaId'] ?? 0,
      personaNombre: json['personaNombre'] ?? 'Sin Nombre',
      personaCodigo: json['personaCodigo'],
      personaDocumento: json['personaDocumento'],
      fechaInscripcion: DateTime.tryParse(json['fechaInscripcion'] ?? '') ?? DateTime.now(),
      estado: json['estado'] ?? 'INACTIVO',
    );
  }
}
