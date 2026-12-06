<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class ReferralSettingSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        \App\Models\ReferralSetting::firstOrCreate(
            ['id' => 1],
            [
                'reward_type' => 'fixed',
                'reward_amount' => 500.00,
                'trigger_event' => 'first_deposit',
                'is_active' => true,
            ]
        );
    }
}
