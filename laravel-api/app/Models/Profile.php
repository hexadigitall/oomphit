<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Profile extends Model
{
    protected $fillable = [
        'user_id',
        'display_name',
        'goal',
        'experience',
        'days_per_week',
        'session_minutes',
        'unit_system',
        'limitations',
        'onboarding_completed_at',
        'timezone',
        'subscription_tier',
        'trial_ends_at',
    ];

    protected function casts(): array
    {
        return [
            'limitations' => 'array',
            'onboarding_completed_at' => 'datetime',
            'trial_ends_at' => 'datetime',
            'days_per_week' => 'integer',
            'session_minutes' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
