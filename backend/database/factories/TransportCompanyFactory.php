<?php

namespace Database\Factories;

use App\Models\TransportCompany;
use Illuminate\Database\Eloquent\Factories\Factory;

class TransportCompanyFactory extends Factory
{
    protected $model = TransportCompany::class;

    public function definition(): array
    {
        return [
            'name' => fake()->company() . ' Motors',
            'logo' => null,
            'rating' => fake()->randomFloat(1, 1, 5),
            'reviews_count' => fake()->numberBetween(10, 500),
            'is_verified' => fake()->boolean(),
        ];
    }
}
