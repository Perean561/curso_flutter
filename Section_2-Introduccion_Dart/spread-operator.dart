void main() {
  var lista1 = [1, 2, 3];
  var lista2 = [4, 5, 6];

  var mapa1 = {
    'a': 1,
    'b': 2,
  };
  var mapa2 = {
    'c': 3,
    'b': 4,
  };

  //Combinar dos mapas usando Spread Operator
  var mapaCombinado = {...mapa2, ...mapa1};
  print(mapaCombinado);
  // Combinar dos listas usando Spread Operator
  var listaCombinada = [...lista1, ...lista2];
  print(listaCombinada);
}