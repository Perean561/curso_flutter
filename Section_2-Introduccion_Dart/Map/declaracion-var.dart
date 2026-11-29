void main() {
  // Crear un mapa de claves y valores

  var edades = {'Juan': 25, 'Maria': 25, 'Luis': 66, 'admin': false};
  print(edades);

  //Actualizar el valor para una clave existente
  edades.update('Luis', (valorActual) => 67);
  edades.putIfAbsent('Luis', () => 88);
  print(edades);
  edades.forEach((key, value) {
    print('La edad de $key es $value');
  });

  bool esAdmin = edades.containsKey('admin');
  bool esLuis = edades.containsKey('Luis');
  print(esLuis);
}