<?php

namespace Database\Factories;

use App\Models\Ride;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class RideFactory extends Factory
{
    protected $model = Ride::class;

    public function definition(): array
    {
        return [
            'rider_id' => User::factory(),
            'driver_id' => User::factory(),
            'pickup_name' => fake()->streetAddress(),
            'pickup_lat' => fake()->latitude(6.4, 6.7),
            'pickup_lng' => fake()->longitude(3.3, 3.6),
            'destination_name' => fake()->streetAddress(),
            'destination_lat' => fake()->latitude(6.4, 6.7),
            'destination_lng' => fake()->longitude(3.3, 3.6),
            'status' => fake()->randomElement(['completed', 'cancelled', 'ongoing']),
            'fare' => fake()->randomFloat(2, 500, 5000),
            'distance' => fake()->randomFloat(2, 1, 20),
            'duration' => fake()->numberBetween(5, 60),
            'ride_otp' => fake()->numerify('####'),
            'started_at' => now()->subMinutes(30),
            'completed_at' => now(),
        ];
    }
}
