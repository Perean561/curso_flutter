import 'dart:io';

void main() {
  int contador = 0;

  while (contador < 5) {
    print('Contador: $contador');
    contador++; // Incrementa el contador
  }

  String respuesta;

  respuesta = stdin.readLineSync()!;

  while (respuesta.toLowerCase() == 'si') {
    print('El bucle continua...');
    print('Quieres continuar (si/no)');
    respuesta = stdin.readLineSync()!;
  }
  print('El bucle ha terminado');
}
