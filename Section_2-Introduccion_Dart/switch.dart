void main() {
  int dia = 10;

  switch (dia) {
    case 1:
      print('Lunes');
      break;
    case 2:
      print('Martes');
      break;
    case 3:
      print('Miercoles');
      break;
    case 4:
      print('Jueves');
      break;
    case 5:
      print('Viernes');
      break;
    case 6:
      print('Sabado');
      break;
    case 7:
      print('Domingo');
      break;
    default:
      print('Dia Invalido');
      break;
  }
  String capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
  String frutaOriginal = 'Banana';
  print(frutaOriginal);
  String fruta = capitalizeFirstLetter(frutaOriginal);
  print(fruta);

  switch (fruta) {
    case 'Manzana':
      print('Es una Manzana');
      break;
    case 'Banana':
      print('Es una banana');
      break;
    case 'Naranja':
      print('Es una naranja');
      break;
    default:
      print('Fruta desconocida');
      break;
  }

}