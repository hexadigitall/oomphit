<?php

namespace Database\Seeders;

use App\Models\Exercise;
use Illuminate\Database\Seeder;

class ExerciseSeeder extends Seeder
{
    public function run(): void
    {
        $path = database_path('data/exercises.json');
        $data = json_decode(file_get_contents($path), true, flags: JSON_THROW_ON_ERROR);
        $version = (int) ($data['version'] ?? 1);
        $now = now();
        $rows = [];
        $slugs = [];

        foreach ($data['exercises'] as $exercise) {
            $slugs[] = $exercise['slug'];

            $rows[] = [
                'slug' => $exercise['slug'],
                'name' => $exercise['name'],
                'summary' => $exercise['summary'],
                'pattern' => $exercise['pattern'],
                'family' => $exercise['family'],
                'primary_muscles' => json_encode($exercise['primary_muscles']),
                'secondary_muscles' => json_encode($exercise['secondary_muscles']),
                'equipment' => json_encode($exercise['equipment']),
                'level' => $exercise['level'],
                'impact' => $exercise['impact'],
                'is_unilateral' => $exercise['is_unilateral'] ?? false,
                'steps' => json_encode($exercise['steps']),
                'cues' => json_encode($exercise['cues']),
                'mistakes' => json_encode($exercise['mistakes']),
                'safety_note' => $exercise['safety_note'],
                'tags' => json_encode($exercise['tags']),
                'contraindications' => json_encode($exercise['contraindications']),
                'content_version' => $version,
                'is_active' => true,
                'created_at' => $now,
                'updated_at' => $now,
            ];
        }

        Exercise::upsert(
            $rows,
            ['slug'],
            [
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
                'updated_at',
            ]
        );

        Exercise::query()
            ->whereNotIn('slug', $slugs)
            ->update(['is_active' => false]);
    }
}
