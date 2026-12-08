<?php

namespace App\Http\Controllers;

use App\Http\Resources\LocationResource;
use App\Http\Resources\ProfileResource;
use App\Http\Resources\ProgramResource;
use App\Http\Resources\WorkoutSessionResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class BootstrapController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        $user = $request->user()->loadMissing(['profile', 'locations']);

        $program = $user->programs()
            ->where('status', 'active')
            ->latest('updated_at')
            ->with('days.exercises')
            ->first();

        $sessions = $user->sessions()
            ->with(['sets', 'program', 'day', 'location'])
            ->latest('started_at')
            ->limit(50)
            ->get();

        return response()->json([
            'user' => [
                'name' => $user->name,
                'email' => $user->email,
            ],
            'profile' => $user->profile
                ? (new ProfileResource($user->profile))->resolve($request)
                : null,
            'locations' => LocationResource::collection($user->locations)->resolve($request),
            'program' => $program
                ? (new ProgramResource($program))->resolve($request)
                : null,
            'sessions' => WorkoutSessionResource::collection($sessions)->resolve($request),
            'server_time' => now()->toIso8601String(),
        ]);
    }
}
