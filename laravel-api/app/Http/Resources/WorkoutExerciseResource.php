<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class WorkoutExerciseResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'exercise_slug' => $this->exercise_slug,
            'position' => $this->position,
            'block' => $this->block,
            'sets' => $this->sets,
            'rep_min' => $this->rep_min,
            'rep_max' => $this->rep_max,
            'rest_seconds' => $this->rest_seconds,
            'rpe' => $this->rpe,
            'notes' => $this->notes,
            'substituted_for' => $this->substituted_for,
        ];
    }
}
