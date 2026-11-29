void main() {

  // Crear un mapa de clave y valor

  Map<String, int> edades = {
    'Juan': 25,
    'Maria': 30,
    'Luis': 66
    };

  // Eliminar un elemento por clave
  edades.remove('Juan');

  // Iterar sobre las claves
  for (String clave in edades.keys) {
    print('Clave: $clave');
  }

  // Iteral sobre los valores
  Map<String, String> capitales = {
    'Argetina': 'Buenos aires',
    'Francia': 'Paris',
    'Italia': 'Roma'
  };

  Map<String, String> peliculas = {
    'Titulo': 'Rapido y furioso',
    'duracion': '22:22'
  };
  for(String values in capitales.values){
    print('Valores: $values');
  }
  print(edades);

}