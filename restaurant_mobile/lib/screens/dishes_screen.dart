import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/dish.dart';
import '../providers/auth_provider.dart';
import '../providers/restaurant_provider.dart';

class DishesScreen extends StatefulWidget {
  const DishesScreen({super.key});

  @override
  State<DishesScreen> createState() => _DishesScreenState();
}

class _DishesScreenState extends State<DishesScreen> {
  String _selectedCategory = 'Todos';

  void _showDishForm(BuildContext context, {Dish? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final catCtrl =
        TextEditingController(text: existing?.category ?? 'Plato Fuerte');
    final priceCtrl =
        TextEditingController(text: existing?.price.toString() ?? '');
    bool available = existing?.available ?? true;
    File? pickedImage;
    bool saving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final colors = Theme.of(ctx).colorScheme;
          return AlertDialog(
            title: Text(existing == null ? 'Nuevo Platillo' : 'Editar Platillo'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () async {
                      final xFile = await ImagePicker().pickImage(
                        source: ImageSource.gallery,
                        imageQuality: 75,
                      );
                      if (xFile != null) {
                        setState(() => pickedImage = File(xFile.path));
                      }
                    },
                    child: Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.outline),
                      ),
                      child: pickedImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(pickedImage!, fit: BoxFit.cover),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 34,
                                  color: colors.primary,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Toca para subir fotografía',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Nombre del platillo'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: catCtrl,
                    decoration: const InputDecoration(labelText: 'Categoría'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Precio (\$ MXN)'),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Disponible en menú'),
                    value: available,
                    onChanged: (v) => setState(() => available = v),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        setState(() => saving = true);
                        final token = context.read<AuthProvider>().token!;
                        final model = Dish(
                          name: nameCtrl.text.trim(),
                          category: catCtrl.text.trim(),
                          price: double.tryParse(priceCtrl.text) ?? 0,
                          available: available,
                        );
                        try {
                          if (existing == null) {
                            await context
                                .read<RestaurantProvider>()
                                .addDish(token, model, pickedImage);
                          } else {
                            await context.read<RestaurantProvider>().editDish(
                                token, existing.dishId!, model, pickedImage);
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        } catch (e) {
                          setState(() => saving = false);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                                backgroundColor: colors.error,
                              ),
                            );
                          }
                        }
                      },
                child: saving
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onPrimary,
                        ),
                      )
                    : const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddToCartDialog(BuildContext context, Dish dish) {
    int qty = 1;
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final colors = Theme.of(ctx).colorScheme;
          return AlertDialog(
            title: Text(dish.name),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '\$${dish.price.toStringAsFixed(2)} c/u',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      icon: const Icon(Icons.remove),
                      onPressed: qty > 1 ? () => setState(() => qty--) : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        '$qty',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      icon: const Icon(Icons.add),
                      onPressed: () => setState(() => qty++),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notas para cocina (opcional)',
                    hintText: 'Ej. Sin cebolla, término medio',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  context
                      .read<RestaurantProvider>()
                      .addToCart(dish, qty, notesCtrl.text.trim());
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('${dish.name} (x$qty) agregado a la comanda'),
                    ),
                  );
                },
                child: const Text('Agregar a Comanda'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RestaurantProvider>();
    final token = context.read<AuthProvider>().token!;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final priceColor =
        isDark ? const Color(0xFF80CBC4) : const Color(0xFF00695C);

    final categories = <String>{
      'Todos',
      ...provider.dishes.map((d) => d.category),
    }.toList();

    final filtered = _selectedCategory == 'Todos'
        ? provider.dishes
        : provider.dishes
            .where((d) => d.category == _selectedCategory)
            .toList();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => provider.loadAll(token),
        child: Column(
          children: [
            SizedBox(
              height: 54,
              child: ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final selected = cat == _selectedCategory;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    selectedColor: colors.primaryContainer,
                    labelStyle: TextStyle(
                      color: selected
                          ? colors.onPrimaryContainer
                          : colors.onSurfaceVariant,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final d = filtered[index];
                  final imageUrl = provider.getDishImage(d);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: 62,
                              height: 62,
                              color: colors.primaryContainer
                                  .withValues(alpha: 0.4),
                              child: imageUrl != null
                                  ? Image.network(
                                      imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Icon(
                                        Icons.restaurant,
                                        size: 26,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    )
                                  : Icon(
                                      Icons.restaurant,
                                      size: 26,
                                      color: colors.onSurfaceVariant,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  d.category,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '\$${d.price.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: priceColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FilledButton.tonalIcon(
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  minimumSize: const Size(0, 32),
                                ),
                                onPressed: d.available
                                    ? () => _showAddToCartDialog(context, d)
                                    : null,
                                icon: const Icon(Icons.add_shopping_cart,
                                    size: 16),
                                label: const Text('Pedir',
                                    style: TextStyle(fontSize: 12)),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(Icons.edit_outlined,
                                        size: 18,
                                        color: colors.onSurfaceVariant),
                                    onPressed: () =>
                                        _showDishForm(context, existing: d),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(Icons.delete_outline,
                                        size: 18, color: colors.error),
                                    onPressed: () async {
                                      try {
                                        await provider.removeDish(
                                            token, d.dishId!);
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(e.toString()),
                                              backgroundColor: colors.error,
                                            ),
                                          );
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDishForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Platillo'),
      ),
    );
  }
}