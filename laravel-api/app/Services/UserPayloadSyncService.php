<?php

namespace App\Services;

use App\Models\Exercise;
use App\Models\Location;
use App\Models\Profile;
use App\Models\Program;
use App\Models\ProgramDay;
use App\Models\User;
use App\Models\WorkoutSession;
use Carbon\Carbon;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;

class UserPayloadSyncService
{
    public function sync(User $user, array $payload): array
    {
        return DB::transaction(function () use ($user, $payload) {
            $synced = [];

            if (array_key_exists('profile', $payload) && is_array($payload['profile'])) {
                $this->syncProfile($user, $payload['profile']);
                $synced['profile'] = true;
            }

            if (array_key_exists('locations', $payload)) {
                $this->syncLocations($user, $payload['locations'] ?? []);
                $synced['locations'] = count($payload['locations'] ?? []);
            }

            if (array_key_exists('program', $payload) && is_array($payload['program'])) {
                $this->syncProgram($user, $payload['program']);
                $synced['program'] = true;
            }

            if (array_key_exists('sessions', $payload)) {
                $synced['sessions'] = $this->syncSessions($user, $payload['sessions'] ?? []);
            }

            return $synced;
        });
    }

    public function syncProfile(User $user, array $data): Profile
    {
        $profile = $user->profile()->first() ?? new Profile(['user_id' => $user->id]);

        $fields = Arr::only($data, [
            'display_name',
            'goal',
            'experience',
            'days_per_week',
            'session_minutes',
            'unit_system',
            'limitations',
            'timezone',
        ]);

        foreach ($fields as $key => $value) {
            $profile->{$key} = $value;
        }

        if (array_key_exists('onboarding_completed_at', $data)) {
            $profile->onboarding_completed_at = $data['onboarding_completed_at']
                ? Carbon::parse($data['onboarding_completed_at'])
                : null;
        }

        $profile->save();

        return $profile;
    }

    public function syncLocations(User $user, array $locations): void
    {
        $incoming = collect($locations)->keyBy('client_id');
        $user->locations()->whereNotIn('client_id', $incoming->keys()->all())->delete();

        foreach ($incoming as $location) {
            $user->locations()->updateOrCreate(
                ['client_id' => $location['client_id']],
                [
                    'name' => $location['name'],
                    'type' => $location['type'],
                    'equipment' => array_values(array_unique($location['equipment'] ?? [])),
                    'is_active' => $location['is_active'] ?? true,
                ]
            );
        }
    }

    public function syncProgram(User $user, array $data): Program
    {
        $program = $user->programs()->updateOrCreate(
            ['client_id' => $data['client_id']],
            Arr::only($data, [
                'goal',
                'level',
                'days_per_week',
                'session_minutes',
                'current_week',
                'total_weeks',
                'started_on',
                'status',
                'meta',
            ])
        );

        $incomingDayIds = [];

        foreach ($data['days'] ?? [] as $index => $dayData) {
            $incomingDayIds[] = $dayData['client_id'];
            $day = $program->days()->updateOrCreate(
                ['client_id' => $dayData['client_id']],
                [
                    'week_number' => $dayData['week_number'],
                    'day_index' => $dayData['day_index'],
                    'focus' => $dayData['focus'],
                    'estimated_minutes' => $dayData['estimated_minutes'],
                ]
            );

            $day->exercises()->delete();

            foreach ($dayData['exercises'] as $exerciseIndex => $exercise) {
                $day->exercises()->create([
                    'position' => $exercise['position'] ?? $exerciseIndex,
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

        $program->days()->whereNotIn('client_id', $incomingDayIds)->delete();

        return $program->load('days.exercises');
    }

    public function syncSessions(User $user, array $sessions): int
    {
        $programs = $user->programs()->get()->keyBy('client_id');
        $programIds = $programs->pluck('id');

        $dayMap = ProgramDay::query()
            ->whereIn('program_id', $programIds)
            ->get()
            ->keyBy(fn (ProgramDay $day) => $day->program_id.'|'.$day->client_id);

        $locationMap = $user->locations()->pluck('id', 'client_id');
        $count = 0;

        foreach ($sessions as $sessionData) {
            $programClientId = $sessionData['program_client_id'] ?? null;
            $program = $programClientId ? $programs->get($programClientId) : null;
            $dayKey = $program ? $program->id.'|'.($sessionData['day_client_id'] ?? '') : null;
            $day = $dayKey ? $dayMap->get($dayKey) : null;

            $session = $user->sessions()->updateOrCreate(
                ['client_id' => $sessionData['client_id']],
                [
                    'program_id' => $program?->id,
                    'program_day_id' => $day?->id,
                    'location_id' => $locationMap->get($sessionData['location_client_id'] ?? ''),
                    'location_name' => $sessionData['location_name'] ?? null,
                    'started_at' => Carbon::parse($sessionData['started_at']),
                    'completed_at' => isset($sessionData['completed_at'])
                        ? Carbon::parse($sessionData['completed_at'])
                        : null,
                    'duration_seconds' => $sessionData['duration_seconds'] ?? 0,
                    'perceived_effort' => $sessionData['perceived_effort'] ?? null,
                    'notes' => $sessionData['notes'] ?? null,
                ]
            );

            $session->sets()->delete();

            foreach ($sessionData['sets'] ?? [] as $set) {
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
