<?php
namespace App\Models;
class Pengaduan extends \Illuminate\Database\Eloquent\Model
{
    protected $table = 'rw_reports';
    public $timestamps = false;
    public function pelapor(){ return $this->belongsTo(User::class, 'owner'); }
    public function petugas(){ return $this->belongsTo(User::class, 'worker'); }
    public function riwayat(){ return $this->hasMany(RiwayatPengaduan::class, 'report_id'); }
    public function dukungan(){ return $this->hasMany(Dukungan::class, 'report_id'); }
}
