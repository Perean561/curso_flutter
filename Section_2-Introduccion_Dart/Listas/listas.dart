void main() {
  // Crear una lista de numeros

  List<int> numeros = [1,2,3,4,5];
  print(numeros);
  int primerNumero = numeros[0];
  print(primerNumero);

  List<String> colores = ['rojo', 'verde', 'amarillo', 'azul'];
  print(colores);

  List<double> precios = [];
  print('Antes de agregar el precio $precios');
  precios.add(1.0);
  print('Despues de agregar $precios');
}