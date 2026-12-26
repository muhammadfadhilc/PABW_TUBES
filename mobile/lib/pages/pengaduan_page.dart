import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/pengaduan_api.dart';
import '../models/pengaduan.dart';
import '../warna.dart';
import 'pengaduan_form.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> {
  Map? data;
  int index = 0;
  String query = '';
  bool busy = false;
  void err(Object e) {
    if (mounted)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
  }

  Future<void> refresh() async {
    if (!mounted || busy) return;
    setState(() => busy = true);
    final sesi = token;
    try {
      final result = await api('reports');
      if (mounted && token == sesi) setState(() => data = result);
    } catch (e) {
      err(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> edit(String action, [Map item = const {}]) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => Editor(action, item, data?['users'] ?? []),
      ),
    );
    if (result == true) await refresh();
  }

  Future<void> photo(dynamic id) async {
    try {
      final d = await api('photo/$id');
      if (mounted)
        showDialog(
          context: context,
          builder: (_) => Dialog(
            child: InteractiveViewer(
              child: Image.memory(base64Decode(d['photo'])),
            ),
          ),
        );
    } catch (e) {
      err(e);
    }
  }

  Widget angka(int nilai, String label) => Expanded(
    child: Column(
      children: [
        Text(
          '$nilai',
          style: const TextStyle(
            color: gold,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.white)),
      ],
    ),
  );
  Widget report(Map p) => Card(
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 14),
    child: ExpansionTile(
      title: Text(
        "RW-${p['id']}   ${p['category']}",
        style: const TextStyle(fontWeight: FontWeight.bold, color: navy),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          Text(p['address']),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: (p['progress'] as num) / 100,
            color: Colors.teal,
            backgroundColor: const Color(0xffe5edf4),
          ),
          const SizedBox(height: 8),
          Text(
            "${p['status']} · ${p['progress']}% · ${p['supports']} dukungan",
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      childrenPadding: const EdgeInsets.all(16),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("${p['description']}\nPatokan: ${p['landmark']}"),
        TextButton.icon(
          icon: const Icon(Icons.map_outlined),
          label: const Text('Lihat peta'),
          onPressed: () async {
            try {
              await launchUrl(
                Uri.parse(
                  "https://www.openstreetmap.org/?mlat=${p['lat']}&mlon=${p['lng']}",
                ),
                mode: LaunchMode.externalApplication,
              );
            } catch (e) {
              err(e);
            }
          },
        ),
        for (final h in p['history'])
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text("${h['status']} · ${h['note']}"),
            subtitle: Text(h['created_at']),
            trailing: h['proof'].toString() == '1'
                ? IconButton(
                    icon: const Icon(Icons.image_outlined),
                    onPressed: () => photo(h['id']),
                  )
                : null,
          ),
        Wrap(
          spacing: 6,
          children: [
            for (final a in p['actions'])
              FilledButton(onPressed: () => edit(a, p), child: Text(a)),
          ],
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    if (data == null)
      return Scaffold(
        backgroundColor: navy,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 22),
              const Text(
                '↗  RoadWatch',
                style: TextStyle(
                  color: gold,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 42),
              const Text(
                'Laporkan kerusakan.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Pantau perbaikannya.',
                style: TextStyle(
                  color: gold,
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Layanan pengaduan infrastruktur Desa Citeureup',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 28),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset('assets/citeureup.png'),
              ),
              const SizedBox(height: 34),
              FilledButton(
                onPressed: () => edit('Masuk'),
                child: const Text('Masuk'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                  minimumSize: const Size(0, 50),
                ),
                onPressed: () => edit('Daftar'),
                child: const Text('Daftar sebagai warga'),
              ),
              if (busy) const LinearProgressIndicator(color: gold),
            ],
          ),
        ),
      );
    final role = data!['role'];
    final daftar = (data!['reports'] as List)
        .map((p) => Pengaduan.fromJson(p))
        .where((p) => p.cocok('', index == 1 && role == 'warga'))
        .toList();
    final rows = daftar.where((p) => p.cocok(query, false)).toList();
    final selesai = daftar.where((p) => p.data['status'] == 'Selesai').length;
    final aktif = daftar
        .where((p) => !['Selesai', 'Ditolak'].contains(p.data['status']))
        .length;
    final labels = [
      'Pengaduan',
      if (role == 'warga') 'Milik saya',
      if (role == 'super') 'Pengguna',
      'Profil',
    ];
    final tab = labels[index];
    return Scaffold(
      appBar: AppBar(
        title: Text('RoadWatch  /  $tab'),
        actions: [
          IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() {
          index = i;
          query = '';
        }),
        destinations: [
          for (final s in labels)
            NavigationDestination(
              icon: Icon(
                s == 'Profil'
                    ? Icons.person_outline
                    : s == 'Pengguna'
                    ? Icons.group_outlined
                    : s == 'Milik saya'
                    ? Icons.folder_open
                    : Icons.add_road,
              ),
              label: s,
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          key: ValueKey(tab),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          children: [
            if (tab == 'Profil') ...[
              ListTile(title: Text(data!['name']), subtitle: Text(role)),
              OutlinedButton(
                onPressed: () async {
                  try {
                    await api('logout', {});
                  } catch (e) {
                    err(e);
                  }
                  token = '';
                  if (mounted)
                    setState(() {
                      data = null;
                      index = 0;
                    });
                },
                child: const Text('Keluar'),
              ),
            ] else if (tab == 'Pengguna') ...[
              FilledButton(
                onPressed: () => edit('Buat akun'),
                child: const Text('Tambah akun internal'),
              ),
              for (final u in data!['users'])
                ExpansionTile(
                  title: Text(u['name']),
                  subtitle: Text(
                    "${u['role']} · ${u['active'] == 1 ? 'Aktif' : 'Nonaktif'}",
                  ),
                  children: [
                    if (['admin', 'petugas', 'kepala'].contains(u['role']))
                      for (final a in ['Ubah akun', 'Nonaktifkan akun'])
                        TextButton(onPressed: () => edit(a, u), child: Text(a)),
                  ],
                ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: navy,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DESA CITEUREUP',
                      style: TextStyle(
                        color: gold,
                        fontSize: 11,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Halo, ${data!['name']}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        angka(daftar.length, 'Laporan'),
                        angka(aktif, 'Aktif'),
                        angka(selesai, 'Selesai'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (busy) const LinearProgressIndicator(),
              if (role == 'warga')
                FilledButton.icon(
                  onPressed: () => edit('Kirim'),
                  icon: const Icon(Icons.add),
                  label: const Text('Buat pengaduan'),
                ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari lokasi, kategori atau status',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => query = v.toLowerCase()),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text('${rows.length} laporan'),
              ),
              if (rows.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      children: [
                        const Icon(Icons.inbox_outlined, size: 40, color: navy),
                        const SizedBox(height: 10),
                        Text(
                          query.isEmpty
                              ? 'Belum ada laporan'
                              : 'Coba kata kunci lain',
                        ),
                      ],
                    ),
                  ),
                ),
              for (final p in rows) report(p.data),
            ],
          ],
        ),
      ),
    );
  }
}
