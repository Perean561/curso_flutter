void main() {

  Map<String, dynamic> persona = {
    'nombre': 'Juan',
    'edad': 25,
    'direccion': {
      'calle': 'Calle 123',
      'ciudad': 'Paris',
      'pais': 'Francia'
    },
    'contactos': {
      'telefono': '123-123456',
      'email': 'juan@gmail.com',
    }
  };

  var ciudad = persona['direccion']?['ciudad'];
  print(ciudad);

  // var nombre = persona['nombre'];
  // var ciudad = persona['direccion']?['ciudad'];
  // if (ciudad != null) {
  //   print('Ciudad: $ciudad');
  // } else {
  //   print('Ciudad no esta disponible');
  // }

  // print(nombre);
  // print(ciudad);

  // print(persona);

  if (persona is Map<String, dynamic>) {
    var ciudad = persona['direccion']?['ciudad'];
    if(ciudad != null){
      print('Ciudad: $ciudad');
    } else {
      print('Persona no es un mapa');
    }
  };
}