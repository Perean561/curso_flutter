void main() {

  List<String> productos = ['Microfono', 'Monitor', 'Teclado'];

  productos.forEach((producto) {
    print(producto);
  });

  int suma = 0;

  for (int i = 0; i <=10; i++) {
    suma += i; // Equivalente a  'suma = suma + i
  }
  print(suma);
}
