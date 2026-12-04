import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';
import 'user_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => UserProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Profil & Tema',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            brightness: Brightness.light,
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            brightness: Brightness.dark,
            useMaterial3: true,
          ),
          themeMode: themeProvider.themeMode,
          home: const HomePage(),
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _namaController = TextEditingController();

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  String _sapa() {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat pagi';
    if (jam < 15) return 'Selamat siang';
    if (jam < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _simpan(UserProvider user) async {
    final teks = _namaController.text.trim();
    if (teks.isEmpty) {
      _pesan('Nama tidak boleh kosong');
      return;
    }
    FocusScope.of(context).unfocus();
    await user.simpanNama(teks);
    _namaController.clear();
    if (!mounted) return;
    _pesan('Nama tersimpan: $teks');
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final theme = context.watch<ThemeProvider>();
    final cs = Theme.of(context).colorScheme;

    // Tunggu sampai nama selesai dibaca supaya tidak berkedip
    if (!user.siap) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Tema'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ---------- Kartu sapaan ----------
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [cs.primary, cs.tertiary],
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: cs.onPrimary.withValues(alpha: 0.2),
                  child: user.adaNama
                      ? Text(
                          user.nama[0].toUpperCase(),
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: cs.onPrimary,
                          ),
                        )
                      : Icon(Icons.person, size: 48, color: cs.onPrimary),
                ),
                const SizedBox(height: 16),
                Text(
                  _sapa(),
                  style: TextStyle(
                      color: cs.onPrimary.withValues(alpha: 0.85), fontSize: 16),
                ),
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: Text(
                    user.adaNama ? user.nama : 'Pengguna Baru',
                    key: ValueKey(user.nama),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: cs.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.adaNama
                      ? 'Senang bertemu lagi!'
                      : 'Masukkan namamu di bawah ini',
                  style: TextStyle(color: cs.onPrimary.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ---------- Input nama ----------
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.badge_outlined, color: cs.primary),
                      const SizedBox(width: 8),
                      Text('Nama Pengguna',
                          style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _namaController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _simpan(user),
                    decoration: InputDecoration(
                      labelText: user.adaNama ? 'Ganti nama' : 'Nama kamu',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _simpan(user),
                          icon: const Icon(Icons.save),
                          label: const Text('Simpan'),
                        ),
                      ),
                      if (user.adaNama) ...[
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await user.hapusNama();
                            if (!mounted) return;
                            _pesan('Nama dihapus');
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Hapus'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ---------- Mode gelap ----------
          Card(
            child: SwitchListTile(
              secondary: Icon(
                theme.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: cs.primary,
              ),
              title: const Text('Mode Gelap'),
              subtitle: Text(theme.isDarkMode ? 'Aktif' : 'Nonaktif'),
              value: theme.isDarkMode,
              onChanged: (value) =>
                  context.read<ThemeProvider>().toggleTheme(value),
            ),
          ),
          const SizedBox(height: 16),

          // ---------- Info ----------
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.save_alt, size: 16, color: cs.outline),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Nama & tema tersimpan di perangkat (SharedPreferences)',
                  style: TextStyle(color: cs.outline, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}