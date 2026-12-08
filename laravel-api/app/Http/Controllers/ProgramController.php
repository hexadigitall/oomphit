<?php

namespace App\Http\Controllers;

use App\Http\Requests\SyncRequest;
use App\Http\Resources\ProgramResource;
use App\Services\UserDataSyncService;
use Illuminate\Http\JsonResponse;
use Illuminate\Validation\ValidationException;

class ProgramController extends Controller
{
    public function store(SyncRequest $request, UserDataSyncService $sync): JsonResponse
    {
        $data = $request->validated();

        if (! isset($data['program']) || ! is_array($data['program'])) {
            throw ValidationException::withMessages([
                'program' => 'The program field is required.',
            ]);
        }

        $program = $sync->syncProgram($request->user(), $data['program']);
        $program->load('days.exercises');

        return response()->json([
            'program' => (new ProgramResource($program))->resolve($request),
        ], 201);
    }
}
