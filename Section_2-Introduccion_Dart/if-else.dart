void main() {

  String lenguaje = 'js';

  if (lenguaje == 'dart'){
    print('Estas aprendiendo Dart');
  } else if (lenguaje == 'python') {
    print('Estas aprendiendo python');
  } else if (lenguaje == 'java') {
    print('Estas aprendiendo Java');
  } else {
    print('Estas aprendiendo un lenguaje diferente');
  }

  int temperatura = 15;

  if (temperatura > 25) {
    print('Hacer calor');
  } else {
    print('Hace frio');
  }

  int edad = 16;

  if (edad < 13) {
    print('Eres Niño');
  } else if (edad >= 13 && edad < 20) {
    print('Eres adolecente');
  } else {
    print('Eres adulto');
  }
}