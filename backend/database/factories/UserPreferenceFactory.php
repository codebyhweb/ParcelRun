<?php

namespace Database\Factories;

use App\Models\UserPreference;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class UserPreferenceFactory extends Factory
{
    protected $model = UserPreference::class;

    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'push_notifications' => fake()->boolean(),
            'email_notifications' => fake()->boolean(),
            'promo_alerts' => fake()->boolean(),
            'language' => fake()->randomElement(['English', 'French', 'Yoruba', 'Igbo', 'Hausa']),
            'currency' => 'USD',
            'emergency_contacts' => [
                ['name' => fake()->name(), 'phone' => fake()->phoneNumber()],
                ['name' => fake()->name(), 'phone' => fake()->phoneNumber()],
            ],
        ];
    }
}
