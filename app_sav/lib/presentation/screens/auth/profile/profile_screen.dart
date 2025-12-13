// ==================== presentation/screens/profile/profile_screen.dart ====================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_sav/presentation/screens/auth/login_screen.dart';
import 'package:app_sav/core/widgets/loading_widget.dart';
import 'package:app_sav/config/routes/app_routes.dart';
import 'package:app_sav/config/theme/app_colors.dart';
import 'package:app_sav/presentation/providers/profile_provider.dart';
import 'package:app_sav/presentation/providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);
  
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
      profileProvider.loadProfile();
    });
  }
  
  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Déconnexion',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    
    if (confirmed == true && mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.logout();
      
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer2<AuthProvider, ProfileProvider>(
        builder: (context, authProvider, profileProvider, _) {
          if (profileProvider.isLoading) {
            return const LoadingWidget(message: 'Chargement du profil...');
          }
          
          final user = profileProvider.profile ?? authProvider.currentUser;
          
          if (user == null) {
            return const Center(
              child: Text('Aucune information disponible'),
            );
          }
          
          return CustomScrollView(
            slivers: [
              // App Bar avec photo de profil - SANS OVERFLOW
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: AppColors.primary,
                flexibleSpace: LayoutBuilder(
                  builder: (context, constraints) {
                    // Calculer si on est en mode collapsed
                    final isCollapsed = constraints.biggest.height <= kToolbarHeight + 50;
                    
                    return FlexibleSpaceBar(
                      centerTitle: true,
                      title: isCollapsed
                          ? Text(
                              user.prenom,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : null,
                      background: Container(
                        decoration: const BoxDecoration(
                          gradient: AppColors.primaryGradient,
                        ),
                        child: SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(height: 60),
                                // Photo de profil
                                Hero(
                                  tag: 'profile_photo',
                                  child: CircleAvatar(
                                    radius: 50,
                                    backgroundColor: Colors.white,
                                    child: user.photoUrl != null
                                        ? ClipOval(
                                            child: Image.network(
                                              user.photoUrl!,
                                              width: 100,
                                              height: 100,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(
                                                Icons.person,
                                                size: 50,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          )
                                        : const Icon(
                                            Icons.person,
                                            size: 50,
                                            color: AppColors.primary,
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Nom - avec contraintes pour éviter l'overflow
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: MediaQuery.of(context).size.width - 100,
                                  ),
                                  child: Text(
                                    user.fullName,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                // Email
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: MediaQuery.of(context).size.width - 100,
                                  ),
                                  child: Text(
                                    user.email,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.white70,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.editProfile);
                    },
                  ),
                ],
              ),
              
              // Contenu
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Informations personnelles
                      _buildInfoCard(
                        title: 'Informations personnelles',
                        children: [
                          _buildInfoRow(
                            Icons.person_outline,
                            'Nom complet',
                            user.fullName,
                          ),
                          _buildInfoRow(
                            Icons.email_outlined,
                            'Email',
                            user.email,
                          ),
                          _buildInfoRow(
                            Icons.phone_outlined,
                            'Téléphone',
                            user.telephone ?? 'Non renseigné',
                          ),
                          _buildInfoRow(
                            Icons.location_on_outlined,
                            'Adresse',
                            user.adresse ?? 'Non renseignée',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Paramètres
                      _buildActionCard(
                        title: 'Paramètres',
                        children: [
                          _buildActionTile(
                            Icons.lock_outline,
                            'Mot de passe',
                            'Modifier mon mot de passe',
                            () {
                              _showChangePasswordDialog(context);
                            },
                          ),
                          _buildActionTile(
                            Icons.notifications_outlined,
                            'Notifications',
                            'Gérer mes notifications',
                            () {
                              _showNotificationSettings(context);
                            },
                          ),
                          _buildActionTile(
                            Icons.language,
                            'Langue',
                            'Changer la langue de l\'application',
                            () {
                              _showLanguageDialog(context);
                            },
                          ),
                          _buildActionTile(
                            Icons.logout,
                            'Déconnexion',
                            'Se déconnecter de l\'application',
                            _handleLogout,
                            color: AppColors.error,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
  
  void _showChangePasswordDialog(BuildContext context) {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le mot de passe'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: oldPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Ancien mot de passe',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Nouveau mot de passe',
                  prefixIcon: Icon(Icons.lock),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Requis';
                  }
                  if (value.length < 6) {
                    return 'Minimum 6 caractères';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirmer le mot de passe',
                  prefixIcon: Icon(Icons.lock),
                ),
                validator: (value) {
                  if (value != newPasswordController.text) {
                    return 'Les mots de passe ne correspondent pas';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                // TODO: Implémenter le changement de mot de passe
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Mot de passe modifié avec succès'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Modifier'),
          ),
        ],
      ),
    );
  }
  
  void _showNotificationSettings(BuildContext context) {
    bool notifMessages = true;
    bool notifRdv = true;
    bool notifPromotions = false;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Notifications'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: const Text('Messages'),
                subtitle: const Text('Recevoir les notifications de messages'),
                value: notifMessages,
                onChanged: (value) {
                  setState(() {
                    notifMessages = value;
                  });
                },
              ),
              SwitchListTile(
                title: const Text('Rendez-vous'),
                subtitle: const Text('Rappels de rendez-vous'),
                value: notifRdv,
                onChanged: (value) {
                  setState(() {
                    notifRdv = value;
                  });
                },
              ),
              SwitchListTile(
                title: const Text('Promotions'),
                subtitle: const Text('Offres et nouveautés'),
                value: notifPromotions,
                onChanged: (value) {
                  setState(() {
                    notifPromotions = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
            ElevatedButton(
              onPressed: () {
                // TODO: Sauvegarder les préférences
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Préférences enregistrées'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
  
  void _showLanguageDialog(BuildContext context) {
    String selectedLanguage = 'fr';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choisir la langue'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Français'),
              subtitle: const Text('French'),
              value: 'fr',
              groupValue: selectedLanguage,
              onChanged: (value) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Langue changée: Français'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
            RadioListTile<String>(
              title: const Text('العربية'),
              subtitle: const Text('Arabic'),
              value: 'ar',
              groupValue: selectedLanguage,
              onChanged: (value) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم تغيير اللغة: العربية'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
            RadioListTile<String>(
              title: const Text('English'),
              subtitle: const Text('English'),
              value: 'en',
              groupValue: selectedLanguage,
              onChanged: (value) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Language changed: English'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildActionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
  
  Widget _buildActionTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.primary),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: color ?? AppColors.textPrimary,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}