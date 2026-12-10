import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_colors.dart';
import '../../../../core/utils/number_input.dart';
import '../../domain/entities/product.dart';

class ProductFormSheet extends StatefulWidget {
  const ProductFormSheet({
    super.key,
    this.product,
    this.categories = const <String>[],
  });

  final Product? product;
  final List<String> categories;

  static Future<Product?> show(
    BuildContext context, {
    Product? product,
    List<String> categories = const <String>[],
  }) {
    return showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
      builder: (BuildContext sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: ProductFormSheet(product: product, categories: categories),
      ),
    );
  }

  @override
  State<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<ProductFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _price;
  late final TextEditingController _quantity;
  late bool _isActive;
  DateTime? _expiryDate;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final Product? product = widget.product;
    _name = TextEditingController(text: product?.name ?? '');
    _category = TextEditingController(text: product?.category ?? '');
    _price = TextEditingController(
      text: product == null ? '' : _plainNumber(product.price),
    );
    _quantity = TextEditingController(
      text: product == null ? '' : '${product.quantity}',
    );
    _isActive = product?.isActive ?? true;
    _expiryDate = product?.expiryDate;
  }

  String _plainNumber(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _price.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now.add(const Duration(days: 180)),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 3650)),
      locale: const Locale('ar'),
    );
    if (picked != null) {
      setState(() => _expiryDate = picked);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop(
      Product(
        id: widget.product?.id ?? '',
        name: _name.text.trim(),
        category: _category.text.trim(),
        price: double.parse(_price.text.trim()),
        quantity: int.parse(_quantity.text.trim()),
        isActive: _isActive,
        expiryDate: _expiryDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String expiryLabel = _expiryDate == null
        ? 'تاريخ الانتهاء (اختياري)'
        : 'ينتهي في ${_expiryDate!.year}/${_expiryDate!.month}/${_expiryDate!.day}';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _isEditing ? 'تعديل المنتج' : 'منتج جديد',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _name,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'اسم المنتج'),
                validator: (String? value) =>
                    (value == null || value.trim().isEmpty)
                    ? 'اكتب اسم المنتج'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _category,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'القسم'),
                validator: (String? value) =>
                    (value == null || value.trim().isEmpty)
                    ? 'اكتب القسم'
                    : null,
              ),
              if (widget.categories.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: widget.categories
                      .map(
                        (String category) => ActionChip(
                          label: Text(category),
                          onPressed: () => setState(() {
                            _category.text = category;
                          }),
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _price,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: <TextInputFormatter>[
                        const AppNumberFormatter(allowDecimal: true),
                      ],
                      decoration: const InputDecoration(labelText: 'السعر'),
                      validator: (String? value) {
                        final double? price = double.tryParse(
                          (value ?? '').trim(),
                        );
                        if (price == null || price <= 0) return 'سعر غير صحيح';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _quantity,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        const AppNumberFormatter(),
                      ],
                      decoration: const InputDecoration(labelText: 'الكمية'),
                      validator: (String? value) {
                        final int? quantity = int.tryParse(
                          (value ?? '').trim(),
                        );
                        if (quantity == null || quantity < 0) {
                          return 'كمية غير صحيحة';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: _pickExpiry,
                icon: const Icon(Icons.event_outlined),
                label: Text(expiryLabel),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.outline),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _isActive,
                activeThumbColor: AppColors.primary,
                onChanged: (bool value) => setState(() => _isActive = value),
                title: const Text('ظاهر للعملاء'),
                subtitle: const Text('لو قفلته، المنتج مش هيظهر في المتجر'),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: _save,
                child: Text(_isEditing ? 'حفظ التعديل' : 'إضافة المنتج'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
