<?php

use App\Http\Controllers\DiagController;
use Illuminate\Support\Facades\Route;

Route::get('/diag', [DiagController::class, 'diag']);
