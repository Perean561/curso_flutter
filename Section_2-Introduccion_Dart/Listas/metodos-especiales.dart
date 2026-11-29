void main() {
  List<int> numeros = [1,2,3,4,5];

  print(numeros);
  numeros.remove(3);
  print('Despues de eliminar el numero 3 $numeros');
  numeros.removeAt(3);
  print('Despues de eliminar el numero 3 $numeros');

  numeros.insert(1, 16);
  print(numeros);

  numeros.insertAll(4, [6,7,8]);
  print(numeros);

  numeros.sort();
  print(numeros);

  var numerosInvertidos = numeros.reversed;
  print(numerosInvertidos);

  numeros.clear();
  print(numeros);

}