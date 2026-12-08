<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('programs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->uuid('client_id');
            $table->string('goal')->default('general_health');
            $table->string('level')->default('beginner');
            $table->unsignedTinyInteger('days_per_week')->default(3);
            $table->unsignedSmallInteger('session_minutes')->default(30);
            $table->unsignedTinyInteger('current_week')->default(1);
            $table->unsignedTinyInteger('total_weeks')->default(4);
            $table->date('started_on')->nullable();
            $table->string('status', 16)->default('active');
            $table->json('meta')->nullable();
            $table->timestamps();

            $table->unique(['user_id', 'client_id']);
        });

        Schema::create('program_days', function (Blueprint $table) {
            $table->id();
            $table->foreignId('program_id')->constrained()->cascadeOnDelete();
            $table->uuid('client_id');
            $table->unsignedTinyInteger('week_number');
            $table->unsignedTinyInteger('day_index');
            $table->string('focus');
            $table->unsignedSmallInteger('estimated_minutes');
            $table->timestamps();

            $table->unique(['program_id', 'client_id']);
            $table->unique(['program_id', 'week_number', 'day_index']);
        });

        Schema::create('workout_exercises', function (Blueprint $table) {
            $table->id();
            $table->foreignId('program_day_id')->constrained()->cascadeOnDelete();
            $table->unsignedTinyInteger('position');
            $table->string('exercise_slug');
            $table->string('block', 16)->default('main');
            $table->unsignedTinyInteger('sets');
            $table->unsignedTinyInteger('rep_min');
            $table->unsignedTinyInteger('rep_max');
            $table->unsignedSmallInteger('rest_seconds');
            $table->unsignedTinyInteger('rpe')->nullable();
            $table->string('notes')->nullable();
            $table->string('substituted_for')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('workout_exercises');
        Schema::dropIfExists('program_days');
        Schema::dropIfExists('programs');
    }
};
