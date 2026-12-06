<?php

namespace Database\Factories;

use App\Models\BillPurchase;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class BillPurchaseFactory extends Factory
{
    protected $model = BillPurchase::class;

    public function definition(): array
    {
        $type = fake()->randomElement(['airtime', 'data', 'electricity']);
        $provider = match($type) {
            'airtime', 'data' => fake()->randomElement(['MTN', 'Airtel', 'Glo', '9mobile']),
            'electricity' => fake()->randomElement(['Ikeja Electric', 'Eko Electric', 'Kano Electric']),
        };

        return [
            'user_id' => User::factory(),
            'service_type' => $type,
            'provider' => $provider,
            'target_number' => fake()->numerify('080########'),
            'amount' => fake()->randomFloat(2, 100, 5000),
            'status' => 'successful',
            'reference' => fake()->unique()->bothify('REF-##########'),
            'token' => $type === 'electricity' ? fake()->numerify('#### #### #### #### ####') : null,
        ];
    }
}
