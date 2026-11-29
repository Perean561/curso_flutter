import 'dart:io';

void main() {

    int contador = 0;

    do {
      print('Contador: $contador');
      contador++;
    } while (contador < 3);

    int numeroSecreto = 7;
    int intento;

    print('Adivina el numero (entre 1 y 10): ');
    intento = int.parse(stdin.readLineSync()!);

    while (intento != numeroSecreto) {
      if (intento < numeroSecreto) {
      print('Demasiado bajo. Intenta otra vez: ');
    } else {
      print('Demasiado alto. Intenta otra vez: ');
    }

    intento = int.parse(stdin.readLineSync()!);
  }

  print('Correcto! El numero secreto era $numeroSecreto');
}