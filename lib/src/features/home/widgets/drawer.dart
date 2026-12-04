import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vendas_app/src/application/ui/theme_controller.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<ThemeController>();

    return Drawer(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const DrawerHeader(
                  decoration: BoxDecoration(color: Colors.blue),
                  child: Text(
                    'Vendas App',
                    style: TextStyle(color: Colors.white, fontSize: 24),
                  ),
                ),
                ListTile(
                  title: const Text('Home'),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text('Clientes'),
                  onTap: () {
                    Navigator.pushNamed(context, '/clients');
                  },
                ),
                ListTile(
                  title: const Text('Produtos'),
                  onTap: () {
                    Navigator.pushNamed(context, '/products');
                  },
                ),
                ListTile(
                  title: const Text('Categorias'),
                  onTap: () {
                    Navigator.pushNamed(context, '/categories');
                  },
                ),
                ListTile(
                  title: const Text('Pedidos'),
                  onTap: () {
                    Navigator.pushNamed(context, '/orders');
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: Icon(
              themeController.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
            title: const Text('Tema escuro'),
            subtitle: Text(
              themeController.isDarkMode ? 'Ativado' : 'Desativado',
            ),
            value: themeController.isDarkMode,
            onChanged: (_) => themeController.toggleTheme(),
          ),
        ],
      ),
    );
  }
}
