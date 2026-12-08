<?php

namespace Tests\Feature;

use Database\Seeders\ExerciseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CatalogTest extends TestCase
{
    use RefreshDatabase;

    public function test_the_exercise_catalog_is_public_and_complete(): void
    {
        $this->seed(ExerciseSeeder::class);

        $response = $this->getJson('/api/exercises');

        $response->assertOk()
            ->assertJsonStructure([
                'version',
                'count',
                'exercises' => [
                    '*' => [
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
                        'steps',
                        'cues',
                        'mistakes',
                        'safety_note',
                        'tags',
                        'contraindications',
                    ],
                ],
            ]);

        $this->assertSame(91, $response->json('count'));
        $this->assertSame(91, count($response->json('exercises')));
    }
}
