<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;

class DiagController extends Controller
{
    public function diag(): JsonResponse
    {
        return response()->json([
            'status' => 'ok',
        ]);
    }
}
