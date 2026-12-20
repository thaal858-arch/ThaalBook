import 'package:flutter/material.dart';

import '../models/pos_menu_item.dart';
import '../models/pos_variant.dart';
import '../repositories/pos_category_repository.dart';
import '../repositories/pos_menu_repository.dart';

class PosMenuManagementScreen extends StatefulWidget {
  const PosMenuManagementScreen({
    super.key,
    required this.menuRepository,
    required this.categoryRepository,
  });

  final PosMenuRepository menuRepository;
  final PosCategoryRepository categoryRepository;

  @override
  State<PosMenuManagementScreen> createState() =>
      _PosMenuManagementScreenState();
}

class _PosMenuManagementScreenState extends State<PosMenuManagementScreen> {
  late List<PosMenuItem> data;

  @override
  void initState() {
    super.initState();
    data = widget.menuRepository.getAll();
  }

  Future<void> edit([PosMenuItem? old]) async {
    final nameController = TextEditingController(text: old?.name ?? '');
    final priceController = TextEditingController(
      text: old?.basePrice.toString() ?? '',
    );
    final gstController = TextEditingController(
      text: old?.gstPercent.toString() ?? '0',
    );
    final halfController = TextEditingController();
    final fullController = TextEditingController();

    for (final variant in old?.variants ?? <PosVariant>[]) {
      if (variant.name == 'Half') {
        halfController.text = variant.price.toString();
      }
      if (variant.name == 'Full') {
        fullController.text = variant.price.toString();
      }
    }

    final categories = widget.categoryRepository
        .getAll()
        .where((category) => category.isActive)
        .toList();
    String? categoryId =
        old?.categoryId ?? (categories.isEmpty ? null : categories.first.id);
    bool isActive = old?.isActive ?? true;
    bool isOutOfStock = old?.isOutOfStock ?? false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(old == null ? 'Add item' : 'Edit item'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  DropdownButtonFormField<String>(
                    value: categoryId,
                    items: categories
                        .map(
                          (category) => DropdownMenuItem(
                            value: category.id,
                            child: Text(category.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setDialogState(() => categoryId = value);
                    },
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                  TextField(
                    controller: priceController,
                    decoration: const InputDecoration(labelText: 'Price'),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: gstController,
                    decoration: const InputDecoration(labelText: 'GST %'),
                    keyboardType: TextInputType.number,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: halfController,
                          decoration: const InputDecoration(
                            labelText: 'Half price',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: fullController,
                          decoration: const InputDecoration(
                            labelText: 'Full price',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    title: const Text('Active'),
                    value: isActive,
                    onChanged: (value) {
                      setDialogState(() => isActive = value);
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Out of stock'),
                    value: isOutOfStock,
                    onChanged: (value) {
                      setDialogState(() => isOutOfStock = value);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true &&
        categoryId != null &&
        nameController.text.trim().isNotEmpty) {
      final price = double.tryParse(priceController.text);
      final tax = double.tryParse(gstController.text);
      final halfPrice = halfController.text.isEmpty
          ? null
          : double.tryParse(halfController.text);
      final fullPrice = fullController.text.isEmpty
          ? null
          : double.tryParse(fullController.text);

      if (price != null &&
          tax != null &&
          (halfController.text.isEmpty || halfPrice != null) &&
          (fullController.text.isEmpty || fullPrice != null)) {
        final variants = <PosVariant>[];
        if (halfPrice != null) {
          variants.add(
            PosVariant(
              id: 'half',
              name: 'Half',
              price: halfPrice,
              gstPercent: tax,
            ),
          );
        }
        if (fullPrice != null) {
          variants.add(
            PosVariant(
              id: 'full',
              name: 'Full',
              price: fullPrice,
              gstPercent: tax,
            ),
          );
        }

        try {
          await widget.menuRepository.save(
            PosMenuItem(
              id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
              categoryId: categoryId,
              name: nameController.text.trim(),
              basePrice: price,
              gstPercent: tax,
              isActive: isActive,
              isOutOfStock: isOutOfStock,
              variants: variants,
            ),
          );
          if (mounted) {
            setState(() => data = widget.menuRepository.getAll());
          }
        } catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$error')),
            );
          }
        }
      }
    }

    nameController.dispose();
    priceController.dispose();
    gstController.dispose();
    halfController.dispose();
    fullController.dispose();
  }

  Future<void> _setActive(PosMenuItem item, bool value) async {
    await widget.menuRepository.save(
      PosMenuItem(
        id: item.id,
        categoryId: item.categoryId,
        name: item.name,
        basePrice: item.basePrice,
        gstPercent: item.gstPercent,
        isActive: value,
        isOutOfStock: item.isOutOfStock,
        variants: item.variants,
      ),
    );
    if (mounted) {
      setState(() => data = widget.menuRepository.getAll());
    }
  }

  Future<void> _delete(PosMenuItem item) async {
    await widget.menuRepository.delete(item.id);
    if (mounted) {
      setState(() => data = widget.menuRepository.getAll());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menu items')),
      body: ListView(
        children: [
          for (final item in data)
            ListTile(
              title: Text(item.name),
              subtitle: Text(
                'Price ${item.basePrice} | GST ${item.gstPercent}%',
              ),
              trailing: Wrap(
                children: [
                  Switch(
                    value: item.isActive,
                    onChanged: (value) => _setActive(item, value),
                  ),
                  IconButton(
                    onPressed: () => edit(item),
                    icon: const Icon(Icons.edit),
                  ),
                  IconButton(
                    onPressed: () => _delete(item),
                    icon: const Icon(Icons.delete),
                  ),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => edit(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
