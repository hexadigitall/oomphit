<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class WorkoutSessionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'client_id' => $this->client_id,
            'program_client_id' => $this->whenLoaded('program', fn () => $this->program?->client_id),
            'day_client_id' => $this->whenLoaded('day', fn () => $this->day?->client_id),
            'location_client_id' => $this->whenLoaded('location', fn () => $this->location?->client_id),
            'location_name' => $this->location_name,
            'started_at' => $this->started_at?->toIso8601String(),
            'completed_at' => $this->completed_at?->toIso8601String(),
            'duration_seconds' => $this->duration_seconds,
            'perceived_effort' => $this->perceived_effort,
            'notes' => $this->notes,
            'sets' => SetLogResource::collection($this->whenLoaded('sets')),
        ];
    }
}
