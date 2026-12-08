<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class WorkoutExercise extends Model
{
    protected $fillable = [
        'program_day_id',
        'position',
        'exercise_slug',
        'block',
        'sets',
        'rep_min',
        'rep_max',
        'rest_seconds',
        'rpe',
        'notes',
        'substituted_for',
    ];

    protected function casts(): array
    {
        return [
            'position' => 'integer',
            'sets' => 'integer',
            'rep_min' => 'integer',
            'rep_max' => 'integer',
            'rest_seconds' => 'integer',
            'rpe' => 'integer',
        ];
    }

    public function day(): BelongsTo
    {
        return $this->belongsTo(ProgramDay::class, 'program_day_id');
    }
}
