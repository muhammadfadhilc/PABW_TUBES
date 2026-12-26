<?php
namespace App\Models;
class RiwayatPengaduan extends \Illuminate\Database\Eloquent\Model
{
    protected $table = 'rw_events';
    public $timestamps = false;
    public function laporan(){ return $this->belongsTo(Pengaduan::class, 'report_id'); }
}
