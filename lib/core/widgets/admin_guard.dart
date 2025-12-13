import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/viewmodels/auth_view_model.dart';

/// Widget qui protège l'accès à une page réservée aux administrateurs.
///
/// Si l'utilisateur n'est pas admin, affiche un message d'erreur.
/// Sinon, affiche le widget enfant.
///
/// Exemple d'utilisation :
/// ```dart
/// AdminGuard(
///   child: OfferAdminPage(),
/// )
/// ```
class AdminGuard extends StatelessWidget {
  const AdminGuard({
    super.key,
    required this.child,
    this.fallbackMessage = 'Accès réservé aux administrateurs.',
  });

  /// Le widget à afficher si l'utilisateur est admin.
  final Widget child;

  /// Message à afficher si l'utilisateur n'est pas admin.
  final String fallbackMessage;

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final user = authVm.currentUser;

    // Vérifie si l'utilisateur est connecté et a le rôle admin
    final isAdmin = user != null && _isAdminRole(user.role);

    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Accès refusé'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  fallbackMessage,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Vous devez être administrateur pour accéder à cette page.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return child;
  }

  /// Vérifie si le rôle correspond à un administrateur.
  ///
  /// Accepte les rôles : 'admin', 'administrator', 'ADMIN'
  bool _isAdminRole(String role) {
    final normalizedRole = role.toLowerCase().trim();
    return normalizedRole == 'admin' ||
        normalizedRole == 'administrator' ||
        normalizedRole == 'super_admin';
  }
}

/// Extension pour vérifier facilement si un utilisateur est admin.
extension UserRoleExtension on String {
  /// Retourne true si le rôle est celui d'un administrateur.
  bool get isAdmin {
    final normalized = toLowerCase().trim();
    return normalized == 'admin' ||
        normalized == 'administrator' ||
        normalized == 'super_admin';
  }
}

