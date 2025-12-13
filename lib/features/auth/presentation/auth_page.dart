import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_view_model.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _emailCtrl = TextEditingController(text: 'client@sav.test');
  final _pwdCtrl = TextEditingController(text: 'client123');
  bool _loginMode = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _pwdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Compte client')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pwdCtrl,
              decoration: const InputDecoration(labelText: 'Mot de passe'),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            if (vm.error != null)
              Text(vm.error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: vm.loading
                  ? const SizedBox(
                      height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.lock_open),
              label: Text(_loginMode ? 'Se connecter' : "Créer le compte"),
              onPressed: vm.loading
                  ? null
                  : () {
                      if (_loginMode) {
                        vm.login(_emailCtrl.text.trim(), _pwdCtrl.text.trim());
                      } else {
                        vm.register(_emailCtrl.text.trim(), _pwdCtrl.text.trim());
                      }
                    },
            ),
            TextButton(
              onPressed: () => setState(() => _loginMode = !_loginMode),
              child: Text(_loginMode ? "Créer un compte" : "J'ai déjà un compte"),
            ),
            TextButton(
              onPressed: () => vm.reset(_emailCtrl.text.trim()),
              child: const Text('Mot de passe oublié ?'),
            ),
            const Divider(height: 32),
            if (vm.me != null)
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(vm.me!.email),
                subtitle: Text('Rôle: ${vm.me!.role}'),
                trailing: IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: vm.logout,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

