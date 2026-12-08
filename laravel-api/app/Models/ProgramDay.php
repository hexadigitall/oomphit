<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class ProgramDay extends Model
{
    protected $fillable = [
        'program_id',
        'client_id',
        'week_number',
        'day_index',
        'focus',
        'estimated_minutes',
    ];

    protected function casts(): array
    {
        return [
            'week_number' => 'integer',
            'day_index' => 'integer',
            'estimated_minutes' => 'integer',
        ];
    }

    public function program(): BelongsTo
    {
        return $this->belongsTo(Program::class);
    }

    public function exercises(): HasMany
    {
        return $this->hasMany(WorkoutExercise::class)->orderBy('position');
    }
}
