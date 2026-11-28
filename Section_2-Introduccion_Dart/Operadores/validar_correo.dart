void main() {
  String correo1 = 'usuario@gmail.com';
  String correo2 = 'correo_invalido';

  bool valido1 = validarCorreoElectronico(correo1);
  print('El correo $correo1 es valido: $valido1');
  bool valido2 = validarCorreoElectronico(correo2);
  print('El correo $correo2 es valido: $valido2');

}

bool validarCorreoElectronico(String correo) {
  //Verificar si el correo tiene un @ y al menos un punto despues del @
  return correo.contains('@') && correo.split('@').last.contains('.');
}