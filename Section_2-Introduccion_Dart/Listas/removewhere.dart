void main() {
  // Crer una lista de numeros

  List<int> numeros = [1,2,3,4,5,6,7,8,9,10,11,12,13,14];
  List<String> nombres = ['Ana', 'Carlos', 'Pedro', 'Juan', 'Maria', 'Jose', 'Luis'];


  nombres.removeWhere((nombre) => nombre.length > 5);
  numeros.removeWhere((numero) => numero % 2 == 0);
  print('Lista despues de removeWhere: $numeros');
  print('Lista despues de removeWhere: $nombres');
}