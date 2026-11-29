void main() {
  String correoElectronico = 'usuarioexample.com';

  //Verificar que el correo electronico NO contiene el simbolo de '@'

  bool esCorreoInvalido = !correoElectronico.contains('@');
  print(esCorreoInvalido);

  if (esCorreoInvalido) {
    print('El correo electronico es invalido');
  } else {
    print('El correo electronico es valido');
  }
  String password = 'secreto';

  //Verificar que el correo electronico NO contiene el simbolo de '@'

  bool esPasswordValido = password.length >= 8 || password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  print(esPasswordValido);

  if (esPasswordValido) {
    print('La contraseña es valida');
  } else {
    print('La contraseña es invalida');
  }


}