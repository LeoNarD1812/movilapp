class GrupoPequeno {
  final int id;
  final int eventoGeneralId; // Añadido
  final String nombre;
  final String? descripcion;
  final String? grupoGeneralNombre;
  final String? liderNombre;
  final int capacidadMaxima;
  int participantesActuales;

  GrupoPequeno({
    required this.id,
    required this.eventoGeneralId, // Añadido
    required this.nombre,
    this.descripcion,
    this.grupoGeneralNombre,
    this.liderNombre,
    required this.capacidadMaxima,
    required this.participantesActuales,
  });

  factory GrupoPequeno.fromJson(Map<String, dynamic> json) {
    return GrupoPequeno(
      id: json['idGrupoPequeno'] ?? 0,
      eventoGeneralId: json['eventoGeneralId'] ?? 0, // Añadido
      nombre: json['nombre'] ?? 'Sin Nombre',
      descripcion: json['descripcion'],
      grupoGeneralNombre: json['grupoGeneralNombre'],
      liderNombre: json['liderNombre'],
      capacidadMaxima: json['capacidadMaxima'] ?? 0,
      participantesActuales: json['participantesActuales'] ?? 0,
    );
  }
}
