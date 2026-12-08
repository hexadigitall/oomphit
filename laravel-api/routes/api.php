<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\BootstrapController;
use App\Http\Controllers\ExerciseController;
use App\Http\Controllers\LocationController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\ProgramController;
use App\Http\Controllers\ProgressController;
use App\Http\Controllers\SessionController;
use App\Http\Controllers\SyncController;
use Illuminate\Support\Facades\Route;

Route::get('/health', fn () => response()->json([
    'status' => 'ok',
    'app' => 'Oomph-it! API',
    'time' => now()->toIso8601String(),
]));

Route::get('/exercises', [ExerciseController::class, 'index']);

Route::post('/auth/register', [AuthController::class, 'register'])->middleware('throttle:10,1');
Route::post('/auth/login', [AuthController::class, 'login'])->middleware('throttle:10,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/auth/me', [AuthController::class, 'me']);
    Route::post('/auth/logout', [AuthController::class, 'logout']);

    Route::get('/bootstrap', [BootstrapController::class, 'show']);
    Route::get('/progress', [ProgressController::class, 'index']);

    Route::put('/profile', [ProfileController::class, 'update']);
    Route::put('/locations', [LocationController::class, 'update']);
    Route::post('/program', [ProgramController::class, 'store']);
    Route::post('/sessions', [SessionController::class, 'store']);
    Route::post('/sync', [SyncController::class, 'store']);
});
