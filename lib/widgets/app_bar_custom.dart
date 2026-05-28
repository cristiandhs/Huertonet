import 'package:flutter/material.dart';
import '../app_theme.dart';

class AppBarCustom extends StatelessWidget implements PreferredSizeWidget {
  final String? userName;
  final VoidCallback? onLogout;

  const AppBarCustom({
    super.key,
    this.userName,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.primaryColor,
      title: const Icon(Icons.spa, color: Colors.white),
      actions: [
        if (userName != null)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  userName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        if (onLogout != null)
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
