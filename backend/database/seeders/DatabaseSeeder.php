<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // 1. Seed Admin
        \App\Models\Admin::updateOrCreate(
            ['email' => 'admin@parcelrun.example'],
            [
                'name' => 'Super Admin',
                'password' => 'admin123', // Admin model casts this to hashed
            ]
        );

        // 2. Call Essential System Seeders
        $this->call([
            StateLgaSeeder::class,
            TransportCompanySeeder::class,
            ReferralSettingSeeder::class,
        ]);

        // 3. Seed Default Settings
        $settings = [
            ['key' => 'app_name', 'value' => 'ParcelRun'],
            ['key' => 'base_fare', 'value' => '500'],
            ['key' => 'cost_per_km', 'value' => '100'],
            ['key' => 'commission_rate', 'value' => '20'],
            ['key' => 'currency', 'value' => 'NGN'],
        ];

        foreach ($settings as $setting) {
            \App\Models\Setting::updateOrCreate(['key' => $setting['key']], $setting);
        }
    }
}
