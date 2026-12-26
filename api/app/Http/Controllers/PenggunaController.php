<?php
namespace App\Http\Controllers;
use App\Models\{User,Pengaduan,RiwayatPengaduan,Dukungan};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\{DB,Hash};

class PenggunaController extends RoadWatchController
{
    public function simpan(Request $r){
     return DB::transaction(function()use($r){
      abort_unless($this->identity($r,true)->role==='super',403);
      $id=$r->validate(['id'=>'nullable|integer|min:1'])['id']??null;
      if(!$id){
       $role=$r->validate(['role'=>'required|in:admin,petugas,kepala'])['role'];
       User::query()->insert($this->account($r)+['role'=>$role]);
      }else{
       $q=User::query()->where('id',$id)->whereIn('role',['admin','petugas','kepala']);
       abort_unless((clone $q)->lockForUpdate()->first(),404);
       if($r->boolean('disable')){
        abort_if(Pengaduan::query()->where('worker',$id)->where('status','!=','Selesai')->exists(),409,'Masih ada tugas aktif.');
        $q->update(['active'=>0]); User::findOrFail($id)->tokens()->delete();
       }else $q->update($this->account($r,$id));
      }
      return ['ok'=>true];
     });
    }
}
