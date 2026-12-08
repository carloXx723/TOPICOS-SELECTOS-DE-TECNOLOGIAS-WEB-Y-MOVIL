import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'models.dart';

void main() {
  runApp(const CafeApp());
}

class CafeApp extends StatelessWidget {
  const CafeApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Cafetería de especialidad',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff6f4e37),
        brightness: Brightness.light,
      ),
      useMaterial3: true,
    ),
    home: const CatalogoPage(),
  );
}

class CatalogoPage extends StatefulWidget {
  const CatalogoPage({super.key});

  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  final _api = ApiClient();
  final _folio = TextEditingController();
  late Future<List<Producto>> _catalogo;
  late Future<List<Pedido>> _pedidos;
  String? _errorFolio;
  bool _buscandoFolio = false;

  @override
  void initState() {
    super.initState();
    _catalogo = _api.catalogo();
    _pedidos = _api.pedidos();
  }

  void _recargarPedidos() {
    setState(() {
      _pedidos = _api.pedidos();
    });
  }

  void _recargarCatalogo() {
    setState(() {
      _catalogo = _api.catalogo();
    });
  }

  @override
  void dispose() {
    _folio.dispose();
    super.dispose();
  }

  Future<void> _buscarFolio() async {
    final folio = _folio.text.trim();
    if (folio.isEmpty) {
      setState(() => _errorFolio = 'Escribe el folio de tu pedido.');
      return;
    }
    setState(() {
      _buscandoFolio = true;
      _errorFolio = null;
    });
    try {
      final pedido = await _api.pedido(folio);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResultadoPage(
            pedido: pedido,
            soloConsulta: true,
            onVolver: _recargarPedidos,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _errorFolio = error.message);
    } finally {
      if (mounted) setState(() => _buscandoFolio = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cafetería de especialidad')),
    body: RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _catalogo = _api.catalogo();
          _pedidos = _api.pedidos();
        });
        await _pedidos;
      },
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Catálogo', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          FutureBuilder<List<Producto>>(
            future: _catalogo,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                final mensaje = snapshot.error is ApiException
                    ? (snapshot.error! as ApiException).message
                    : 'No se pudo cargar el catálogo.';
                return _ErrorPanel(
                  mensaje: mensaje,
                  onReintentar: _recargarCatalogo,
                );
              }
              final productos = snapshot.data!;
              if (productos.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('No hay cafés disponibles en el catálogo.'),
                );
              }
              return Column(
                children: productos
                    .map(
                      (producto) => Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: const CircleAvatar(
                            child: Icon(Icons.coffee),
                          ),
                          title: Text(producto.nombre),
                          subtitle: Text(
                            '${producto.origen} · '
                            '${_etiqueta(producto.perfilSabor)}\n'
                            '${producto.notas}',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProductoPage(
                                producto: producto,
                                onVolver: _recargarPedidos,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 28),
          Text(
            'Consultar pedido',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _folio,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: 'Folio',
              hintText: 'Ej. 1A2B3C4D5E',
              errorText: _errorFolio,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                onPressed: _buscandoFolio ? null : _buscarFolio,
                icon: _buscandoFolio
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
              ),
            ),
            onSubmitted: (_) => _buscarFolio(),
          ),
          const SizedBox(height: 28),
          Text(
            'Pedidos realizados',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<Pedido>>(
            future: _pedidos,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                final mensaje = snapshot.error is ApiException
                    ? (snapshot.error! as ApiException).message
                    : 'No se pudieron cargar los pedidos.';
                return _ErrorPanel(
                  mensaje: mensaje,
                  onReintentar: _recargarPedidos,
                );
              }
              final pedidos = snapshot.data!;
              if (pedidos.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('Todavía no hay pedidos registrados.'),
                );
              }
              return Column(
                children: pedidos
                    .map(
                      (pedido) => Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: const CircleAvatar(
                            child: Icon(Icons.receipt_long),
                          ),
                          title: Text(pedido.producto.nombre),
                          subtitle: _resumenPedido(pedido),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ResultadoPage(
                                pedido: pedido,
                                soloConsulta: true,
                                onVolver: _recargarPedidos,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    ),
  );
}

Widget _resumenPedido(Pedido pedido) {
  final metodo = pedido.recomendacion['metodo'] as Map<String, dynamic>;
  final tamano = pedido.recomendacion['tamano'] as Map<String, dynamic>;
  final ajustado =
      pedido.recomendacion['corregido_por_reglas'] as bool? ?? false;
  final estadoReglas = ajustado ? ' · Ajustado por reglas' : '';
  return Text(
    'Folio: ${pedido.folio}\n'
    '${metodo['etiqueta']} · ${tamano['etiqueta']}$estadoReglas\n'
    '${_fechaPedido(pedido.creadoEn)}',
  );
}

String _fechaPedido(DateTime fecha) {
  final local = fecha.toLocal();
  final dia = local.day.toString().padLeft(2, '0');
  final mes = local.month.toString().padLeft(2, '0');
  final hora = local.hour.toString().padLeft(2, '0');
  final minuto = local.minute.toString().padLeft(2, '0');
  return '$dia/$mes/${local.year} $hora:$minuto';
}

class ProductoPage extends StatelessWidget {
  const ProductoPage({super.key, required this.producto, this.onVolver});

  final Producto producto;
  final VoidCallback? onVolver;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detalle del café')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.coffee, size: 96),
        const SizedBox(height: 20),
        Text(
          producto.nombre,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Text('${producto.origen} · ${producto.proceso}'),
        Text(
          'Perfil ${_etiqueta(producto.perfilSabor)} · '
          'tueste ${_etiqueta(producto.tueste)}',
        ),
        const SizedBox(height: 16),
        Text(producto.notas),
        const SizedBox(height: 8),
        Text('Precio de referencia: \$${producto.precio}'),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  RecomendacionPage(producto: producto, onVolver: onVolver),
            ),
          ),
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Personalizar mi taza'),
        ),
      ],
    ),
  );
}

class RecomendacionPage extends StatefulWidget {
  const RecomendacionPage({super.key, required this.producto, this.onVolver});

  final Producto producto;
  final VoidCallback? onVolver;

  @override
  State<RecomendacionPage> createState() => _RecomendacionPageState();
}

class _RecomendacionPageState extends State<RecomendacionPage> {
  final _api = ApiClient();
  String _intensidad = 'media';
  String _temperatura = 'caliente';
  bool _conLeche = false;
  bool _enviando = false;
  String? _error;

  Future<void> _enviar() async {
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      final pedido = await _api.crearRecomendacion(
        productoId: widget.producto.id,
        intensidad: _intensidad,
        temperatura: _temperatura,
        conLeche: _conLeche,
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              ResultadoPage(pedido: pedido, onVolver: widget.onVolver),
        ),
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cuéntanos qué te gusta')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          widget.producto.nombre,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<String>(
          initialValue: _intensidad,
          decoration: const InputDecoration(
            labelText: 'Intensidad preferida',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 'suave', child: Text('Suave')),
            DropdownMenuItem(value: 'media', child: Text('Media')),
            DropdownMenuItem(value: 'intensa', child: Text('Intensa')),
          ],
          onChanged: (valor) {
            if (valor != null) setState(() => _intensidad = valor);
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _temperatura,
          decoration: const InputDecoration(
            labelText: '¿Cómo la prefieres?',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 'caliente', child: Text('Caliente')),
            DropdownMenuItem(value: 'fria', child: Text('Fría')),
          ],
          onChanged: (valor) {
            if (valor != null) setState(() => _temperatura = valor);
          },
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Me gustaría con leche'),
          value: _conLeche,
          onChanged: (valor) => setState(() => _conLeche = valor ?? false),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _enviando ? null : _enviar,
          child: _enviando
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Obtener recomendación'),
        ),
      ],
    ),
  );
}

class ResultadoPage extends StatelessWidget {
  const ResultadoPage({
    super.key,
    required this.pedido,
    this.soloConsulta = false,
    this.onVolver,
  });

  final Pedido pedido;
  final bool soloConsulta;
  final VoidCallback? onVolver;

  @override
  Widget build(BuildContext context) {
    final metodo = pedido.recomendacion['metodo'] as Map<String, dynamic>;
    final tamano = pedido.recomendacion['tamano'] as Map<String, dynamic>;
    final metodoCorregido = metodo['corregido_por_reglas'] as bool;
    final tamanoCorregido = tamano['corregido_por_reglas'] as bool;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          soloConsulta ? 'Seguimiento del pedido' : 'Tu recomendación',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            pedido.producto.nombre,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          _DecisionCard(
            titulo: 'Método de preparación',
            decision: metodo,
            corregido: metodoCorregido,
          ),
          const SizedBox(height: 12),
          _DecisionCard(
            titulo: 'Tamaño sugerido',
            decision: tamano,
            corregido: tamanoCorregido,
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pedido registrado',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    pedido.folio,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const Text(
                    'Guarda este folio para consultar tu recomendación.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              onVolver?.call();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Volver al catálogo'),
          ),
        ],
      ),
    );
  }
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({
    required this.titulo,
    required this.decision,
    required this.corregido,
  });

  final String titulo;
  final Map<String, dynamic> decision;
  final bool corregido;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final ranking = decision['ranking'] as List<dynamic>;
    final modelo = decision['sugerido_por_modelo'] as Map<String, dynamic>;
    final confianza =
        (decision['confianza_recomendacion'] as num).toDouble() * 100;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              decision['etiqueta'] as String,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              'Confianza del modelo para esta opción: ${confianza.toStringAsFixed(1)}%',
            ),
            if (corregido) ...[
              const SizedBox(height: 8),
              Chip(
                avatar: Icon(
                  Icons.rule,
                  color: colorScheme.onSecondaryContainer,
                ),
                label: const Text('Ajustada por reglas del negocio'),
                backgroundColor: colorScheme.secondaryContainer,
              ),
              Text(
                'El modelo sugirió ${modelo['etiqueta']} '
                '(${((modelo['confianza'] as num) * 100).toStringAsFixed(1)}%). '
                '${decision['motivo_regla'] ?? ''}',
              ),
            ],
            const SizedBox(height: 12),
            Text(
              'Alternativas del modelo',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            ...ranking.take(3).map((item) {
              final alternativa = item as Map<String, dynamic>;
              final porcentaje = ((alternativa['confianza'] as num) * 100)
                  .toStringAsFixed(1);
              return Text(
                '${_etiqueta(alternativa['opcion'] as String)} · $porcentaje%'
                '${alternativa['disponible'] == false ? ' · No disponible' : ''}',
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.mensaje, required this.onReintentar});

  final String mensaje;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(mensaje),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: onReintentar,
        icon: const Icon(Icons.refresh),
        label: const Text('Reintentar'),
      ),
    ],
  );
}

String _etiqueta(String valor) {
  const etiquetas = {
    'aeropress': 'AeroPress',
    'cold_brew': 'Cold brew',
    'espresso': 'Espresso',
    'prensa_francesa': 'Prensa francesa',
    'v60': 'V60',
    'chico': 'Chico (8 oz)',
    'mediano': 'Mediano (12 oz)',
    'grande': 'Grande (16 oz)',
    'chocolate': 'chocolate',
    'frutal': 'frutal',
    'floral': 'floral',
    'nuez': 'nuez',
    'claro': 'claro',
    'medio': 'medio',
    'oscuro': 'oscuro',
  };
  return etiquetas[valor] ?? valor;
}
