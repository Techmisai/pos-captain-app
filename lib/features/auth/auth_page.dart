import 'package:captain_app/data/api/settings_api.dart';
import 'package:captain_app/features/settings/ip_config_page.dart';
import 'package:captain_app/features/settings/settings_state.dart';
import 'package:flutter/material.dart';
import '../../data/repositories/auth_repository.dart';

class AuthPage extends StatefulWidget {
  final Function(String role) onLoginSuccess;
  const AuthPage({super.key, required this.onLoginSuccess});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _repo = AuthRepository();
  final nameCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  bool loading = false;
  String? error;

  Future<void> login() async {
    setState(() {
      loading = true;
      error = null;
    });

    final res = await _repo.login(nameCtrl.text, passCtrl.text);

    setState(() => loading = false);

    if (res.success) {
      final settingsApi = SettingsApi();
      final premium = await settingsApi.getBool("premiumPriceInclusive");
      final parcel  = await settingsApi.getBool("parcelPriceInclusive");
      if (premium.success) AppSettings.premiumPriceInclusive = premium.data ?? false;
      if (parcel.success)  AppSettings.parcelPriceInclusive  = parcel.data ?? false;
      widget.onLoginSuccess(res.data!.role);
    }
    else {
      setState(() => error = res.message ?? "Login failed");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Captain Login", style: TextStyle(fontSize: 20)),
              const SizedBox(height: 16),

              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: "Username"),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(hintText: "Password"),
              ),
              const SizedBox(height: 20),

              if (error != null)
                Text(error!, style: const TextStyle(color: Colors.red)),

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: loading ? null : login,
                child: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Login"),
              ),

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const IpConfigPage(),
                    ),
                  );
                },
                child: const Text("Configure Server"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}