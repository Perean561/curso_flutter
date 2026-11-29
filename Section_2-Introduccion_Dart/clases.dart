void main() {

  // Crear una instacia de la clase persona
  Persona juan = Persona('Juan', 25);
  Persona maria = Persona('Maria', 78);

  // Acceder a la propiedades
  print('Nombre: ${juan.nombre}, Edad: ${juan.edad}');
  print('Nombre: ${maria.nombre}, Edad: ${maria.edad}');

  // LLamar a un metodo de la clase
  juan.presentarse();
  maria.presentarse();
}
class Persona {
  // Propiedades de la clase
  String nombre;
  int edad;

  //Constructor de la clase
  Persona(this.nombre, this.edad);


  // Metodo de una clase
  void presentarse() {
    print('Hola, mi nombre es $nombre y tengo $edad años');
  }
}