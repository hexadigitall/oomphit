<?php

namespace App\Http\Controllers;

use App\Http\Requests\SyncRequest;
use App\Services\UserDataSyncService;
use Illuminate\Http\JsonResponse;
use Illuminate\Validation\ValidationException;

class SessionController extends Controller
{
    public function store(SyncRequest $request, UserDataSyncService $sync): JsonResponse
    {
        $data = $request->validated();

        if (! isset($data['sessions']) || ! is_array($data['sessions'])) {
            throw ValidationException::withMessages([
                'sessions' => 'The sessions field is required.',
            ]);
        }

        $count = $sync->syncSessions($request->user(), $data['sessions']);

        return response()->json([
            'synced' => $count,
            'server_time' => now()->toIso8601String(),
        ], 201);
    }
}
