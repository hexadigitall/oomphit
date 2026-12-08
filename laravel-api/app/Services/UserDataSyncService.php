<?php

namespace App\Services;

use App\Models\Location;
use App\Models\Program;
use App\Models\ProgramDay;
use App\Models\User;
use App\Models\WorkoutSession;
use Illuminate\Support\Facades\DB;

class UserDataSyncService
{
    public function syncAll(User $user, array $payload): array
    {
        return DB::transaction(function () use ($user, $payload) {
            $result = [
                'profile' => false,
                'locations' => 0,
                'program' => false,
                'sessions' => 0,
            ];

            if (isset($payload['profile']) && is_array($payload['profile'])) {
                $this->syncProfile($user, $payload['profile']);
                $result['profile'] = true;
            }

            if (isset($payload['locations']) && is_array($payload['locations'])) {
                $result['locations'] = $this->syncLocations($user, $payload['locations']);
            }

            if (isset($payload['program']) && is_array($payload['program'])) {
                $this->syncProgram($user, $payload['program']);
                $result['program'] = true;
            }

            if (isset($payload['sessions']) && is_array($payload['sessions'])) {
                $result['sessions'] = $this->syncSessions($user, $payload['sessions']);
            }

            return $result;
        });
    }

    public function syncProfile(User $user, array $data): void
    {
        $profile = $user->profile()->firstOrCreate([], [
            'display_name' => $user->name,
        ]);

        $allowed = [
            'display_name',
            'goal',
            'experience',
            'days_per_week',
            'session_minutes',
            'unit_system',
            'limitations',
            'onboarding_completed_at',
            'timezone',
        ];

        $profile->fill(array_intersect_key($data, array_flip($allowed)))->save();
    }

    public function syncLocations(User $user, array $locations): int
    {
        $kept = [];

        foreach ($locations as $location) {
            $clientId = $location['client_id'];
            $kept[] = $clientId;

            $user->locations()->updateOrCreate(
                ['client_id' => $clientId],
                [
                    'name' => $location['name'],
                    'type' => $location['type'],
                    'equipment' => array_values(array_unique($location['equipment'] ?? [])),
                    'is_active' => $location['is_active'] ?? true,
                ]
            );
        }

        $user->locations()->whereNotIn('client_id', $kept)->delete();

        return count($kept);
    }

    public function syncProgram(User $user, array $data): Program
    {
        $program = $user->programs()->updateOrCreate(
            ['client_id' => $data['client_id']],
            [
                'goal' => $data['goal'],
                'level' => $data['level'],
                'days_per_week' => $data['days_per_week'],
                'session_minutes' => $data['session_minutes'],
                'current_week' => $data['current_week'] ?? 1,
                'total_weeks' => $data['total_weeks'] ?? 4,
                'started_on' => $data['started_on'] ?? null,
                'status' => $data['status'] ?? 'active',
                'meta' => $data['meta'] ?? null,
            ]
        );

        if ($program->status === 'active') {
            $user->programs()
                ->whereKeyNot($program->getKey())
                ->where('status', 'active')
                ->update(['status' => 'archived']);
        }

        $program->days()->delete();

        foreach ($data['days'] ?? [] as $dayData) {
            $day = $program->days()->create([
                'client_id' => $dayData['client_id'],
                'week_number' => $dayData['week_number'],
                'day_index' => $dayData['day_index'],
                'focus' => $dayData['focus'],
                'estimated_minutes' => $dayData['estimated_minutes'],
            ]);

            foreach ($dayData['exercises'] ?? [] as $exercise) {
                $day->exercises()->create([
                    'position' => $exercise['position'],
                    'exercise_slug' => $exercise['exercise_slug'],
                    'block' => $exercise['block'] ?? 'main',
                    'sets' => $exercise['sets'],
                    'rep_min' => $exercise['rep_min'],
                    'rep_max' => $exercise['rep_max'],
                    'rest_seconds' => $exercise['rest_seconds'],
                    'rpe' => $exercise['rpe'] ?? null,
                    'notes' => $exercise['notes'] ?? null,
                    'substituted_for' => $exercise['substituted_for'] ?? null,
                ]);
            }
        }

        return $program;
    }

    public function syncSessions(User $user, array $sessions): int
    {
        $programMap = $user->programs()->pluck('id', 'client_id');
        $dayMap = ProgramDay::query()
            ->whereIn('program_id', $programMap->values())
            ->get()
            ->keyBy('client_id');
        $locationMap = $user->locations()->get()->keyBy('client_id');

        $count = 0;

        foreach ($sessions as $data) {
            $day = isset($data['day_client_id']) ? $dayMap->get($data['day_client_id']) : null;
            $location = isset($data['location_client_id']) ? $locationMap->get($data['location_client_id']) : null;

            $session = $user->sessions()->updateOrCreate(
                ['client_id' => $data['client_id']],
                [
                    'program_id' => isset($data['program_client_id'])
                        ? $programMap->get($data['program_client_id'])
                        : $day?->program_id,
                    'program_day_id' => $day?->id,
                    'location_id' => $location?->id,
                    'location_name' => $data['location_name'] ?? $location?->name,
                    'started_at' => $data['started_at'],
                    'completed_at' => $data['completed_at'] ?? null,
                    'duration_seconds' => $data['duration_seconds'] ?? 0,
                    'perceived_effort' => $data['perceived_effort'] ?? null,
                    'notes' => $data['notes'] ?? null,
                ]
            );

            $session->sets()->delete();

            foreach ($data['sets'] ?? [] as $set) {
                $session->sets()->create([
                    'exercise_slug' => $set['exercise_slug'],
                    'substituted_for' => $set['substituted_for'] ?? null,
                    'set_number' => $set['set_number'],
                    'weight_kg' => $set['weight_kg'] ?? null,
                    'reps' => $set['reps'] ?? null,
                    'seconds' => $set['seconds'] ?? null,
                    'rpe' => $set['rpe'] ?? null,
                    'is_warmup' => $set['is_warmup'] ?? false,
                    'completed' => $set['completed'] ?? true,
                ]);
            }

            $count++;
        }

        return $count;
    }
}
