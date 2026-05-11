import 'package:flutter/material.dart';
import '../../core/storage/local_storage.dart';

class IpConfigPage extends StatefulWidget {
  const IpConfigPage({super.key});

  @override
  State<IpConfigPage> createState() => _IpConfigPageState();
}

class _IpConfigPageState extends State<IpConfigPage> {

  final ipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {

    final ip = await LocalStorage.getServerIp();

    if (ip != null) {
      ipController.text = ip;
    }
  }

  Future<void> save() async {

    final ip = ipController.text.trim();

    if (ip.isEmpty) return;

    await LocalStorage.saveServerIp(ip);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Server IP saved")),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Server Configuration")),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            TextField(
              controller: ipController,
              decoration: const InputDecoration(
                labelText: "Server IP",
                hintText: "192.168.1.50",
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: save,
                child: const Text("Save"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}