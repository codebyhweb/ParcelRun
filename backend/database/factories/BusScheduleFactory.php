<?php

namespace Database\Factories;

use App\Models\BusSchedule;
use App\Models\BusRoute;
use Illuminate\Database\Eloquent\Factories\Factory;

class BusScheduleFactory extends Factory
{
    protected $model = BusSchedule::class;

    public function definition(): array
    {
        return [
            'bus_route_id' => BusRoute::factory(),
            'departure_date' => fake()->dateTimeBetween('now', '+1 month')->format('Y-m-d'),
            'departure_time' => fake()->time('H:i'),
            'time_of_day' => fake()->randomElement(['Morning', 'Night']),
            'available_seats' => fake()->numberBetween(0, 50),
            'booked_seat_numbers' => [],
        ];
    }
}
