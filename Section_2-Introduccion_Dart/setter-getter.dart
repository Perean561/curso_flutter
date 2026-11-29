void main() {

  Persona juan = Persona('', 25);
  juan.presentarse();
  print('Nombre Actual: ${juan.nombre}');

  try {
    juan.nombre = '';
  } catch (e){
    print(e);
  }

}

class Persona {
  String _nombre; // Propiedad privada
  int _edad;

  //Constructor
  Persona(this._nombre, this._edad);

  //Getter para la propiedad
  String get nombre => _nombre;

  //Setter para la propiedad nombre con validacion
  set nombre (String nuevoNombre) {
    if (nuevoNombre.isEmpty) {
      throw ArgumentError('El nombre no puede estar vacio');
    } else {
      _nombre = nuevoNombre;
    }
  }

  //Metodo
  void presentarse() {
    print('Hola, mi nombre es $_nombre y tengo $_edad años');
  }
}