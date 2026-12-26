<?php
namespace App\Http\Controllers;
use App\Models\{User,Pengaduan,RiwayatPengaduan,Dukungan};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\{DB,Hash};

class RoadWatchController extends Controller
{
    protected function identity(Request $r, $lock=false){
     $query=User::query()->whereKey($r->user()->id)->where('active',1);
     $user=($lock?$query->lockForUpdate():$query)->first();
     abort_unless($user,401);
     return $user;
    }
    protected function account(Request $r,$id=null){
     $r->merge(['email'=>strtolower((string)$r->email)]);
     $data=$r->validate(['name'=>'required|string|max:100','email'=>['required','email','max:160',\Illuminate\Validation\Rule::unique('rw_users')->ignore($id)]]);
     if(!$id)$data['password']=Hash::make($r->validate(['password'=>'required|string|min:10|max:72'])['password']);
     return $data;
    }
}
