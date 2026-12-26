class Pengaduan {
  final Map data;
  Pengaduan.fromJson(this.data);
  bool cocok(String cari, bool milikSaya) {
    if (milikSaya && data['mine'] != true) return false;
    return [
      'address',
      'category',
      'status',
      'id',
    ].any((key) => data[key].toString().toLowerCase().contains(cari));
  }
}
