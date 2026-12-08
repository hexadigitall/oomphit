<?php

namespace App\Http\Controllers;

use App\Http\Requests\SyncRequest;
use App\Http\Resources\LocationResource;
use App\Services\UserDataSyncService;
use Illuminate\Http\JsonResponse;
use Illuminate\Validation\ValidationException;

class LocationController extends Controller
{
    public function update(SyncRequest $request, UserDataSyncService $sync): JsonResponse
    {
        $data = $request->validated();

        if (! isset($data['locations']) || ! is_array($data['locations'])) {
            throw ValidationException::withMessages([
                'locations' => 'The locations field is required.',
            ]);
        }

        $sync->syncLocations($request->user(), $data['locations']);

        return response()->json([
            'locations' => LocationResource::collection(
                $request->user()->locations()->get()
            )->resolve($request),
        ]);
    }
}
