<?php
use App\Http\Controllers\{AuthController,PengaduanController,PenggunaController};
use Illuminate\Support\Facades\Route;

Route::post('register',[AuthController::class,'register'])->middleware('throttle:8,1');
Route::post('login',[AuthController::class,'login'])->middleware('throttle:10,1');
Route::middleware('auth:sanctum')->group(function(){
    Route::post('logout',[AuthController::class,'logout']);
    Route::post('users',[PenggunaController::class,'simpan']);
    Route::get('reports',[PengaduanController::class,'index']);
    Route::get('photo/{id}',[PengaduanController::class,'foto'])->whereNumber('id');
    Route::post('reports',[PengaduanController::class,'store']);
    Route::patch('reports/{id}',[PengaduanController::class,'update'])->whereNumber('id');
    Route::delete('reports/{id}',[PengaduanController::class,'destroy'])->whereNumber('id');
});
