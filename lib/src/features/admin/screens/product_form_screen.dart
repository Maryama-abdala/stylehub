import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../admin/admin_repository.dart';
import '../../admin/admin_provider.dart';
import '../../catalog/catalog_provider.dart';
import '../../catalog/catalog_repository.dart';
import '../../catalog/models/category.dart';
import '../../catalog/models/product.dart';

class ProductFormScreen extends StatefulWidget {
  static const String routeName = '/admin/product-form';
  final Product? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _thumbnailController = TextEditingController();
  final _picker = ImagePicker();
  final _catalogRepository = CatalogRepository();
  XFile? _pickedImage;
  List<Category> _categories = [];
  String? _categoryId;
  String? _error;
  bool _saving = false;
  bool _loadingCategories = true;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _titleController.text = widget.product!.title;
      _descriptionController.text = widget.product!.description;
      _priceController.text = widget.product!.price.toStringAsFixed(2);
      _stockController.text = widget.product!.stock.toString();
      _thumbnailController.text = widget.product!.thumbnail;
      _categoryId = widget.product!.categoryId.isEmpty
          ? null
          : widget.product!.categoryId;
    }
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final categories = await _catalogRepository.fetchCategories();
    if (!mounted) return;
    setState(() {
      _categories = categories;
      final hasSelectedCategory = categories.any(
        (category) => category.id == _categoryId,
      );
      if (!hasSelectedCategory) {
        _categoryId = categories.isEmpty ? null : categories.first.id;
      }
      _loadingCategories = false;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _thumbnailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

  Future<void> _addCategory() async {
    final nameController = TextEditingController();
    final imageController = TextEditingController();
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Category name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: imageController,
                decoration: const InputDecoration(labelText: 'Image URL'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final image = imageController.text.trim();
                if (name.isEmpty || image.isEmpty) return;
                Navigator.pop(context, {'name': name, 'image': image});
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    nameController.dispose();
    imageController.dispose();

    if (result == null) return;
    setState(() {
      _loadingCategories = true;
      _error = null;
    });
    final category = await AdminRepository().createCategory(
      name: result['name']!,
      image: result['image']!,
    );
    if (!mounted) return;
    if (category == null) {
      setState(() {
        _loadingCategories = false;
        _error = 'Unable to create category. Check admin permissions.';
      });
      return;
    }
    await _loadCategories();
    setState(() {
      _categoryId = category['id'] as String?;
    });
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null || _categoryId!.isEmpty) {
      setState(() {
        _error = 'Please add or select a category before saving products.';
      });
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    final catalogProvider = Provider.of<CatalogProvider>(
      context,
      listen: false,
    );
    final adminRepo = AdminRepository();
    String thumbnail = _thumbnailController.text.trim();
    if (_pickedImage != null) {
      final bytes = await _pickedImage!.readAsBytes();
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${_pickedImage!.name}';
      final url = await adminRepo.uploadProductImage(fileName, bytes);
      if (url != null) {
        thumbnail = url;
      } else if (thumbnail.isEmpty) {
        if (!mounted) return;
        setState(() {
          _saving = false;
          _error = 'Image upload failed. Check the product-images bucket.';
        });
        return;
      }
    }
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final price = double.tryParse(_priceController.text) ?? 0;
    final stock = int.tryParse(_stockController.text) ?? 0;
    try {
      if (widget.product == null) {
        final product = await adminRepo.createProduct(
          title: title,
          description: description,
          price: price,
          stock: stock,
          thumbnail: thumbnail,
          categoryId: _categoryId!,
        );
        if (product == null) {
          throw Exception('Unable to save product. Check Supabase policies.');
        }
        if (_pickedImage != null) {
          await adminRepo.uploadProductImages(product.id, [thumbnail]);
        }
      } else {
        await adminRepo.updateProduct(
          id: widget.product!.id,
          title: title,
          description: description,
          price: price,
          stock: stock,
          thumbnail: thumbnail,
          categoryId: _categoryId!,
        );
      }
      await adminProvider.loadDashboard();
      await catalogProvider.loadCatalog();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Add Product' : 'Edit Product'),
      ),
      body: _loadingCategories
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (_error != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _error!,
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                      maxLines: 4,
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: 'Price'),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        final price = double.tryParse(value ?? '');
                        if (price == null || price <= 0) {
                          return 'Enter a valid price';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _stockController,
                      decoration: const InputDecoration(labelText: 'Stock'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final stock = int.tryParse(value ?? '');
                        if (stock == null || stock < 0) {
                          return 'Enter valid stock';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _categoryId,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                            ),
                            items: _categories
                                .map(
                                  (category) => DropdownMenuItem(
                                    value: category.id,
                                    child: Text(category.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _categoryId = value),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          height: 56,
                          child: IconButton.filled(
                            onPressed: _saving ? null : _addCategory,
                            icon: const Icon(Icons.add),
                            tooltip: 'Add category',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _thumbnailController,
                      decoration: const InputDecoration(
                        labelText: 'Thumbnail URL',
                      ),
                      validator: (value) =>
                          _pickedImage == null &&
                              (value == null || value.trim().isEmpty)
                          ? 'Add a thumbnail URL or pick an image'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _saving ? null : _pickImage,
                      child: const Text('Pick Thumbnail Image'),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saving ? null : _saveProduct,
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: Center(
                          child: _saving
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text('Save Product'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
