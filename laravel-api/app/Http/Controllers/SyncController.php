<?php

namespace App\Http\Controllers;

use App\Http\Requests\SyncRequest;
use App\Services\UserDataSyncService;
use Illuminate\Http\JsonResponse;

class SyncController extends Controller
{
    public function store(SyncRequest $request, UserDataSyncService $sync): JsonResponse
    {
        $result = $sync->syncAll($request->user(), $request->validated());

        return response()->json([
            'synced' => $result,
            'server_time' => now()->toIso8601String(),
        ]);
    }
}
