<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Program extends Model
{
    protected $fillable = [
        'user_id',
        'client_id',
        'goal',
        'level',
        'days_per_week',
        'session_minutes',
        'current_week',
        'total_weeks',
        'started_on',
        'status',
        'meta',
    ];

    protected function casts(): array
    {
        return [
            'meta' => 'array',
            'started_on' => 'date',
            'days_per_week' => 'integer',
            'session_minutes' => 'integer',
            'current_week' => 'integer',
            'total_weeks' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function days(): HasMany
    {
        return $this->hasMany(ProgramDay::class)->orderBy('week_number')->orderBy('day_index');
    }

    public function sessions(): HasMany
    {
        return $this->hasMany(WorkoutSession::class);
    }
}
