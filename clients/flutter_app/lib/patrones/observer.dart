/// Datos que Bodega comunica al módulo Proveedores al detectar stock bajo.
typedef AlertaStock = ({
  int idProducto,
  int idBodega,
  int stock,
  int stockMinimo,
});

abstract interface class ObservadorStock {
  void recibir(AlertaStock alerta);
}

/// Observador concreto. Conserva las alertas de esta sesión para su consulta.
class BandejaProveedores implements ObservadorStock {
  final _alertas = <AlertaStock>[];
  List<AlertaStock> get alertas => List.unmodifiable(_alertas);

  @override
  void recibir(AlertaStock alerta) => _alertas.add(alerta);
}

/// Sujeto observable. Mantener una instancia por sesión permite reconocer
/// lecturas consecutivas del mismo inventario.
class MonitorBodega {
  final _observadores = <ObservadorStock>{};
  final _enReposicion = <(int, int)>{};

  void suscribir(ObservadorStock observador) => _observadores.add(observador);
  void retirar(ObservadorStock observador) => _observadores.remove(observador);

  /// Procesa una fila de InventarioResponse. Una lectura por encima del
  /// mínimo rearma el aviso para ese producto en esa bodega.
  void actualizar(AlertaStock lectura) {
    final clave = (lectura.idProducto, lectura.idBodega);
    if (lectura.stock > lectura.stockMinimo) {
      _enReposicion.remove(clave);
      return;
    }
    if (_enReposicion.add(clave)) {
      for (final observador in _observadores.toList()) {
        observador.recibir(lectura);
      }
    }
  }
}
