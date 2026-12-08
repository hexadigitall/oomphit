<?php

namespace App\Http\Controllers;

use App\Models\Exercise;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProgressController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $sessions = $request->user()
            ->sessions()
            ->whereNotNull('completed_at')
            ->with('sets')
            ->get();

        $allSets = $sessions
            ->flatMap(fn ($session) => $session->sets)
            ->where('completed', true)
            ->where('is_warmup', false);

        $volume = fn ($sets) => round($sets->sum(
            fn ($set) => (float) ($set->weight_kg ?? 0) * (int) ($set->reps ?? 0)
        ), 1);

        $thisWeekStart = now()->startOfWeek();
        $thisWeekSessions = $sessions->filter(
            fn ($session) => $session->completed_at->greaterThanOrEqualTo($thisWeekStart)
        );
        $thisWeekSets = $thisWeekSessions
            ->flatMap(fn ($session) => $session->sets)
            ->where('completed', true)
            ->where('is_warmup', false);

        $weekly = collect(range(7, 0))->map(function (int $offset) use ($sessions) {
            $start = now()->startOfWeek()->subWeeks($offset);
            $end = $start->copy()->endOfWeek();

            $weekSessions = $sessions->filter(
                fn ($session) => $session->completed_at->betweenIncluded($start, $end)
            );
            $weekSets = $weekSessions
                ->flatMap(fn ($session) => $session->sets)
                ->where('completed', true)
                ->where('is_warmup', false);

            return [
                'week_start' => $start->toDateString(),
                'sessions' => $weekSessions->count(),
                'minutes' => (int) round($weekSessions->sum('duration_seconds') / 60),
                'volume_kg' => round($weekSets->sum(
                    fn ($set) => (float) ($set->weight_kg ?? 0) * (int) ($set->reps ?? 0)
                ), 1),
            ];
        })->values();

        $exerciseStats = $allSets
            ->groupBy('exercise_slug')
            ->map(function ($sets, string $slug) {
                return [
                    'slug' => $slug,
                    'sets' => $sets->count(),
                    'volume_kg' => round($sets->sum(
                        fn ($set) => (float) ($set->weight_kg ?? 0) * (int) ($set->reps ?? 0)
                    ), 1),
                    'best_weight_kg' => round((float) $sets->max('weight_kg'), 1),
                    'best_reps' => (int) $sets->max('reps'),
                ];
            })
            ->sortByDesc('volume_kg')
            ->take(5)
            ->values();

        $names = Exercise::query()
            ->whereIn('slug', $exerciseStats->pluck('slug'))
            ->pluck('name', 'slug');

        $topExercises = $exerciseStats->map(function (array $stat) use ($names) {
            $stat['name'] = $names[$stat['slug']] ?? $stat['slug'];

            return $stat;
        });

        $prCandidates = $sessions->flatMap(function ($session) {
            return $session->sets
                ->where('completed', true)
                ->where('is_warmup', false)
                ->filter(fn ($set) => (float) ($set->weight_kg ?? 0) > 0)
                ->map(fn ($set) => [
                    'exercise_slug' => $set->exercise_slug,
                    'weight_kg' => (float) $set->weight_kg,
                    'reps' => (int) $set->reps,
                    'achieved_at' => $session->completed_at,
                ]);
        });

        $prNames = Exercise::query()
            ->whereIn('slug', $prCandidates->pluck('exercise_slug')->unique())
            ->pluck('name', 'slug');

        $recentPrs = $prCandidates
            ->groupBy('exercise_slug')
            ->map(function ($sets, string $slug) {
                $best = $sets->sortByDesc('weight_kg')->first();

                return [
                    'slug' => $slug,
                    'type' => 'weight',
                    'value' => round($best['weight_kg'], 1),
                    'reps' => $best['reps'],
                    'achieved_at' => $best['achieved_at']->toIso8601String(),
                ];
            })
            ->filter(fn (array $pr) => now()->subDays(30)->lessThanOrEqualTo($pr['achieved_at']))
            ->sortByDesc('achieved_at')
            ->take(5)
            ->map(function (array $pr) use ($prNames) {
                $pr['name'] = $prNames[$pr['slug']] ?? $pr['slug'];

                return $pr;
            })
            ->values();

        return response()->json([
            'totals' => [
                'sessions' => $sessions->count(),
                'completed_sets' => $allSets->count(),
                'volume_kg' => $volume($allSets),
                'reps' => (int) $allSets->sum('reps'),
                'minutes' => (int) round($sessions->sum('duration_seconds') / 60),
            ],
            'this_week' => [
                'sessions' => $thisWeekSessions->count(),
                'minutes' => (int) round($thisWeekSessions->sum('duration_seconds') / 60),
                'volume_kg' => $volume($thisWeekSets),
            ],
            'streak_days' => $this->streakDays($sessions),
            'weekly' => $weekly,
            'top_exercises' => $topExercises,
            'recent_prs' => $recentPrs,
        ]);
    }

    private function streakDays($sessions): int
    {
        $dates = $sessions
            ->pluck('completed_at')
            ->map(fn ($date) => $date->copy()->startOfDay())
            ->unique()
            ->sortDesc()
            ->values();

        if ($dates->isEmpty()) {
            return 0;
        }

        $cursor = now()->startOfDay();

        if ($dates->first()->equalTo($cursor->copy()->subDay())) {
            $cursor = $cursor->copy()->subDay();
        } elseif (! $dates->first()->equalTo($cursor)) {
            return 0;
        }

        $streak = 0;

        foreach ($dates as $date) {
            if ($date->equalTo($cursor)) {
                $streak++;
                $cursor = $cursor->copy()->subDay();
            } elseif ($date->lessThan($cursor)) {
                break;
            }
        }

        return $streak;
    }
}
