<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('exercises', function (Blueprint $table) {
            $table->id();
            $table->string('slug')->unique();
            $table->string('name');
            $table->text('summary');
            $table->string('pattern', 32);
            $table->string('family', 48);
            $table->json('primary_muscles');
            $table->json('secondary_muscles');
            $table->json('equipment');
            $table->string('level', 16);
            $table->string('impact', 16);
            $table->boolean('is_unilateral')->default(false);
            $table->json('steps');
            $table->json('cues');
            $table->json('mistakes');
            $table->text('safety_note');
            $table->json('tags');
            $table->json('contraindications');
            $table->unsignedInteger('content_version')->default(1);
            $table->boolean('is_active')->default(true);
            $table->timestamps();

            $table->index(['pattern', 'level']);
            $table->index('family');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('exercises');
    }
};
