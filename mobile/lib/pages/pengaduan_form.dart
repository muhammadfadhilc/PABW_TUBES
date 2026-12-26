import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/pengaduan_api.dart';

class Editor extends StatefulWidget {
  final String action;
  final Map item;
  final List users;
  const Editor(this.action, this.item, this.users, {super.key});
  @override
  State<Editor> createState() => _Editor();
}

class _Editor extends State<Editor> {
  final key = GlobalKey<FormState>();
  final values = <String, dynamic>{};
  bool busy = false;
  String get a => widget.action;
  Map get p => widget.item;
  Widget field(String k, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          initialValue: p[k]?.toString(),
          obscureText: k == 'password',
          decoration: InputDecoration(labelText: label),
          validator: (v) =>
              v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
          onSaved: (v) => values[k] = k == 'password' ? v : v!.trim(),
        ),
      );
  Widget select(String k, String label, Map options) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: p[k]?.toString(),
          onChanged: (v) => values[k] = v,
          decoration: InputDecoration(labelText: label),
          items: [
            for (final e in options.entries)
              DropdownMenuItem(value: e.key.toString(), child: Text(e.value)),
          ],
          validator: (v) => v == null ? 'Pilih salah satu' : null,
          onSaved: (v) => values[k] = v,
        ),
      );
  void error(Object e) {
    if (mounted)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
  }

  Future<void> pick() async {
    try {
      final f = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1800,
        imageQuality: 85,
      );
      if (f == null) return;
      if (await f.length() > 5242880) throw Exception('Foto melebihi 5 MB');
      final bytes = await f.readAsBytes();
      if (mounted) setState(() => values['photo'] = base64Encode(bytes));
    } catch (e) {
      error(e);
    }
  }

  Future<void> save() async {
    if (!key.currentState!.validate()) return;
    key.currentState!.save();
    setState(() => busy = true);
    try {
      if (a == 'Masuk' || a == 'Daftar') {
        if (a == 'Daftar') await api('register', values);
        token = (await api('login', values))['token'];
      } else if (a.endsWith('akun')) {
        await api('users', {
          ...values,
          'id': p['id'],
          'disable': a == 'Nonaktifkan akun',
        });
      } else {
        await api('reports', {
          ...values,
          'action': a,
          'id': p['id'],
          'version': p['version'],
        });
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      error(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(a)),
        body: Form(
          key: key,
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              if (['Masuk', 'Daftar', 'Buat akun', 'Ubah akun']
                  .contains(a)) ...[
                if (a != 'Masuk') field('name', 'Nama lengkap'),
                field('email', 'Email'),
                if (a != 'Ubah akun')
                  field('password', 'Kata sandi minimal 10 karakter'),
                if (a == 'Buat akun')
                  select('role', 'Peran', {
                    'admin': 'Administrator Desa',
                    'petugas': 'Petugas Lapangan',
                    'kepala': 'Kepala Desa',
                  }),
              ] else if (['Kirim', 'Ubah'].contains(a)) ...[
                select('category', 'Kategori', {
                  for (final s in [
                    'Kerusakan jalan',
                    'Gangguan drainase tepi jalan',
                    'Kerusakan trotoar',
                  ])
                    s: s,
                }),
                field('description', 'Uraian minimal 10 karakter'),
                field('address', 'Alamat'),
                field('landmark', 'Patokan'),
                field('lat', 'Lintang, contoh -6.98'),
                field('lng', 'Bujur, contoh 107.62'),
              ] else if (['Hapus', 'Dukung', 'Nonaktifkan akun'].contains(a))
                Text("Konfirmasi $a untuk ${p['name'] ?? p['id']}?")
              else ...[
                if (a == 'Catat penugasan')
                  select('worker', 'Petugas aktif', {
                    for (final u in widget.users)
                      if (u['role'] == 'petugas' && u['active'] == 1)
                        u['id']: u['name'],
                  }),
                if (a == 'Perbarui progres')
                  field('progress', 'Persentase 1–100'),
                field(
                  'note',
                  a == 'Prioritaskan'
                      ? 'Prioritas dan alasan'
                      : a.startsWith('Catat')
                          ? 'Referensi dan konfirmasi dinas'
                          : 'Catatan atau alasan',
                ),
              ],
              if (['Kirim', 'Ubah', 'Perbarui progres'].contains(a))
                OutlinedButton(
                  onPressed: pick,
                  child: Text(
                    values.containsKey('photo')
                        ? 'Foto terpilih, ganti'
                        : 'Pilih foto JPEG / PNG',
                  ),
                ),
              FilledButton(
                onPressed: busy ? null : save,
                child: Text(busy ? 'Memproses…' : a),
              ),
            ],
          ),
        ),
      );
}
