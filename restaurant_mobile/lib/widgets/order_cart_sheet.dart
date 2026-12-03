import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/restaurant_provider.dart';

class OrderCartSheet extends StatefulWidget {
  const OrderCartSheet({super.key});

  @override
  State<OrderCartSheet> createState() => _OrderCartSheetState();
}

class _OrderCartSheetState extends State<OrderCartSheet> {
  int? _selectedTableId;
  String? _selectedUserId;
  String _paymentMethod = 'EFECTIVO';
  final _commentsCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<RestaurantProvider>();
    final auth = context.read<AuthProvider>();

    if (provider.tables.isNotEmpty) {
      final freeTables = provider.tables.where((t) => t.available);
      _selectedTableId = freeTables.isNotEmpty
          ? freeTables.first.tableId
          : provider.tables.first.tableId;
    }

    if (provider.staffUsers.isNotEmpty) {
      final exists = provider.staffUsers.any((u) => u.id == auth.userId);
      _selectedUserId = exists ? auth.userId : provider.staffUsers.first.id;
    } else {
      _selectedUserId = auth.userId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RestaurantProvider>();
    final token = context.read<AuthProvider>().token!;
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Nueva Comanda',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (provider.cartItems.isNotEmpty)
                  TextButton(
                    onPressed: () => provider.clearCart(),
                    child: const Text('Limpiar'),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              value: _selectedTableId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Mesa',
                prefixIcon: Icon(Icons.table_restaurant_outlined),
              ),
              items: provider.tables
                  .map((t) => DropdownMenuItem(
                        value: t.tableId,
                        child: Text(
                          'Mesa #${t.tableNumber} • ${t.location}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedTableId = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedUserId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Mesero que atiende',
                prefixIcon: Icon(Icons.person_outline),
              ),
              items: provider.staffUsers
                  .map((u) => DropdownMenuItem(
                        value: u.id,
                        child: Text(
                          u.displayLabel,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedUserId = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _paymentMethod,
              decoration: const InputDecoration(
                labelText: 'Método de pago',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 'EFECTIVO', child: Text('Efectivo')),
                DropdownMenuItem(value: 'TARJETA', child: Text('Tarjeta')),
              ],
              onChanged: (v) => setState(() => _paymentMethod = v!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentsCtrl,
              decoration: const InputDecoration(
                labelText: 'Indicaciones generales (opcional)',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const Divider(height: 24),
            const Text(
              'Platillos seleccionados',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            if (provider.cartItems.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'Aún no has agregado platillos desde la pestaña Menú.',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              )
            else
              ...provider.cartItems.map((item) {
                final dishName = provider.getDishName(item.dishId);
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text('$dishName  x${item.quantity}'),
                  subtitle: item.notes != null && item.notes!.isNotEmpty
                      ? Text(item.notes!)
                      : null,
                  trailing: IconButton(
                    icon: Icon(Icons.remove_circle_outline,
                        color: colors.error),
                    onPressed: () => provider.removeFromCart(item.dishId),
                  ),
                );
              }),
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total estimado',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '\$${provider.cartEstimatedTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: (_submitting ||
                          provider.cartItems.isEmpty ||
                          _selectedTableId == null ||
                          _selectedUserId == null)
                      ? null
                      : () async {
                          setState(() => _submitting = true);
                          try {
                            await provider.submitOrder(
                              token: token,
                              tableId: _selectedTableId!,
                              userId: _selectedUserId!,
                              paymentMethod: _paymentMethod,
                              comments: _commentsCtrl.text.trim(),
                            );
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Comanda registrada y enviada a cocina'),
                                ),
                              );
                            }
                          } catch (e) {
                            setState(() => _submitting = false);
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
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Confirmar Orden'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}