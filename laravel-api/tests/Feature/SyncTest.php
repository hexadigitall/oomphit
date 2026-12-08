<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class SyncTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_signed_in_user_can_sync_their_plan_and_sessions_idempotently(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $payload = $this->payload();

        $this->postJson('/api/sync', $payload)
            ->assertOk()
            ->assertJsonPath('synced.profile', true)
            ->assertJsonPath('synced.locations', 2)
            ->assertJsonPath('synced.program', true)
            ->assertJsonPath('synced.sessions', 1);

        $this->postJson('/api/sync', $payload)
            ->assertOk()
            ->assertJsonPath('synced.sessions', 1);

        $this->assertDatabaseCount('profiles', 1);
        $this->assertDatabaseCount('locations', 2);
        $this->assertDatabaseCount('programs', 1);
        $this->assertDatabaseCount('program_days', 1);
        $this->assertDatabaseCount('workout_exercises', 2);
        $this->assertDatabaseCount('workout_sessions', 1);
        $this->assertDatabaseCount('set_logs', 3);

        $response = $this->getJson('/api/bootstrap')->assertOk();

        $response->assertJsonPath('profile.goal', 'strength')
            ->assertJsonPath('program.current_week', 1)
            ->assertJsonPath('sessions.0.location_name', 'Downtown Gym')
            ->assertJsonPath('sessions.0.sets.0.reps', 5);
    }

    public function test_invalid_sync_payloads_are_rejected(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->postJson('/api/sync', [
            'profile' => ['goal' => 'become_a_unicorn'],
        ])->assertStatus(422)
            ->assertJsonValidationErrors('profile.goal');
    }

    public function test_timed_finisher_ranges_are_accepted(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $payload = $this->payload();
        $payload['program']['days'][0]['exercises'][0]['rep_min'] = 180;
        $payload['program']['days'][0]['exercises'][0]['rep_max'] = 300;

        $this->postJson('/api/sync', $payload)
            ->assertOk()
            ->assertJsonPath('synced.program', true);

        $this->assertDatabaseHas('workout_exercises', [
            'rep_min' => 180,
            'rep_max' => 300,
        ]);
    }

    public function test_progress_is_computed_from_completed_sessions(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->postJson('/api/sync', $this->payload())->assertOk();

        $this->getJson('/api/progress')
            ->assertOk()
            ->assertJsonPath('totals.sessions', 1)
            ->assertJsonPath('totals.completed_sets', 3)
            ->assertJsonPath('totals.reps', 20)
            ->assertJsonPath('totals.volume_kg', 1000)
            ->assertJsonPath('this_week.sessions', 1);
    }

    private function payload(): array
    {
        return [
            'profile' => [
                'display_name' => 'Test Lifter',
                'goal' => 'strength',
                'experience' => 'intermediate',
                'days_per_week' => 3,
                'session_minutes' => 30,
                'unit_system' => 'kg',
                'limitations' => [],
                'timezone' => 'Europe/London',
            ],
            'locations' => [
                [
                    'client_id' => '11111111-1111-4111-8111-111111111111',
                    'name' => 'Downtown Gym',
                    'type' => 'gym',
                    'equipment' => ['bodyweight', 'barbell', 'dumbbells'],
                    'is_active' => true,
                ],
                [
                    'client_id' => '22222222-2222-4222-8222-222222222222',
                    'name' => 'Hotel Room',
                    'type' => 'travel',
                    'equipment' => ['bodyweight', 'resistance_band', 'chair'],
                    'is_active' => true,
                ],
            ],
            'program' => [
                'client_id' => '33333333-3333-4333-8333-333333333333',
                'goal' => 'strength',
                'level' => 'intermediate',
                'days_per_week' => 3,
                'session_minutes' => 30,
                'current_week' => 1,
                'total_weeks' => 4,
                'started_on' => now()->toDateString(),
                'status' => 'active',
                'days' => [
                    [
                        'client_id' => '44444444-4444-4444-8444-444444444444',
                        'week_number' => 1,
                        'day_index' => 0,
                        'focus' => 'Full Body A',
                        'estimated_minutes' => 30,
                        'exercises' => [
                            [
                                'exercise_slug' => 'back-squat',
                                'position' => 0,
                                'block' => 'main',
                                'sets' => 3,
                                'rep_min' => 5,
                                'rep_max' => 5,
                                'rest_seconds' => 120,
                            ],
                            [
                                'exercise_slug' => 'barbell-bench-press',
                                'position' => 1,
                                'block' => 'main',
                                'sets' => 3,
                                'rep_min' => 5,
                                'rep_max' => 8,
                                'rest_seconds' => 120,
                            ],
                        ],
                    ],
                ],
            ],
            'sessions' => [
                [
                    'client_id' => '55555555-5555-4555-8555-555555555555',
                    'program_client_id' => '33333333-3333-4333-8333-333333333333',
                    'day_client_id' => '44444444-4444-4444-8444-444444444444',
                    'location_client_id' => '11111111-1111-4111-8111-111111111111',
                    'location_name' => 'Downtown Gym',
                    'started_at' => now()->subMinutes(40)->toIso8601String(),
                    'completed_at' => now()->subMinutes(5)->toIso8601String(),
                    'duration_seconds' => 2100,
                    'perceived_effort' => 8,
                    'sets' => [
                        [
                            'exercise_slug' => 'back-squat',
                            'set_number' => 1,
                            'weight_kg' => 60,
                            'reps' => 5,
                            'rpe' => 7,
                        ],
                        [
                            'exercise_slug' => 'back-squat',
                            'set_number' => 2,
                            'weight_kg' => 60,
                            'reps' => 5,
                            'rpe' => 8,
                        ],
                        [
                            'exercise_slug' => 'barbell-bench-press',
                            'set_number' => 1,
                            'weight_kg' => 40,
                            'reps' => 10,
                            'rpe' => 7,
                        ],
                    ],
                ],
            ],
        ];
    }
}
