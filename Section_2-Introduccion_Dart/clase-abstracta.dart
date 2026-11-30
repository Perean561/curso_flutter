void main() {

  //Crear una instancia de perro, que es una subclase de animal
  Animal miPerro = Perro('Firulais');
  miPerro.hacerSonido();
  miPerro.presentarse();
  Animal miGato = Perro('Ponyo');
  miGato.hacerSonido();
  miGato.presentarse();

}

abstract class Animal {
  String nombre; //Propiedad comun

  Animal(this.nombre); //Constructor

  void hacerSonido(); //Metodo abstracto

  void presentarse() {
    print('Soy un animal llamado $nombre');
  }
}

class Perro extends Animal {
  Perro(String nombre): super(nombre);
  @override
  void hacerSonido() {
    print('Gua');
  }
}
class Gato extends Animal {
  Gato(String nombre): super(nombre);
  @override
  void hacerSonido() {
    print('Miau');
  }
}