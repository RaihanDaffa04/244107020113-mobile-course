import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/prefs.dart';
import '../../../ai/presentation/providers/ai_providers.dart';

final prefsRepositoryProvider = Provider((ref) => PrefsRepository());
final darkModeProvider = AsyncNotifierProvider<DarkModeNotifier, bool>(
  DarkModeNotifier.new,
);
final lastOpenedProvider = FutureProvider<String?>((ref) {
  return ref.watch(prefsRepositoryProvider).getLastOpened();
});

class DarkModeNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(prefsRepositoryProvider).getDarkMode();

  Future<void> toggle() async {
    final next = !(state.value ?? false);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(prefsRepositoryProvider).setDarkMode(next);
      return next;
    });
  }
}

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(prefsRepositoryProvider).markOpenedNow();
      ref.invalidate(lastOpenedProvider);
    });
  }

  Future<void> _configureApiKey() async {
    try {
      final value = await showDialog<String>(
        context: context,
        builder: (context) => const _GeminiApiKeyDialog(),
      );
      if (value == null || !mounted) return;
      await ref.read(aiKeyStoreProvider).saveApiKey(value);
      ref.invalidate(aiApiKeyConfiguredProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gemini API key tersimpan dengan aman.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan API key: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final darkMode = ref.watch(darkModeProvider);
    final lastOpened = ref.watch(lastOpenedProvider);
    final apiKeyConfigured = ref.watch(aiApiKeyConfiguredProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Mode gelap'),
            value: darkMode.value ?? false,
            onChanged: darkMode.isLoading
                ? null
                : (_) => ref.read(darkModeProvider.notifier).toggle(),
          ),
          ListTile(
            title: const Text('Terakhir dibuka'),
            subtitle: Text(lastOpened.value ?? '-'),
          ),
          ListTile(
            leading: const Icon(Icons.key),
            title: const Text('Gemini API key'),
            subtitle: apiKeyConfigured.when(
              data: (configured) => Text(
                configured ? 'Tersimpan di secure storage' : 'Belum diatur',
              ),
              loading: () => const Text('Memeriksa status...'),
              error: (error, _) => Text('Status tidak tersedia: $error'),
            ),
            trailing: apiKeyConfigured.when(
              data: (configured) => TextButton(
                onPressed: _configureApiKey,
                child: Text(configured ? 'Ganti' : 'Atur'),
              ),
              loading: () => const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (error, _) => IconButton(
                tooltip: 'Coba periksa kembali',
                onPressed: () => ref.invalidate(aiApiKeyConfiguredProvider),
                icon: const Icon(Icons.refresh),
              ),
            ),
          ),
          if (darkMode.hasError)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Error: ${darkMode.error}'),
            ),
        ],
      ),
    );
  }
}

class _GeminiApiKeyDialog extends StatefulWidget {
  const _GeminiApiKeyDialog();

  @override
  State<_GeminiApiKeyDialog> createState() => _GeminiApiKeyDialogState();
}

class _GeminiApiKeyDialogState extends State<_GeminiApiKeyDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Gemini API key'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        enableInteractiveSelection: true,
        maxLength: 512,
        decoration: const InputDecoration(
          labelText: 'API key',
          hintText: 'Masukkan key dari Google AI Studio',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Simpan aman'),
        ),
      ],
    );
  }
}
