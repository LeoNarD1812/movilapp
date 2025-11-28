class Asistencia {
  final int id;
  final String nombreEvento;
  final DateTime fecha;
  final String estado;
  final String? observacion;
  final String? lugar;
  final String? programa;
  final String? periodo;

  Asistencia({
    required this.id,
    required this.nombreEvento,
    required this.fecha,
    required this.estado,
    this.observacion,
    this.lugar,
    this.programa,
    this.periodo,
  });

  factory Asistencia.fromJson(Map<String, dynamic> json) {
    return Asistencia(
      id: json['idAsistencia'] ?? 0, 
      nombreEvento: json['eventoNombre'] ?? 'Evento Desconocido', 
      fecha: DateTime.tryParse(json['fechaHoraRegistro'] ?? '') ?? DateTime.now(), 
      estado: json['estado'] ?? 'SIN REGISTRO', 
      observacion: json['observacion'],
      // Campos añadidos
      lugar: json['lugar'],
      programa: json['programa'],
      periodo: json['periodo'],
    );
  }
}
