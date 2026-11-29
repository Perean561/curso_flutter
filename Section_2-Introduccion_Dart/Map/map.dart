void main() {

  // Crear un mapa de clave y valor

  Map<String, int> edades = {
    'Juan': 25,
    'Maria': 30,
    'Luis': 66
    };

    edades['Anibal'] = 22;
  print(edades);

  var edadDeJuan = edades['Juan'];
  print(edadDeJuan);

  Map<String, String> capitales = {};
  capitales['Argentina'] = 'Buenos Aires';
  capitales['Francia'] = 'Paris';
  capitales['italia'] = 'Roma';
  print(capitales);
}