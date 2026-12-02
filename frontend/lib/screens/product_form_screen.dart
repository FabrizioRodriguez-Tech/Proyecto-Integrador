import 'package:flutter/material.dart';
import '../theme/gstore_theme.dart';
import '../services/product_api.dart';

//H2.B Formulario para dar de alta (POST) o editar (PUT) un producto
class ProductFormScreen extends StatefulWidget {
  //null = producto nuevo
  final Map<String, dynamic>? product;
  //Categorías disponibles {id: nombre}
  final Map<int, String> categories;

  const ProductFormScreen({super.key, this.product, required this.categories});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController nameCtrl;
  late final TextEditingController priceCtrl;
  late final TextEditingController stockCtrl;
  late final TextEditingController imageCtrl;
  late final TextEditingController categoryIdCtrl; //solo si no hay categorías
  int? _categoryId;
  bool _isSaving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    nameCtrl = TextEditingController(text: p?['name']?.toString() ?? '');
    priceCtrl = TextEditingController(text: p?['price']?.toString() ?? '');
    stockCtrl = TextEditingController(text: p?['stock']?.toString() ?? '');
    imageCtrl = TextEditingController(text: p?['imageUrl']?.toString() ?? '');
    categoryIdCtrl = TextEditingController(text: p?['categoryId']?.toString() ?? '');
    final id = p?['categoryId'];
    _categoryId = (id is int && widget.categories.containsKey(id)) ? id : null;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final categoryId = widget.categories.isEmpty
        ? int.parse(categoryIdCtrl.text.trim())
        : _categoryId!;

    //Cuerpo JSON con los mismos nombres que la clase Product de Spring Boot
    final data = {
      'name': nameCtrl.text.trim(),
      'categoryId': categoryId,
      'price': double.parse(priceCtrl.text.trim().replaceAll(',', '.')),
      'stock': int.parse(stockCtrl.text.trim()),
      'imageUrl': imageCtrl.text.trim().isEmpty ? null : imageCtrl.text.trim(),
      'active': true,
    };

    setState(() => _isSaving = true);
    try {
      if (_isEditing) {
        await ProductApi.updateProduct(widget.product!['productId'] as int, data);
      } else {
        await ProductApi.createProduct(data);
      }
      if (!mounted) return;
      Navigator.pop(context, true); //avisamos al catálogo que recargue
    } catch (e) {
      debugPrint('Error al guardar: $e');
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No se pudo guardar. Revisa que el servidor esté encendido.'),
        backgroundColor: Colors.redAccent,
      ));
    }
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar producto' : 'Nuevo producto')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                //Vista previa de la imagen
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 160,
                    child: Image.network(
                      imageCtrl.text.trim(),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => Container(
                        color: GStoreColors.surface,
                        child: const Icon(Icons.image_not_supported,
                            size: 48, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameCtrl,
                  decoration: _decoration('Nombre', Icons.label),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Escribe el nombre' : null,
                ),
                const SizedBox(height: 12),
                if (widget.categories.isNotEmpty)
                  DropdownButtonFormField<int>(
                    initialValue: _categoryId,
                    decoration: _decoration('Categoría', Icons.category),
                    items: [
                      for (final e in widget.categories.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) => setState(() => _categoryId = v),
                    validator: (v) => v == null ? 'Elige una categoría' : null,
                  )
                else
                  TextFormField(
                    controller: categoryIdCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _decoration('ID de categoría', Icons.category),
                    validator: (v) =>
                        int.tryParse(v?.trim() ?? '') == null ? 'Escribe un número' : null,
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: _decoration('Precio', Icons.attach_money),
                  validator: (v) {
                    final n = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
                    if (n == null || n < 0) return 'Escribe un precio válido';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: stockCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _decoration('Stock', Icons.inventory_2),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    if (n == null || n < 0) return 'Escribe una cantidad válida';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: imageCtrl,
                  keyboardType: TextInputType.url,
                  decoration: _decoration('URL de imagen (Supabase)', Icons.image),
                  //Refresca la vista previa al escribir/pegar
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: GStoreColors.purple,
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.save),
                  label: Text(_isEditing ? 'Guardar cambios' : 'Agregar producto'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    priceCtrl.dispose();
    stockCtrl.dispose();
    imageCtrl.dispose();
    categoryIdCtrl.dispose();
    super.dispose();
  }
}
