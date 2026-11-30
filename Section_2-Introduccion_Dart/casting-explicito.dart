void main() {
  Animal miAnimal = Perro();
  miAnimal.hacerSonido();

  //Casting explicito para acceder a metodos especificos de la subclase
  Perro miPerro = miAnimal as Perro;
  miPerro.moverCola();

}

class Animal() {
  void hacerSonido() {
    print('Animal hace un sonido');
  }
}


class Perro extends Animal {
  @override
  void hacerSonido() {
    print('Perro ladra');
  }

  void moverCola(){
    print('Perro mueve la cola');
  }
}