<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_user_can_register_and_receive_a_token(): void
    {
        $response = $this->postJson('/api/auth/register', [
            'name' => 'Ada Okafor',
            'email' => 'ada@example.com',
            'password' => 'secret-password',
            'device_name' => 'pixel-test',
        ]);

        $response->assertCreated()
            ->assertJsonPath('token_type', 'Bearer')
            ->assertJsonPath('user.email', 'ada@example.com')
            ->assertJsonPath('profile.goal', 'general_health')
            ->assertJsonStructure(['token', 'user', 'profile']);

        $this->assertDatabaseHas('users', ['email' => 'ada@example.com']);
        $this->assertDatabaseHas('profiles', ['display_name' => 'Ada Okafor']);
        $this->assertNotEmpty($response->json('token'));
    }

    public function test_a_user_can_log_in_and_sign_out(): void
    {
        User::factory()->create([
            'email' => 'sam@example.com',
            'password' => 'secret-password',
        ]);

        $response = $this->postJson('/api/auth/login', [
            'email' => 'sam@example.com',
            'password' => 'secret-password',
        ]);

        $response->assertOk()->assertJsonStructure(['token', 'user']);

        $token = $response->json('token');

        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/bootstrap')
            ->assertOk();

        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/auth/logout')
            ->assertOk();

        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_bad_credentials_are_rejected(): void
    {
        User::factory()->create(['email' => 'sam@example.com']);

        $this->postJson('/api/auth/login', [
            'email' => 'sam@example.com',
            'password' => 'wrong-password',
        ])->assertStatus(422);
    }

    public function test_guest_cannot_read_user_data(): void
    {
        $this->getJson('/api/bootstrap')->assertUnauthorized();
        $this->getJson('/api/progress')->assertUnauthorized();
    }
}
