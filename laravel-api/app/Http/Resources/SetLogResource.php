<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class SetLogResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'exercise_slug' => $this->exercise_slug,
            'substituted_for' => $this->substituted_for,
            'set_number' => $this->set_number,
            'weight_kg' => $this->weight_kg !== null ? (float) $this->weight_kg : null,
            'reps' => $this->reps,
            'seconds' => $this->seconds,
            'rpe' => $this->rpe,
            'is_warmup' => $this->is_warmup,
            'completed' => $this->completed,
        ];
    }
}
