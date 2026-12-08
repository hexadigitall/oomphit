<?php

namespace App\Http\Controllers;

use App\Http\Resources\ExerciseResource;
use App\Models\Exercise;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ExerciseController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $exercises = Exercise::query()
            ->where('is_active', true)
            ->orderBy('name')
            ->get();

        return response()->json([
            'version' => (int) $exercises->max('content_version') ?: 1,
            'count' => $exercises->count(),
            'exercises' => ExerciseResource::collection($exercises)->resolve($request),
        ]);
    }
}
