import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:share_plus/share_plus.dart';
import 'package:invento/features/inventory/domain/product.dart';
import 'package:invento/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:invento/core/theme/app_colors.dart';
import 'package:invento/core/theme/app_text_styles.dart';
import 'package:invento/features/inventory/presentation/widgets/product_qr_code.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  final String? productId;

  const AddEditProductScreen({super.key, this.productId});

  @override
  ConsumerState<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _skuController;
  late TextEditingController _priceController;
  late TextEditingController _quantityController;
  late TextEditingController _minQuantityController;
  late TextEditingController _categoryController;
  late TextEditingController _descriptionController;
  late TextEditingController _warehouseController;
  late TextEditingController _serialsController;

  @override
  void initState() {
    super.initState();
    final product = widget.productId != null 
        ? ref.read(inventoryProvider.notifier).getProduct(widget.productId!) 
        : null;

    _nameController = TextEditingController(text: product?.name ?? '');
    _skuController = TextEditingController(text: product?.sku ?? '');
    _priceController = TextEditingController(text: product?.price.toString() ?? '');
    _quantityController = TextEditingController(text: product?.quantity.toString() ?? '');
    _minQuantityController = TextEditingController(text: product?.minQuantity.toString() ?? '');
    _categoryController = TextEditingController(text: product?.category ?? 'General');
    _descriptionController = TextEditingController(text: product?.description ?? '');
    _warehouseController = TextEditingController(text: product?.warehouseId ?? 'Main Warehouse');
    _serialsController = TextEditingController(text: product?.serialNumbers.join(', ') ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _minQuantityController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _warehouseController.dispose();
    _serialsController.dispose();
    super.dispose();
  }

  void _saveProduct() {
    if (_formKey.currentState!.validate()) {
      final product = Product(
        id: widget.productId ?? const Uuid().v4(),
        name: _nameController.text,
        sku: _skuController.text,
        price: double.parse(_priceController.text),
        quantity: int.parse(_quantityController.text),
        minQuantity: int.parse(_minQuantityController.text),
        category: _categoryController.text,
        description: _descriptionController.text,
        updatedAt: DateTime.now(),
        warehouseId: _warehouseController.text,
        serialNumbers: _serialsController.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
      );

      try {
        if (widget.productId == null) {
          ref.read(inventoryProvider.notifier).addProduct(product);
        } else {
          ref.read(inventoryProvider.notifier).updateProduct(product);
        }
        context.pop();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productId == null ? 'Add Product' : 'Edit Product'),
        actions: [
          if (widget.productId != null)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {
                ref.read(inventoryProvider.notifier).deleteProduct(widget.productId!);
                context.pop();
              },
            ),
          TextButton(
            onPressed: _saveProduct,
            child: const Text('Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildField('Product Name', _nameController, Icons.label_outline),
              _buildField(
                'SKU', 
                _skuController, 
                Icons.qr_code,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: () async {
                    final code = await context.push<String>('/scanner');
                    if (code != null) {
                      _skuController.text = code;
                    }
                  },
                ),
              ),
              Row(
                children: [
                  Expanded(child: _buildField('Price', _priceController, Icons.attach_money, isNumber: true)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildField('Category', _categoryController, Icons.category_outlined)),
                ],
              ),
              Row(
                children: [
                  Expanded(child: _buildField('Current Stock', _quantityController, Icons.inventory_2_outlined, isNumber: true)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildField('Min Stock Alert', _minQuantityController, Icons.warning_amber_rounded, isNumber: true)),
                ],
              ),
              _buildField('Description', _descriptionController, Icons.description_outlined, maxLines: 3),
              _buildField('Warehouse / Location', _warehouseController, Icons.location_on_outlined),
              _buildField('Serial Numbers (comma-separated)', _serialsController, Icons.vibration_outlined, maxLines: 2),
              if (widget.productId != null) ...[
                const SizedBox(height: 32),
                Text('Product QR Code', style: AppTextStyles.h3),
                const SizedBox(height: 16),
                Center(
                  child: ProductQRCode(
                    product: ref.read(inventoryProvider.notifier).getProduct(widget.productId!)!,
                    size: 150,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () async {
                    final product = ref.read(inventoryProvider.notifier).getProduct(widget.productId!)!;
                    // ignore: deprecated_member_use
                    await Share.share(
                      'Check out this product: ${product.name} (SKU: ${product.sku})',
                      subject: 'Invento Product Label',
                    );
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Share Label Info'),
                ),
                const SizedBox(height: 16),
                Text(
                  'Scan this SKU to identify the product in the warehouse',
                  style: AppTextStyles.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, 
      {bool isNumber = false, int maxLines = 1, Widget? suffixIcon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: suffixIcon,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return 'Required';
          if (isNumber && double.tryParse(value) == null) return 'Invalid number';
          return null;
        },
      ),
    );
  }
}
