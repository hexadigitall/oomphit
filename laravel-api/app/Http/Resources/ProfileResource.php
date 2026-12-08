<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProfileResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'display_name' => $this->display_name,
            'goal' => $this->goal,
            'experience' => $this->experience,
            'days_per_week' => $this->days_per_week,
            'session_minutes' => $this->session_minutes,
            'unit_system' => $this->unit_system,
            'limitations' => $this->limitations ?? [],
            'onboarding_completed_at' => $this->onboarding_completed_at?->toIso8601String(),
            'timezone' => $this->timezone,
            'subscription_tier' => $this->subscription_tier,
            'trial_ends_at' => $this->trial_ends_at?->toIso8601String(),
        ];
    }
}
