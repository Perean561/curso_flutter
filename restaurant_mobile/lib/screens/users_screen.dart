import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/staff_user.dart';
import '../providers/auth_provider.dart';
import '../providers/restaurant_provider.dart';
import 'register_screen.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  void _showEditDialog(BuildContext context, StaffUser user) {
    final nombreCtrl = TextEditingController(text: user.nombre);
    final apellidoCtrl = TextEditingController(text: user.apellido);
    final telCtrl = TextEditingController(text: user.telefono);
    final correoCtrl = TextEditingController(text: user.correoElectronico);
    final passCtrl = TextEditingController();
    String rol = user.rol.toUpperCase() == 'ADMIN' ? 'ADMIN' : 'MESERO';
    bool obscurePass = true;
    bool saving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final colors = Theme.of(ctx).colorScheme;
          return AlertDialog(
            title: Text('Editar a ${user.fullName} (${user.id})'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: apellidoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Apellido',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: telCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: correoCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'MESERO',
                          label: Text('Mesero'),
                          icon: Icon(Icons.room_service_outlined),
                        ),
                        ButtonSegment(
                          value: 'ADMIN',
                          label: Text('Admin'),
                          icon: Icon(Icons.admin_panel_settings_outlined),
                        ),
                      ],
                      selected: {rol},
                      onSelectionChanged: (sel) =>
                          setState(() => rol = sel.first),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passCtrl,
                    obscureText: obscurePass,
                    decoration: InputDecoration(
                      labelText: 'Nueva contraseña (opcional)',
                      hintText: 'Dejar vacío para conservar',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePass
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () =>
                            setState(() => obscurePass = !obscurePass),
                      ),
                    ),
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
                        try {
                          await context.read<RestaurantProvider>().editUser(
                            token,
                            user.id,
                            {
                              'nombre': nombreCtrl.text.trim(),
                              'apellido': apellidoCtrl.text.trim(),
                              'telefono': telCtrl.text.trim(),
                              'rol': rol,
                              'correoElectronico': correoCtrl.text.trim(),
                              if (passCtrl.text.trim().isNotEmpty)
                                'password': passCtrl.text.trim(),
                            },
                          );
                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Datos del empleado actualizados'),
                              ),
                            );
                          }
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

  Future<void> _confirmDelete(BuildContext context, StaffUser user) async {
    final colors = Theme.of(context).colorScheme;
    final token = context.read<AuthProvider>().token!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar integrante'),
        content: Text(
          '¿Seguro que deseas eliminar a ${user.fullName} (${user.id}) del sistema?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await context.read<RestaurantProvider>().removeUser(token, user.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario eliminado')),
        );
      }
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
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RestaurantProvider>();
    final auth = context.watch<AuthProvider>();
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => provider.loadAll(auth.token!),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
          itemCount: provider.staffUsers.length,
          itemBuilder: (context, index) {
            final u = provider.staffUsers[index];
            final isUserAdmin = u.rol.toUpperCase() == 'ADMIN';
            final isSelf = u.id.toUpperCase() == auth.userId.toUpperCase();

            final badgeColor = isUserAdmin
                ? colors.primary
                : (isDark ? const Color(0xFF80CBC4) : const Color(0xFF00695C));

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: badgeColor.withValues(alpha: 0.16),
                      child: Text(
                        u.nombre.isNotEmpty
                            ? u.nombre[0].toUpperCase()
                            : u.id[0],
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: badgeColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  u.fullName.isEmpty ? u.id : u.fullName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: badgeColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: badgeColor.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Text(
                                  u.rol,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: badgeColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'ID: ${u.id}${u.correoElectronico.isNotEmpty ? " • ${u.correoElectronico}" : ""}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: colors.onSurfaceVariant,
                      ),
                      onPressed: () => _showEditDialog(context, u),
                    ),
                    if (!isSelf)
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: colors.error,
                        ),
                        onPressed: () => _confirmDelete(context, u),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RegisterScreen()),
          );
          if (context.mounted) {
            await context.read<RestaurantProvider>().loadAll(auth.token!);
          }
        },
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Nuevo Usuario'),
      ),
    );
  }
}