<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class LocationResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'client_id' => $this->client_id,
            'name' => $this->name,
            'type' => $this->type,
            'equipment' => $this->equipment ?? [],
            'is_active' => $this->is_active,
        ];
    }
}
