<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('display_name')->nullable();
            $table->string('goal')->default('general_health');
            $table->string('experience')->default('beginner');
            $table->unsignedTinyInteger('days_per_week')->default(3);
            $table->unsignedSmallInteger('session_minutes')->default(30);
            $table->string('unit_system', 8)->default('kg');
            $table->json('limitations')->nullable();
            $table->timestamp('onboarding_completed_at')->nullable();
            $table->string('timezone')->default('UTC');
            $table->string('subscription_tier', 16)->default('free');
            $table->timestamp('trial_ends_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('profiles');
    }
};
