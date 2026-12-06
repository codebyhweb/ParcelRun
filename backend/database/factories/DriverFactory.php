<?php

namespace Database\Factories;

use App\Models\Driver;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class DriverFactory extends Factory
{
    protected $model = Driver::class;

    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'vehicle_model' => fake()->randomElement(['Toyota Corolla', 'Honda Civic', 'Tesla Model 3', 'Ford Focus']),
            'license_plate' => fake()->bothify('??-####'),
            'license_number' => fake()->bothify('LIC#######'),
            'status' => 'active',
            'is_online' => fake()->boolean(),
            'current_location_lat' => fake()->latitude(6.4, 6.7),
            'current_location_lng' => fake()->longitude(3.3, 3.6),
        ];
    }
}
