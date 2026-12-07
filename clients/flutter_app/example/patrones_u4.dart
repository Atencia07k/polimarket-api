import '../lib/patrones/observer.dart';
import '../lib/patrones/strategy.dart';

void main() {
  final proveedores = BandejaProveedores();
  final bodega = MonitorBodega()..suscribir(proveedores);
  // Mismo producto y bodega, como en las filas de inventario de la API.
  for (final stock in [6, 5, 4, 8, 3]) {
    bodega.actualizar((
      idProducto: 7,
      idBodega: 1,
      stock: stock,
      stockMinimo: 5,
    ));
  }
  for (final alerta in proveedores.alertas) {
    print(
      'Proveedores: producto ${alerta.idProducto}, bodega ${alerta.idBodega}, '
      'disponibles ${alerta.stock}, mínimo ${alerta.stockMinimo}.',
    );
  }
  bodega.retirar(proveedores);

  // 10 000 COP por unidad, expresados en centavos.
  final ventas = Cotizador(PrecioRegular());
  print('Regular: ${ventas.cotizar(1000000, 10)} centavos');
  ventas.estrategia = PrecioMayorista(10, 15);
  print('Mayorista: ${ventas.cotizar(1000000, 10)} centavos');
  ventas.estrategia = PrecioConDescuento(20);
  print('Descuento: ${ventas.cotizar(1000000, 10)} centavos');
}
