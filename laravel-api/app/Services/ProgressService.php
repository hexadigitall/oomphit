<?php

namespace App\Services;

use App\Models\Exercise;
use App\Models\User;
use Illuminate\Support\Carbon;
use Illuminate\Support\Collection;

class ProgressService
{
    public function forUser(User $user): array
    {
        $sessions = $user->sessions()
            ->whereNotNull('completed_at')
            ->with('sets')
            ->orderBy('completed_at')
            ->get();

        $sets = $sessions
            ->flatMap(fn ($session) => $session->sets->map(fn ($set) => [
                'slug' => $set->exercise_slug,
                'weight_kg' => (float) $set->weight_kg,
                'reps' => (int) $set->reps,
                'completed' => $set->completed,
                'is_warmup' => $set->is_warmup,
            ]))
            ->filter(fn ($set) => $set['completed'] && ! $set['is_warmup']);

        $volume = $sets->sum(fn ($set) => $set['weight_kg'] * $set['reps']);
        $totalReps = $sets->sum('reps');

        $now = Carbon::now();
        $currentWeekStart = $now->copy()->startOfWeek();

        $weekly = collect(range(7, 0))->map(function (int $weeksAgo) use ($sessions, $currentWeekStart) {
            $start = $currentWeekStart->copy()->subWeeks($weeksAgo);
            $end = $start->copy()->endOfWeek();
            $inWeek = $sessions->filter(
                fn ($session) => $session->completed_at->betweenIncluded($start, $end)
            );

            return [
                'week_start' => $start->toDateString(),
                'sessions' => $inWeek->count(),
                'volume_kg' => round($inWeek->sum(fn ($session) => $this->sessionVolume($session)), 1),
                'minutes' => (int) round($inWeek->sum('duration_seconds') / 60),
            ];
        })->values();

        $weekStarts = $sessions
            ->map(fn ($session) => $session->completed_at->copy()->startOfWeek()->toDateString())
            ->unique();

        $streak = 0;
        $cursor = $currentWeekStart->copy();
        while ($weekStarts->contains($cursor->toDateString())) {
            $streak++;
            $cursor->subWeek();
        }

        $exerciseNames = Exercise::query()
            ->pluck('name', 'slug');

        $topExercises = $sets
            ->groupBy('slug')
            ->map(fn (Collection $group, string $slug) => [
                'exercise_slug' => $slug,
                'name' => $exerciseNames->get($slug, $this->titleFromSlug($slug)),
                'volume_kg' => round($group->sum(fn ($set) => $set['weight_kg'] * $set['reps']), 1),
                'sets' => $group->count(),
            ])
            ->sortByDesc('volume_kg')
            ->take(5)
            ->values();

        $personalRecords = $sets
            ->filter(fn ($set) => $set['weight_kg'] > 0 && $set['reps'] > 0)
            ->groupBy('slug')
            ->map(function (Collection $group, string $slug) {
                $best = $group->sortByDesc(fn ($set) => [$set['weight_kg'], $set['reps']])->first();

                return [
                    'exercise_slug' => $slug,
                    'weight_kg' => $best['weight_kg'],
                    'reps' => $best['reps'],
                ];
            })
            ->sortByDesc('weight_kg')
            ->take(5)
            ->values()
            ->map(function (array $record) use ($exerciseNames) {
                $record['name'] = $exerciseNames->get($record['exercise_slug'], $this->titleFromSlug($record['exercise_slug']));

                return $record;
            });

        return [
            'totals' => [
                'sessions' => $sessions->count(),
                'minutes' => (int) round($sessions->sum('duration_seconds') / 60),
                'volume_kg' => round($volume, 1),
                'reps' => $totalReps,
            ],
            'current_week' => [
                'sessions' => $sessions->filter(
                    fn ($session) => $session->completed_at->betweenIncluded($currentWeekStart, $currentWeekStart->copy()->endOfWeek())
                )->count(),
                'week_streak' => $streak,
            ],
            'weekly' => $weekly,
            'top_exercises' => $topExercises,
            'personal_records' => $personalRecords,
        ];
    }

    private function sessionVolume($session): float
    {
        return $session->sets
            ->where('completed', true)
            ->where('is_warmup', false)
            ->sum(fn ($set) => (float) $set->weight_kg * (int) $set->reps);
    }

    private function titleFromSlug(string $slug): string
    {
        return str($slug)->replace('-', ' ')->title()->toString();
    }
}
