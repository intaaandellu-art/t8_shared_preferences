import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan nama pengguna di SharedPreferences
class UserProvider extends ChangeNotifier {
  static const String _namaKey = 'nama_key';

  String _nama = '';
  bool _siap = false; // true setelah data selesai dibaca dari penyimpanan

  String get nama => _nama;
  bool get siap => _siap;
  bool get adaNama => _nama.isNotEmpty;

  UserProvider() {
    _muatNama();
  }

  Future<void> _muatNama() async {
    final prefs = await SharedPreferences.getInstance();
    _nama = prefs.getString(_namaKey) ?? '';
    _siap = true;
    notifyListeners();
  }

  Future<void> simpanNama(String nama) async {
    _nama = nama.trim();
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_namaKey, _nama);
  }

  Future<void> hapusNama() async {
    _nama = '';
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_namaKey);
  }
}