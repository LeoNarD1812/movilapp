class Sesion {
  final int idEventoEspecifico;
  final String nombreSesion;
  final String eventoGeneralNombre;
  final String? fecha;
  final String? horaInicio;
  final String? horaFin;
  final String? lugar;

  Sesion({
    required this.idEventoEspecifico,
    required this.nombreSesion,
    required this.eventoGeneralNombre,
    this.fecha,
    this.horaInicio,
    this.horaFin,
    this.lugar,
  });

  factory Sesion.fromJson(Map<String, dynamic> json) {
    return Sesion(
      idEventoEspecifico: json['idEventoEspecifico'],
      nombreSesion: json['nombreSesion'],
      eventoGeneralNombre: json['eventoGeneralNombre'],
      fecha: json['fecha'],
      horaInicio: json['horaInicio'],
      horaFin: json['horaFin'],
      lugar: json['lugar'],
    );
  }
}
