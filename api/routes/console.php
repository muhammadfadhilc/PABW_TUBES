<?php
use Illuminate\Support\Facades\{Artisan,DB,Hash};
Artisan::command('rw:admin',function(){
 $email=strtolower(trim($this->ask('Email Super Admin')));
 $pw=$this->secret('Password minimal 10 karakter');
 if(!filter_var($email,FILTER_VALIDATE_EMAIL)||strlen($pw)<10)return 1;
 DB::table('rw_users')->insert(['name'=>'Super Admin','email'=>$email,'role'=>'super','password'=>Hash::make($pw)]);
 $this->info('Akun dibuat.');
});
