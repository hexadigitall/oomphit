<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class SyncRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'profile' => ['sometimes', 'array'],
            'profile.display_name' => ['sometimes', 'nullable', 'string', 'max:80'],
            'profile.goal' => ['sometimes', 'string', 'in:strength,muscle,fat_loss,general_health,mobility'],
            'profile.experience' => ['sometimes', 'string', 'in:beginner,intermediate,advanced'],
            'profile.days_per_week' => ['sometimes', 'integer', 'between:2,6'],
            'profile.session_minutes' => ['sometimes', 'integer', 'in:15,20,30,45,60'],
            'profile.unit_system' => ['sometimes', 'string', 'in:kg,lb'],
            'profile.limitations' => ['sometimes', 'array', 'max:10'],
            'profile.limitations.*' => ['string', 'in:knees,lower_back,shoulders,wrists,ankles,hips,neck'],
            'profile.onboarding_completed_at' => ['sometimes', 'nullable', 'date'],
            'profile.timezone' => ['sometimes', 'string', 'max:64'],

            'locations' => ['sometimes', 'array', 'max:20'],
            'locations.*.client_id' => ['required', 'uuid'],
            'locations.*.name' => ['required', 'string', 'max:60'],
            'locations.*.type' => ['required', 'string', 'in:gym,home,travel,hotel,outdoor,office,other'],
            'locations.*.equipment' => ['required', 'array', 'max:30'],
            'locations.*.equipment.*' => ['string', 'max:32'],
            'locations.*.is_active' => ['sometimes', 'boolean'],

            'program' => ['sometimes', 'nullable', 'array'],
            'program.client_id' => ['required_with:program', 'uuid'],
            'program.goal' => ['required_with:program', 'string', 'in:strength,muscle,fat_loss,general_health,mobility'],
            'program.level' => ['required_with:program', 'string', 'in:beginner,intermediate,advanced'],
            'program.days_per_week' => ['required_with:program', 'integer', 'between:2,6'],
            'program.session_minutes' => ['required_with:program', 'integer', 'in:15,20,30,45,60'],
            'program.current_week' => ['sometimes', 'integer', 'between:1,52'],
            'program.total_weeks' => ['sometimes', 'integer', 'between:1,12'],
            'program.started_on' => ['sometimes', 'nullable', 'date'],
            'program.status' => ['sometimes', 'string', 'in:active,completed,archived'],
            'program.meta' => ['sometimes', 'nullable', 'array'],
            'program.days' => ['sometimes', 'array', 'max:40'],
            'program.days.*.client_id' => ['required', 'uuid'],
            'program.days.*.week_number' => ['required', 'integer', 'between:1,52'],
            'program.days.*.day_index' => ['required', 'integer', 'between:0,6'],
            'program.days.*.focus' => ['required', 'string', 'max:80'],
            'program.days.*.estimated_minutes' => ['required', 'integer', 'between:5,180'],
            'program.days.*.exercises' => ['required', 'array', 'max:20'],
            'program.days.*.exercises.*.exercise_slug' => ['required', 'string', 'max:80'],
            'program.days.*.exercises.*.position' => ['required', 'integer', 'between:0,20'],
            'program.days.*.exercises.*.block' => ['sometimes', 'string', 'in:warmup,main,finisher,cooldown'],
            'program.days.*.exercises.*.sets' => ['required', 'integer', 'between:1,10'],
            'program.days.*.exercises.*.rep_min' => ['required', 'integer', 'between:1,600'],
            'program.days.*.exercises.*.rep_max' => ['required', 'integer', 'between:1,600'],
            'program.days.*.exercises.*.rest_seconds' => ['required', 'integer', 'between:0,600'],
            'program.days.*.exercises.*.rpe' => ['sometimes', 'nullable', 'integer', 'between:1,10'],
            'program.days.*.exercises.*.notes' => ['sometimes', 'nullable', 'string', 'max:255'],
            'program.days.*.exercises.*.substituted_for' => ['sometimes', 'nullable', 'string', 'max:80'],

            'sessions' => ['sometimes', 'array', 'max:200'],
            'sessions.*.client_id' => ['required', 'uuid'],
            'sessions.*.program_client_id' => ['sometimes', 'nullable', 'uuid'],
            'sessions.*.day_client_id' => ['sometimes', 'nullable', 'uuid'],
            'sessions.*.location_client_id' => ['sometimes', 'nullable', 'uuid'],
            'sessions.*.location_name' => ['sometimes', 'nullable', 'string', 'max:80'],
            'sessions.*.started_at' => ['required', 'date'],
            'sessions.*.completed_at' => ['sometimes', 'nullable', 'date'],
            'sessions.*.duration_seconds' => ['sometimes', 'integer', 'between:0,86400'],
            'sessions.*.perceived_effort' => ['sometimes', 'nullable', 'integer', 'between:1,10'],
            'sessions.*.notes' => ['sometimes', 'nullable', 'string', 'max:2000'],
            'sessions.*.sets' => ['sometimes', 'array', 'max:100'],
            'sessions.*.sets.*.exercise_slug' => ['required', 'string', 'max:80'],
            'sessions.*.sets.*.substituted_for' => ['sometimes', 'nullable', 'string', 'max:80'],
            'sessions.*.sets.*.set_number' => ['required', 'integer', 'between:1,20'],
            'sessions.*.sets.*.weight_kg' => ['sometimes', 'nullable', 'numeric', 'between:0,1000'],
            'sessions.*.sets.*.reps' => ['sometimes', 'nullable', 'integer', 'between:0,200'],
            'sessions.*.sets.*.seconds' => ['sometimes', 'nullable', 'integer', 'between:0,3600'],
            'sessions.*.sets.*.rpe' => ['sometimes', 'nullable', 'integer', 'between:1,10'],
            'sessions.*.sets.*.is_warmup' => ['sometimes', 'boolean'],
            'sessions.*.sets.*.completed' => ['sometimes', 'boolean'],
        ];
    }
}
