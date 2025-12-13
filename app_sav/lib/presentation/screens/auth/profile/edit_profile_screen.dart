// ==================== presentation/screens/profile/edit_profile_screen.dart ====================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
//import 'package:app_sav/data/models/user_model.dart'; 
import 'package:app_sav/core/widgets/custom_button.dart';
import 'package:app_sav/core/widgets/custom_text_field.dart';
import 'package:app_sav/config/theme/app_colors.dart';
import 'package:app_sav/core/utils/validators.dart';
import 'package:app_sav/presentation/providers/profile_provider.dart';
import 'package:app_sav/presentation/providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);
  
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _adresseController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String? _selectedImagePath;
  
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }
  
  void _loadUserData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    final user = profileProvider.profile ?? authProvider.currentUser;
    
    if (user != null) {
      _nomController.text = user.nom;
      _prenomController.text = user.prenom;
      _emailController.text = user.email;
      _telephoneController.text = user.telephone ?? '';
      _adresseController.text = user.adresse ?? '';
    }
  }
  
  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _adresseController.dispose();
    super.dispose();
  }
  
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _selectedImagePath = image.path;
        });
        
        // Upload l'image immédiatement
        final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
        final success = await profileProvider.uploadPhoto(image.path);
        
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Photo mise à jour avec succès'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  
  Future<void> _handleSave() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
      final currentUser = profileProvider.profile ?? authProvider.currentUser;
      
      if (currentUser != null) {
        final updatedUser = currentUser.copyWith(
          nom: _nomController.text.trim(),
          prenom: _prenomController.text.trim(),
          email: _emailController.text.trim(),
          telephone: _telephoneController.text.trim(),
          adresse: _adresseController.text.trim(),
        );
        
        final success = await profileProvider.updateProfile(updatedUser);
        
        if (success && mounted) {
          // Mettre à jour aussi dans AuthProvider
          authProvider.updateUser(updatedUser);
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profil mis à jour avec succès'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(profileProvider.errorMessage ?? 'Erreur de mise à jour'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier le profil'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Photo de profil
              Consumer2<AuthProvider, ProfileProvider>(
                builder: (context, authProvider, profileProvider, _) {
                  final user = profileProvider.profile ?? authProvider.currentUser;
                  
                  return Center(
                    child: Stack(
                      children: [
                        Hero(
                          tag: 'profile_photo',
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: AppColors.primary.withOpacity(0.1),
                            child: user?.photoUrl != null
                                ? ClipOval(
                                    child: Image.network(
                                      user!.photoUrl!,
                                      width: 120,
                                      height: 120,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.person,
                                        size: 60,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  )
                                : const Icon(
                                    Icons.person,
                                    size: 60,
                                    color: AppColors.primary,
                                  ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                              onPressed: _pickImage,
                            ),
                          ),
                        ),
                        if (profileProvider.isUpdating)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),
              
              CustomTextField(
                label: 'Nom',
                controller: _nomController,
                validator: (val) => Validators.validateRequired(val, 'Le nom'),
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Prénom',
                controller: _prenomController,
                validator: (val) => Validators.validateRequired(val, 'Le prénom'),
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Email',
                controller: _emailController,
                validator: Validators.validateEmail,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Téléphone',
                controller: _telephoneController,
                validator: Validators.validatePhone,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Adresse',
                controller: _adresseController,
                validator: (val) => Validators.validateRequired(val, 'L\'adresse'),
                prefixIcon: Icons.location_on_outlined,
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              
              Consumer<ProfileProvider>(
                builder: (context, profileProvider, _) {
                  return CustomButton(
                    text: 'Enregistrer les modifications',
                    onPressed: _handleSave,
                    isLoading: profileProvider.isUpdating,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}