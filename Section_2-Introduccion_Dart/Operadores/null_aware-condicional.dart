void main() {
  // Operador de null-aware (??)

  int? nullableValue = null;
  int valorPorDefecto = 10;

  int resultado = nullableValue ?? valorPorDefecto;
  print('Elñ operador null-aware (??): $resultado');

  //Operador condicional (condicion ? expr1 : expr2)

  int edad = 18;
  String status = (edad >= 18) ? 'Adulto' : 'Menor';
  print('El operador condicional (?:): $status');
}