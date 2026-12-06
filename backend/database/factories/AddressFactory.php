<?php

namespace Database\Factories;

use App\Models\Address;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class AddressFactory extends Factory
{
    protected $model = Address::class;

    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'type' => fake()->randomElement(['home', 'office', 'other']),
            'name' => fake()->word(),
            'address' => fake()->streetAddress(),
            'latitude' => fake()->latitude(6.4, 6.7),
            'longitude' => fake()->longitude(3.3, 3.6),
            'is_default' => fake()->boolean(),
        ];
    }
}
