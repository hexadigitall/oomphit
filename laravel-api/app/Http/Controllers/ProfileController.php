<?php

namespace App\Http\Controllers;

use App\Http\Requests\SyncRequest;
use App\Http\Resources\ProfileResource;
use App\Services\UserDataSyncService;
use Illuminate\Http\JsonResponse;
use Illuminate\Validation\ValidationException;

class ProfileController extends Controller
{
    public function update(SyncRequest $request, UserDataSyncService $sync): JsonResponse
    {
        $data = $request->validated();

        if (! isset($data['profile']) || ! is_array($data['profile'])) {
            throw ValidationException::withMessages([
                'profile' => 'The profile field is required.',
            ]);
        }

        $sync->syncProfile($request->user(), $data['profile']);

        return response()->json([
            'profile' => new ProfileResource($request->user()->profile()->firstOrFail()),
        ]);
    }
}
