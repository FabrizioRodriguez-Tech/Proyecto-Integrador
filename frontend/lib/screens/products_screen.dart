import 'package:flutter/material.dart';
import '../theme/gstore_theme.dart';
import '../services/product_api.dart';
//H2.C Logout compartido (Firebase + Google) y pantalla de Configuración
import '../services/auth_service.dart';
import 'settings_screen.dart';
import '../widgets/product_card.dart';
import 'product_form_screen.dart';
//Extras: animación Lottie (+2), búsqueda por voz (+3) y chatbot (+6)
import 'package:lottie/lottie.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'chat_screen.dart';

//H2.B Catálogo: GridView de tarjetas, buscador, filtros por categoría,
//CRUD completo y vista de "Servidor no disponible" con botón Reintentar.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<dynamic> _products = [];
  bool _isLoading = true;
  bool _serverError = false;

  //Buscador y filtro
  String _query = '';
  int? _selectedCategoryId; //null = Todas

  //Extra +3: búsqueda por voz
  final _searchCtrl = TextEditingController();
  final SpeechToText _speech = SpeechToText();
  bool _speechReady = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  //Extra +3: escuchar el micrófono y poner lo dicho en el buscador
  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    //initialize() pide el permiso de micrófono la primera vez
    if (!_speechReady) {
      _speechReady = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (error) {
          debugPrint('Voz: ${error.errorMsg}');
          if (mounted) setState(() => _isListening = false);
        },
      );
    }
    if (!_speechReady) {
      _showMessage('El reconocimiento de voz no está disponible.', color: Colors.redAccent);
      return;
    }

    setState(() => _isListening = true);
    await _speech.listen(
      localeId: 'es_MX',
      listenFor: const Duration(seconds: 10),
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          _query = result.recognizedWords;
          _searchCtrl.text = _query;
        });
      },
    );
  }

  @override
  void dispose() {
    _speech.stop();
    _searchCtrl.dispose();
    super.dispose();
  }

  //GET a Spring Boot. Si falla (servidor apagado), mostramos la vista de error.
  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _serverError = false;
    });
    try {
      final products = await ProductApi.getProducts();
      if (!mounted) return;
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error al cargar productos: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _serverError = true;
      });
    }
  }

  //Categorías que existen en los productos: {id: nombre}
  Map<int, String> get _categories {
    final map = <int, String>{};
    for (final p in _products) {
      final id = p['categoryId'];
      final name = p['category']?['category'];
      if (id is int && name != null) map[id] = name.toString();
    }
    return map;
  }

  //Productos que cumplen el buscador y el chip seleccionado
  List<dynamic> get _filteredProducts {
    final q = _query.trim().toLowerCase();
    return _products.where((p) {
      final name = (p['name'] ?? '').toString().toLowerCase();
      final matchesName = q.isEmpty || name.contains(q);
      final matchesCategory =
          _selectedCategoryId == null || p['categoryId'] == _selectedCategoryId;
      return matchesName && matchesCategory;
    }).toList();
  }

  void _showMessage(String message, {Color color = Colors.green}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  //Abrir formulario: product == null -> alta (POST), si no -> edición (PUT)
  Future<void> _openForm([Map<String, dynamic>? product]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(product: product, categories: _categories),
      ),
    );
    if (saved == true) {
      _showMessage(product == null ? 'Producto agregado' : 'Producto actualizado');
      _loadProducts();
    }
  }

  //DELETE con confirmación
  Future<void> _confirmDelete(Map<String, dynamic> product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Seguro que quieres eliminar "${product['name']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ProductApi.deleteProduct(product['productId'] as int);
      if (!mounted) return;
      _showMessage('Producto eliminado');
      _loadProducts();
    } catch (e) {
      if (!mounted) return;
      _showMessage('No se pudo eliminar. Revisa el servidor.', color: Colors.redAccent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        //G-Store: logo de control + nombre
        title: const Row(
          children: [
            Icon(Icons.sports_esports, color: GStoreColors.neon),
            SizedBox(width: 8),
            Text('G-Store', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          //Extra +6: chatbot asistente de compras
          IconButton(
            tooltip: 'Asistente G-Store',
            icon: const Icon(Icons.smart_toy),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ChatScreen(products: _products)),
            ),
          ),
          //H2.C Ir a Configuración (gafete de perfil)
          IconButton(
            tooltip: 'Configuración',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          //H1.C Cerrar sesión
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService.signOut(context),
          ),
        ],
      ),
      floatingActionButton: (_isLoading || _serverError)
          ? null
          : FloatingActionButton.extended(
              backgroundColor: GStoreColors.purple,
              foregroundColor: Colors.white,
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Agregar'),
            ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    //H2.B Vista amigable cuando Spring Boot está apagado
    if (_serverError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Servidor no disponible',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'No pudimos conectar con la tienda. Revisa que el servidor esté encendido e inténtalo de nuevo.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _loadProducts, //vuelve a disparar la petición
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final categories = _categories;
    final products = _filteredProducts;

    return Column(
      children: [
        //H2.B Barra de búsqueda por nombre
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: SearchBar(
            controller: _searchCtrl,
            hintText: _isListening ? 'Escuchando...' : 'Buscar juegos, consolas...',
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(1.0),
            onChanged: (value) => setState(() => _query = value),
            //Extra +3: botón de micrófono
            trailing: [
              IconButton(
                tooltip: 'Buscar por voz',
                onPressed: _toggleListening,
                icon: Icon(
                  _isListening ? Icons.mic : Icons.mic_none,
                  color: _isListening ? Colors.redAccent : null,
                ),
              ),
            ],
          ),
        ),
        //H2.B Chips para filtrar por categoría
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('Todas'),
                  selected: _selectedCategoryId == null,
                  onSelected: (_) => setState(() => _selectedCategoryId = null),
                ),
              ),
              for (final entry in categories.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(entry.value),
                    selected: _selectedCategoryId == entry.key,
                    onSelected: (_) => setState(() => _selectedCategoryId = entry.key),
                  ),
                ),
            ],
          ),
        ),
        //Grid de productos (deslizar hacia abajo para recargar)
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadProducts,
            child: products.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 60),
                      //Extra +2: animación Lottie cuando no hay resultados
                      Lottie.asset(
                        'assets/empty_box.json',
                        height: 200,
                        //Si falta el archivo, mostramos un ícono en su lugar
                        errorBuilder: (context, error, stack) =>
                            const Icon(Icons.search_off, size: 60, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      const Center(child: Text('No hay productos que coincidan')),
                    ],
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 88),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.62,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index] as Map<String, dynamic>;
                      return ProductCard(
                        product: product,
                        onEdit: () => _openForm(product),
                        onDelete: () => _confirmDelete(product),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
