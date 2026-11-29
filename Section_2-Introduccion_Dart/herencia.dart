void main() {
  // Crear un objeto perro
  Perro firulais = Perro('Firulais');
  firulais.hacerSonido();
  Gato ponyo = Gato('Ponyo');
  ponyo.hacerSonido();

}


//Clase base
class Animal {
  String nombre;

  //Constructor
  Animal(this.nombre);

  void hacerSonido() {
    print('El animal hace un sonido');
  }
}

class Perro extends Animal {
  Perro(String nombre) : super(nombre);

  //Sobrescribir el metodo hacerSonido

  @override
  void hacerSonido() {
    print('El perro ladra');
  }
}
class Gato extends Animal {
  Gato(String nombre) : super(nombre);

  //Sobrescribir el metodo hacerSonido

  @override
  void hacerSonido() {
    print('El gato maulla');
  }
}