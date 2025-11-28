// user_model.dart - VERSIÓN MEJORADA
class UserModel {
  final int id;
  final String username;
  final String token;
  final String? nombreCompleto;
  final String? codigoEstudiante;
  final String? documento;
  final String? nombreRol;
  final String? periodo;
  final String? correo;
  final String? celular;
  final String? correoInstitucional;
  final String? pais;
  final String? religion;
  final String? fechaNacimiento;
  final String? tipoPersona;

  UserModel({
    required this.id,
    required this.username,
    required this.token,
    this.nombreCompleto,
    this.codigoEstudiante,
    this.documento,
    this.nombreRol,
    this.periodo,
    this.correo,
    this.celular,
    this.correoInstitucional,
    this.pais,
    this.religion,
    this.fechaNacimiento,
    this.tipoPersona,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Si los datos vienen anidados bajo 'persona', los usamos
    // Si vienen directamente en el objeto raíz, también funcionan
    final personaData = json['persona'] ?? json;

    return UserModel(
      id: personaData['idPersona'] ?? json['idUsuario'] ?? json['idPersona'] ?? 0,
      username: json['user'] ?? json['username'] ?? '',
      token: json['token'] ?? '',
      nombreCompleto: personaData['nombreCompleto'],
      codigoEstudiante: personaData['codigoEstudiante'],
      documento: personaData['documento'],
      nombreRol: json['nombreRol'],
      periodo: json['periodo'],
      correo: personaData['correo'], // CORREO PERSONAL
      celular: personaData['celular'],
      correoInstitucional: personaData['correoInstitucional'], // CORREO INSTITUCIONAL
      pais: personaData['pais'],
      religion: personaData['religion'],
      fechaNacimiento: personaData['fechaNacimiento'],
      tipoPersona: personaData['tipoPersona'],
    );
  }
}