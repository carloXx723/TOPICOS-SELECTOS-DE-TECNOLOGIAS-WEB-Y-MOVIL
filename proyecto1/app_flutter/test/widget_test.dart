import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cafe_recomendador/main.dart';
import 'package:cafe_recomendador/models.dart';

void main() {
  testWidgets('Muestra el catálogo sin barra de búsqueda', (tester) async {
    await tester.pumpWidget(const CafeApp());

    expect(find.text('Cafetería de especialidad'), findsOneWidget);
    expect(find.text('Buscar café, origen o sabor'), findsNothing);
    expect(find.text('Consultar pedido'), findsOneWidget);
    expect(find.text('Pedidos realizados'), findsOneWidget);
    expect(find.text('Catálogo'), findsOneWidget);
  });

  testWidgets('Volver al catálogo refresca sin fallar durante la navegación', (
    tester,
  ) async {
    var actualizaciones = 0;
    final pedido = Pedido(
      folio: 'ABC123',
      producto: const Producto(
        id: 1,
        nombre: 'Café de prueba',
        origen: 'México',
        proceso: 'Lavado',
        perfilSabor: 'frutal',
        tueste: 'claro',
        notas: 'Notas de prueba',
        precio: '180.00',
      ),
      entradas: const {},
      recomendacion: {
        'corregido_por_reglas': false,
        'metodo': {
          'sugerido_por_modelo': {'etiqueta': 'V60'},
          'recomendado': 'v60',
          'etiqueta': 'V60',
          'confianza_recomendacion': 0.8,
          'corregido_por_reglas': false,
          'ranking': [],
        },
        'tamano': {
          'sugerido_por_modelo': {'etiqueta': 'Mediano'},
          'recomendado': 'mediano',
          'etiqueta': 'Mediano',
          'confianza_recomendacion': 0.8,
          'corregido_por_reglas': false,
          'ranking': [],
        },
      },
      creadoEn: DateTime(2026, 12, 7),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Column(
              children: [
                Text('Actualizaciones: $actualizaciones'),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ResultadoPage(
                        pedido: pedido,
                        onVolver: () {
                          setState(() => actualizaciones++);
                        },
                      ),
                    ),
                  ),
                  child: const Text('Abrir pedido'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir pedido'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Volver al catálogo'));
    await tester.tap(find.text('Volver al catálogo'));
    await tester.pumpAndSettle();

    expect(find.text('Actualizaciones: 1'), findsOneWidget);
    expect(find.text('Abrir pedido'), findsOneWidget);
  });
}
