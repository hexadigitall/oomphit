<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SetLog extends Model
{
    protected $fillable = [
        'workout_session_id',
        'exercise_slug',
        'substituted_for',
        'set_number',
        'weight_kg',
        'reps',
        'seconds',
        'rpe',
        'is_warmup',
        'completed',
    ];

    protected function casts(): array
    {
        return [
            'set_number' => 'integer',
            'weight_kg' => 'decimal:2',
            'reps' => 'integer',
            'seconds' => 'integer',
            'rpe' => 'integer',
            'is_warmup' => 'boolean',
            'completed' => 'boolean',
        ];
    }

    public function session(): BelongsTo
    {
        return $this->belongsTo(WorkoutSession::class, 'workout_session_id');
    }
}
