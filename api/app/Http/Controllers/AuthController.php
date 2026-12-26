<?php
namespace App\Http\Controllers;
use App\Models\{User,Pengaduan,RiwayatPengaduan,Dukungan};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\{DB,Hash};

class AuthController extends RoadWatchController
{
    public function register(Request $r){
     User::query()->insert($this->account($r)+['role'=>'warga']); return ['ok'=>true];
    }
    public function login(Request $r){
     $r->validate(['email'=>'required|email','password'=>'required|string']);
     $u=User::query()->where('email',strtolower($r->email))->where('active',1)->first();
     abort_unless($u && Hash::check($r->password,$u->password),401,'Email atau kata sandi salah, atau akun nonaktif.');
     return ['token'=>$u->createToken('roadwatch',['*'],now()->addHours(12))->plainTextToken];
    }
    public function logout(Request $r){
     $r->user()->currentAccessToken()->delete();
     return ['ok'=>true];
    }
}
