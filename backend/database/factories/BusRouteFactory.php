<?php

namespace Database\Factories;

use App\Models\BusRoute;
use App\Models\TransportCompany;
use Illuminate\Database\Eloquent\Factories\Factory;

class BusRouteFactory extends Factory
{
    protected $model = BusRoute::class;

    public function definition(): array
    {
        return [
            'transport_company_id' => TransportCompany::factory(),
            'origin' => fake()->city(),
            'destination' => fake()->city(),
            'price' => fake()->randomFloat(2, 2000, 15000),
            'bus_type' => fake()->randomElement(['Executive', 'Classic', 'Sienna', 'Coaster']),
            'total_seats' => fake()->randomElement([7, 14, 32, 54]),
        ];
    }
}
