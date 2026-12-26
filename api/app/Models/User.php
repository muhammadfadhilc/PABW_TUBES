<?php
namespace App\Models;
class User extends \Illuminate\Foundation\Auth\User
{
    protected $table = 'rw_users';
    public $timestamps = false;
    use \Laravel\Sanctum\HasApiTokens;
    protected $hidden = ['password'];
    public function pengaduans(){ return $this->hasMany(Pengaduan::class, 'owner'); }
}
