<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProgramResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'client_id' => $this->client_id,
            'goal' => $this->goal,
            'level' => $this->level,
            'days_per_week' => $this->days_per_week,
            'session_minutes' => $this->session_minutes,
            'current_week' => $this->current_week,
            'total_weeks' => $this->total_weeks,
            'started_on' => $this->started_on?->toDateString(),
            'status' => $this->status,
            'meta' => $this->meta,
            'days' => ProgramDayResource::collection($this->whenLoaded('days')),
        ];
    }
}
