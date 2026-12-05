import 'package:flutter/material.dart';
import '../providers/trade_provider.dart';

class SettingsScreen extends StatefulWidget {
  final TradeProvider provider;

  const SettingsScreen({super.key, required this.provider});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlController;
  late TextEditingController _accountController;
  late bool _demoMode;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.provider.baseUrl);
    _accountController =
        TextEditingController(text: widget.provider.accountId.toString());
    _demoMode = widget.provider.useDemoMode;
  }

  @override
  void dispose() {
    _urlController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  Future<void> _saveAndSync() async {
    final parsedId = int.tryParse(_accountController.text.trim()) ?? 1;
    await widget.provider.updateConnectionSettings(
      newBaseUrl: _urlController.text.trim(),
      newAccountId: parsedId,
      demoMode: _demoMode,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.provider.statusMessage ?? 'Settings saved and synced.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Data Source & FastAPI Sync',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use Offline Demo Data'),
                  subtitle: const Text(
                    'Turn off to sync live with your PC FastAPI server',
                  ),
                  value: _demoMode,
                  onChanged: (val) => setState(() => _demoMode = val),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _urlController,
                  enabled: !_demoMode,
                  decoration: const InputDecoration(
                    labelText: 'FastAPI Base URL',
                    hintText: 'http://192.168.1.45:8000',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _accountController,
                  enabled: !_demoMode,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Account ID',
                    hintText: '1',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                        widget.provider.isLoading ? null : _saveAndSync,
                    icon: const Icon(Icons.sync),
                    label: const Text('Save & Sync Trades'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Switch between Dark and Light Material 3 theme'),
            value: widget.provider.isDarkMode,
            onChanged: widget.provider.toggleDarkMode,
          ),
        ),
      ],
    );
  }
}