void main() {
  var miNumero = 5; //Se infiere es un 'int'
  int numeroEntero = miNumero; //Casting implicito

  dynamic variable = 'Hola';

  if (variable is String) {
    String texto = variable as String;
    print('Es una cadena de texto: $texto');
  } else {
    print('No es una cadena de texto');
  }
}