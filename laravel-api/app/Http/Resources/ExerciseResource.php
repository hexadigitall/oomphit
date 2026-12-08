<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ExerciseResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'slug' => $this->slug,
            'name' => $this->name,
            'summary' => $this->summary,
            'pattern' => $this->pattern,
            'family' => $this->family,
            'primary_muscles' => $this->primary_muscles ?? [],
            'secondary_muscles' => $this->secondary_muscles ?? [],
            'equipment' => $this->equipment ?? [],
            'level' => $this->level,
            'impact' => $this->impact,
            'is_unilateral' => $this->is_unilateral,
            'steps' => $this->steps ?? [],
            'cues' => $this->cues ?? [],
            'mistakes' => $this->mistakes ?? [],
            'safety_note' => $this->safety_note,
            'tags' => $this->tags ?? [],
            'contraindications' => $this->contraindications ?? [],
            'content_version' => $this->content_version,
        ];
    }
}
