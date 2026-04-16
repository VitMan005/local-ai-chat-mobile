import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/ollama_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _urlController = TextEditingController();
  final _modelController = TextEditingController();
  List<String> _availableModels = [];
  bool _isFetching = false;
  String _statusMsg = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _urlController.text = prefs.getString('server_url') ?? 'http://localhost:11434';
    _modelController.text = prefs.getString('model') ?? 'llama3';
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_url', _urlController.text.trim());
    await prefs.setString('model', _modelController.text.trim());
    setState(() => _statusMsg = '✅ Settings saved!');
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _statusMsg = '');
  }

  Future<void> _fetchModels() async {
    setState(() {
      _isFetching = true;
      _statusMsg = '';
      _availableModels = [];
    });
    try {
      final service = OllamaService(
        baseUrl: _urlController.text.trim(),
        model: _modelController.text.trim(),
      );
      final models = await service.listModels();
      setState(() => _availableModels = models);
    } catch (e) {
      setState(() => _statusMsg = '⚠️ Could not connect: ${e.toString()}');
    } finally {
      setState(() => _isFetching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Ollama Server', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          const Text(
            'Run Ollama locally or on a server. On Android, use your machine\'s local IP instead of localhost.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _urlController,
            decoration: const InputDecoration(
              labelText: 'Server URL',
              hintText: 'http://192.168.1.x:11434',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _modelController,
            decoration: const InputDecoration(
              labelText: 'Model name',
              hintText: 'llama3, mistral, phi3, gemma2...',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isFetching ? null : _fetchModels,
                  icon: _isFetching
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.refresh),
                  label: const Text('Fetch Models'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2A2A2A)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _saveSettings,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C8FF5)),
                ),
              ),
            ],
          ),
          if (_statusMsg.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(_statusMsg, style: const TextStyle(color: Colors.grey)),
          ],
          if (_availableModels.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('Available Models', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            ..._availableModels.map(
              (m) => ListTile(
                dense: true,
                leading: const Icon(Icons.model_training, color: Color(0xFF7C8FF5)),
                title: Text(m),
                trailing: const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
                onTap: () => _modelController.text = m,
              ),
            ),
          ],
          const SizedBox(height: 32),
          const Divider(color: Color(0xFF2E2E2E)),
          const SizedBox(height: 16),
          const Text('How to set up Ollama', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
          _step('1', 'Install Ollama from ollama.com'),
          _step('2', 'Run: ollama pull llama3'),
          _step('3', 'Start server: OLLAMA_HOST=0.0.0.0 ollama serve'),
          _step('4', 'Use your machine\'s local IP in the URL above'),
        ],
      ),
    );
  }

  Widget _step(String num, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFF7C8FF5),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Center(child: Text(num, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 13))),
        ],
      ),
    );
  }
}
