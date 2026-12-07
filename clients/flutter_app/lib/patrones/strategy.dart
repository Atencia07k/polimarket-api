/// Cada estrategia calcula el total de una línea, en centavos de COP.
abstract interface class EstrategiaPrecio {
  int calcular(int precioUnitario, int cantidad);
}

class PrecioRegular implements EstrategiaPrecio {
  @override
  int calcular(int precioUnitario, int cantidad) => precioUnitario * cantidad;
}

class PrecioConDescuento implements EstrategiaPrecio {
  PrecioConDescuento(this.porcentaje) {
    RangeError.checkValueInInterval(porcentaje, 0, 100, 'porcentaje');
  }

  final int porcentaje;

  @override
  int calcular(int precioUnitario, int cantidad) {
    // Redondeo al centavo más próximo sobre el total de la línea.
    return (precioUnitario * cantidad * (100 - porcentaje) + 50) ~/ 100;
  }
}

class PrecioMayorista implements EstrategiaPrecio {
  PrecioMayorista(this.minimoUnidades, int porcentaje)
    : rebaja = PrecioConDescuento(porcentaje) {
    if (minimoUnidades < 1) throw ArgumentError.value(minimoUnidades);
  }

  final int minimoUnidades;
  final PrecioConDescuento rebaja;

  @override
  int calcular(int precioUnitario, int cantidad) {
    if (cantidad >= minimoUnidades)
      return rebaja.calcular(precioUnitario, cantidad);
    return PrecioRegular().calcular(precioUnitario, cantidad);
  }
}

/// Contexto de Ventas. La pantalla puede cambiar la política entre consultas.
class Cotizador {
  Cotizador(this.estrategia);
  EstrategiaPrecio estrategia;

  int cotizar(int precioUnitario, int cantidad) {
    if (precioUnitario < 0) throw ArgumentError.value(precioUnitario);
    if (cantidad < 1) throw ArgumentError.value(cantidad);
    return estrategia.calcular(precioUnitario, cantidad);
  }
}
