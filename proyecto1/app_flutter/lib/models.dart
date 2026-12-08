class Producto {
  const Producto({
    required this.id,
    required this.nombre,
    required this.origen,
    required this.proceso,
    required this.perfilSabor,
    required this.tueste,
    required this.notas,
    required this.precio,
  });

  final int id;
  final String nombre;
  final String origen;
  final String proceso;
  final String perfilSabor;
  final String tueste;
  final String notas;
  final String precio;

  factory Producto.fromJson(Map<String, dynamic> json) => Producto(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
        origen: json['origen'] as String,
        proceso: json['proceso'] as String,
        perfilSabor: json['perfil_sabor'] as String,
        tueste: json['tueste'] as String,
        notas: json['notas'] as String,
        precio: json['precio'] as String,
      );
}

class Pedido {
  const Pedido({
    required this.folio,
    required this.producto,
    required this.entradas,
    required this.recomendacion,
    required this.creadoEn,
  });

  final String folio;
  final Producto producto;
  final Map<String, dynamic> entradas;
  final Map<String, dynamic> recomendacion;
  final DateTime creadoEn;

  factory Pedido.fromJson(Map<String, dynamic> json) => Pedido(
        folio: json['folio'] as String,
        producto: Producto.fromJson(json['producto'] as Map<String, dynamic>),
        entradas: json['entradas'] as Map<String, dynamic>,
        recomendacion: json['recomendacion'] as Map<String, dynamic>,
        creadoEn: DateTime.parse(json['creado_en'] as String),
      );
}
