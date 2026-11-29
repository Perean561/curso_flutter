void main() {

  // Declarar una variable de tipo enum
  DiasDeLaSemana dia = DiasDeLaSemana.LUNES;
  print(dia);

  //Comparar con un valor de enum
  if (dia == DiasDeLaSemana.LUNES) {
    print('Es lunes, el inicio de la semana');
  } else {
    print('Dia no registrado');
  }

  // Usar un switch
  switch (dia) {
    case DiasDeLaSemana.LUNES:
      print('Dia del inicio de la semana');
      break;
    case DiasDeLaSemana.VIERNES:
      print('Fin de la semana laboral');
      break;
      case DiasDeLaSemana.DOMINGO:
        print('Fin de semana');
    default:
      print('Dia laboral comun');
      break;
  }
}

enum DiasDeLaSemana {LUNES, MARTES, MIERCOLES, JUEVES, VIERNES, SABADO, DOMINGO}