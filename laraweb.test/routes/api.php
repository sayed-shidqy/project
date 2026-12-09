<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DosenController; 
use App\Http\Controllers\Api\MahasiswaController;
use Illuminate\Http\Request; // <-- Import Request jika menggunakan closure
use Illuminate\Support\Facades\Route;

// Route Public
Route::post('/login', [AuthController::class, 'login']);

// Route Protected (Harus menyertakan Token JWT)
Route::group(['middleware' => 'auth:api'], function () {
    // 1. TAMBAHAN ENDPOINT INI UNTUK MODUL 5
    Route::get('/user', function (Request $request) {
        return response()->json($request->user());
    });

    Route::get('/refresh-token', [AuthController::class, 'refresh_token']);
    Route::post('/logout', [AuthController::class, 'logout']);
    
    // Resource Route API
    Route::apiResource('/mahasiswa', MahasiswaController::class, ['except' => ['create', 'edit']]);
    Route::apiResource('/dosen', DosenController::class, ['except' => ['create', 'edit']]);
});