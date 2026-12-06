<?php

namespace Database\Factories;

use App\Models\Package;
use Illuminate\Database\Eloquent\Factories\Factory;

class PackageFactory extends Factory
{
    protected $model = Package::class;

    public function definition(): array
    {
        return [
            'name' => fake()->randomElement(['Starter Pack', 'Commuter Pro', 'Monthly Freedom', 'Uber Lite']),
            'total_rides' => fake()->randomElement([5, 10, 20, 50]),
            'price' => fake()->randomFloat(2, 1000, 10000),
            'discount_percentage' => fake()->numberBetween(5, 25),
            'valid_days' => fake()->randomElement([7, 30, 90]),
        ];
    }
}
