<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Exercise extends Model
{
    protected $fillable = [
        'slug',
        'name',
        'summary',
        'pattern',
        'family',
        'primary_muscles',
        'secondary_muscles',
        'equipment',
        'level',
        'impact',
        'is_unilateral',
        'steps',
        'cues',
        'mistakes',
        'safety_note',
        'tags',
        'contraindications',
        'content_version',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'primary_muscles' => 'array',
            'secondary_muscles' => 'array',
            'equipment' => 'array',
            'steps' => 'array',
            'cues' => 'array',
            'mistakes' => 'array',
            'tags' => 'array',
            'contraindications' => 'array',
            'is_unilateral' => 'boolean',
            'is_active' => 'boolean',
            'content_version' => 'integer',
        ];
    }
}
