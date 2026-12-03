import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../providers/auth_provider.dart';
import '../providers/restaurant_provider.dart';
import '../widgets/order_cart_sheet.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Future<void> _showOrderDetail(BuildContext context, int orderId) async {
    final token = context.read<AuthProvider>().token!;
    final provider = context.read<RestaurantProvider>();
    final colors = Theme.of(context).colorScheme;

    try {
      final Order order = await provider.fetchOrderDetail(token, orderId);
      if (!context.mounted) return;

      bool closing = false;

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setState) => Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Comanda #${order.orderId}',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    _OrderStateBadge(state: order.state),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${provider.getTableLabel(order.tableId)}  •  Atiende: ${provider.getStaffName(order.userId)}',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                Text(
                  'Forma de pago: ${order.paymentMethod}',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                if (order.comments != null && order.comments!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('Nota: ${order.comments}'),
                  ),
                const Divider(height: 24),
                const Text(
                  'Consumo detallado',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...order.items.map((item) {
                  final dishName = provider.getDishName(item.dishId);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$dishName  x${item.quantity}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                              if (item.notes != null && item.notes!.isNotEmpty)
                                Text(
                                  item.notes!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          '\$${item.subtotal?.toStringAsFixed(2) ?? "0.00"}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  );
                }),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total a pagar',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '\$${order.total?.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (order.state == 'ABIERTO')
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: closing
                          ? null
                          : () async {
                              setState(() => closing = true);
                              try {
                                await provider.changeOrderStatus(
                                  token,
                                  order.orderId!,
                                  'PAGADO',
                                  order.paymentMethod,
                                );
                                if (ctx.mounted) {
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'Cuenta cerrada y mesa liberada'),
                                    ),
                                  );
                                }
                              } catch (e) {
                                setState(() => closing = false);
                                if (ctx.mounted) {
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(e.toString()),
                                      backgroundColor: colors.error,
                                    ),
                                  );
                                }
                              }
                            },
                      icon: const Icon(Icons.point_of_sale),
                      label: Text(
                        closing
                            ? 'Procesando...'
                            : 'Cerrar Cuenta y Liberar Mesa',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RestaurantProvider>();
    final token = context.read<AuthProvider>().token!;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => provider.loadAll(token),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
          itemCount: provider.orders.length,
          itemBuilder: (context, index) {
            final o = provider.orders[index];
            final isPaid = o.state == 'PAGADO';

            final badgeAccent = isPaid
                ? (isDark ? const Color(0xFF80CBC4) : const Color(0xFF00695C))
                : colors.primary;

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                onTap: () => _showOrderDetail(context, o.orderId!),
                leading: CircleAvatar(
                  backgroundColor: badgeAccent.withValues(alpha: 0.16),
                  child: Text(
                    '#${o.orderId}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: badgeAccent,
                    ),
                  ),
                ),
                title: Row(
                  children: [
                    Text(
                      provider.getTableLabel(o.tableId),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 8),
                    _OrderStateBadge(state: o.state),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${o.items.length} platillo(s)  •  \$${o.total?.toStringAsFixed(2)}',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ),
                trailing: IconButton(
                  icon: Icon(Icons.delete_outline, color: colors.error),
                  onPressed: () async {
                    try {
                      await provider.removeOrder(token, o.orderId!);
                    } catch (e) {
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
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (_) => const OrderCartSheet(),
          );
        },
        icon: Badge(
          isLabelVisible: provider.cartItems.isNotEmpty,
          label: Text('${provider.cartItems.length}'),
          child: const Icon(Icons.receipt_long),
        ),
        label: const Text('Nueva Comanda'),
      ),
    );
  }
}

class _OrderStateBadge extends StatelessWidget {
  final String state;
  const _OrderStateBadge({required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPaid = state == 'PAGADO';

    final fgColor = isPaid
        ? (isDark ? const Color(0xFF80CBC4) : const Color(0xFF00695C))
        : (isDark ? const Color(0xFFFFCC80) : const Color(0xFF9A5B00));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fgColor.withValues(alpha: isDark ? 0.14 : 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fgColor.withValues(alpha: 0.4)),
      ),
      child: Text(
        isPaid ? 'Pagada' : 'Abierta',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fgColor,
        ),
      ),
    );
  }
}