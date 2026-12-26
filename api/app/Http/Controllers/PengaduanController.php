<?php
namespace App\Http\Controllers;
use App\Models\{User,Pengaduan,RiwayatPengaduan,Dukungan};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\{DB,Hash};

class PengaduanController extends RoadWatchController
{
    private function actions($u,$p){
     $s=$p->status;
     if($u->role==='warga'){
      if($p->owner==$u->id)return $s==='Diajukan'?['Ubah','Hapus']:[];
      return !in_array($s,['Diajukan','Ditolak','Selesai'])&&!Dukungan::query()->where(['user_id'=>$u->id,'report_id'=>$p->id])->exists()?['Dukung']:[];
     }
     if($u->role==='petugas' && $p->worker==$u->id && in_array($s,['Ditugaskan','Dalam Penanganan']))return ['Perbarui progres'];
     if(!in_array($u->role,['admin','super']))return [];
     return match($s){
      'Diajukan'=>['Verifikasi','Tolak'],'Diverifikasi'=>['Prioritaskan'],'Diprioritaskan'=>['Catat penerusan'],'Diteruskan'=>['Catat penugasan'],default=>[]
     };
    }
    public function index(Request $r){
     $u=$this->identity($r); $q=Pengaduan::query()->latest('id');
     if($u->role==='petugas')$q->where('worker',$u->id);
     if($u->role==='warga')$q->where(fn($b)=>$b->where('owner',$u->id)->orWhereNotIn('status',['Diajukan','Ditolak']));
     $rows=$q->get();
     foreach($rows as $p){
      $p->actions=$this->actions($u,$p); $p->mine=$u->id==$p->owner;
      $p->supports=$p->dukungan()->count();
      $p->history=($u->role==='warga'&&!$p->mine)?[]:$p->riwayat()->orderBy('id')->get(['id','status','note','created_at',DB::raw('case when photo is null then 0 else 1 end as proof')]);
      unset($p->owner,$p->worker);
     }
     $users=match($u->role){
      'super'=>User::query()->orderBy('name')->get(['name','email','role','id','active']),
      'admin'=>User::query()->where(['role'=>'petugas','active'=>1])->get(['name','role','id','active']),default=>[]
     };
     return ['name'=>$u->name,'role'=>$u->role,'users'=>$users,'reports'=>$rows];
    }
    public function foto(Request $r,$id){
     $u=$this->identity($r);$e=RiwayatPengaduan::query()->find($id);abort_unless($e && $e->photo,404);
     $p=Pengaduan::query()->find($e->report_id);
     abort_if(($u->role==='warga'&&$p->owner!=$u->id)||($u->role==='petugas'&&$p->worker!=$u->id),403);
     return ['photo'=>$e->photo];
    }
    public function store(Request $r){
     $r->merge(['action'=>'Kirim','id'=>null]);
     return $this->simpan($r);
    }
    public function update(Request $r,$id){
     $r->merge(['id'=>$id]);
     abort_if(in_array($r->input('action'),['Kirim','Hapus'],true),422);
     return $this->simpan($r);
    }
    public function destroy(Request $r,$id){
     $r->merge(['action'=>'Hapus','id'=>$id]);
     return $this->simpan($r);
    }
    private function simpan(Request $r){
     return DB::transaction(function()use($r){
      $u=$this->identity($r,true); $a=$r->input('action');$id=$r->input('id');$note='';$data=['updated_at'=>now()];
      if($a==='Kirim'){
       abort_unless($u->role==='warga',403);
       $data+=['owner'=>$u->id,'status'=>'Diajukan','created_at'=>now()];
      }else{
       $r->validate(['id'=>'required|integer','version'=>'required|integer','action'=>'required|string']);
       $p=Pengaduan::query()->lockForUpdate()->find($id);abort_unless($p,404);
       abort_if($p->version!=$r->input('version'),409,'Muat ulang laporan.');
       abort_unless(in_array($a,$this->actions($u,$p),true),403,'Tindakan tidak diizinkan.');
       if($a==='Hapus'){$p->delete();return ['ok'=>true];}
       if($a==='Dukung'){Dukungan::query()->insert(['user_id'=>$u->id,'report_id'=>$id]);return ['ok'=>true];}
       $data+=['version'=>$p->version+1,'status'=>$p->status];
      }
      if(in_array($a,['Kirim','Ubah'],true)){
       $data+=$r->validate(['category'=>'required|in:Kerusakan jalan,Gangguan drainase tepi jalan,Kerusakan trotoar','description'=>'required|string|min:10|max:1500','address'=>'required|string|max:220','landmark'=>'required|string|max:220','lat'=>'required|numeric|between:-90,90','lng'=>'required|numeric|between:-180,180']);
       $note=$a==='Kirim'?'Pengaduan masuk':'Warga mengubah pengaduan';
      }else{
       $note=$r->validate(['note'=>'required|string|max:500'])['note'];
       $data['status']=match($a){
        'Verifikasi'=>'Diverifikasi','Tolak'=>'Ditolak','Prioritaskan'=>'Diprioritaskan','Catat penerusan'=>'Diteruskan','Catat penugasan'=>'Ditugaskan','Perbarui progres'=>'Dalam Penanganan'
       };
       if($a==='Catat penugasan'){
        $worker=User::query()->where(['active'=>1,'role'=>'petugas'])->lockForUpdate()->find($r->validate(['worker'=>'required|integer'])['worker']);
        abort_unless($worker,422,'Pilih petugas aktif.'); $data['worker']=$worker->id;$note=$worker->name.' — '.$note;
       }
       if($a==='Perbarui progres'){
        $v=(int)$r->validate(['progress'=>'required|integer|between:1,100'])['progress'];
        abort_if($v<=$p->progress,422,'Persentase harus meningkat.');
        $data['progress']=$v;if($v===100)$data['status']='Selesai';$note=$v.'% '.$note;
       }
      }
      $photo=null;
      if(in_array($a,['Kirim','Perbarui progres'])||$r->filled('photo')){
       $str=$r->validate(['photo'=>'required|string|max:6990508'])['photo'];
       $bin=base64_decode($str,true);$info=$bin?@getimagesizefromstring($bin):false;
       abort_unless($info && in_array($info[2],[IMAGETYPE_JPEG,IMAGETYPE_PNG]) && strlen($bin)<=5242880,422,'Foto harus JPEG atau PNG maksimal 5 MB.');
       $photo=$str;
      }
      if($a==='Kirim')$id=Pengaduan::query()->insertGetId($data);else Pengaduan::query()->where('id',$id)->update($data);
      RiwayatPengaduan::query()->insert(['actor'=>$u->id,'report_id'=>$id,'note'=>$note,'status'=>$data['status'],'created_at'=>now(),'photo'=>$photo]);
      return ['id'=>$id];
     });
    }
}
