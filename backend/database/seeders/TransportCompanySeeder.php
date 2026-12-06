<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class TransportCompanySeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        \Illuminate\Support\Facades\DB::statement('SET FOREIGN_KEY_CHECKS=0;');
        \Illuminate\Support\Facades\DB::table('seat_bookings')->truncate();
        \Illuminate\Support\Facades\DB::table('bus_schedules')->truncate();
        \Illuminate\Support\Facades\DB::table('bus_routes')->truncate();
        \Illuminate\Support\Facades\DB::table('transport_companies')->truncate();
        \Illuminate\Support\Facades\DB::statement('SET FOREIGN_KEY_CHECKS=1;');

        $companies = [
            [
                'name' => 'GIG Mobility',
                'logo' => 'https://gigm.com/images/gig-logo.png',
                'rating' => 4.8,
                'reviews_count' => 1542,
                'is_verified' => true,
            ],
            [
                'name' => 'Peace Mass Transit',
                'logo' => 'https://pmt.ng/assets/images/logo.png', // Or similar dummy link
                'rating' => 4.2,
                'reviews_count' => 3820,
                'is_verified' => true,
            ],
            [
                'name' => 'GUO Transport',
                'logo' => 'https://guotransport.com/images/logo.png',
                'rating' => 4.5,
                'reviews_count' => 2100,
                'is_verified' => true,
            ],
            [
                'name' => 'ABC Transport',
                'logo' => 'https://abctransport.com/images/logo.png',
                'rating' => 4.4,
                'reviews_count' => 1250,
                'is_verified' => true,
            ],
        ];

        foreach ($companies as $compData) {
            $compData['created_at'] = now();
            $compData['updated_at'] = now();
            $companyId = \Illuminate\Support\Facades\DB::table('transport_companies')->insertGetId($compData);

            // Generate some popular routes for each company
            $routes = [
                ['origin' => 'Lagos', 'destination' => 'Abuja', 'price' => 25000, 'bus_type' => 'Sprinter (14 Seater)', 'total_seats' => 14],
                ['origin' => 'Abuja', 'destination' => 'Lagos', 'price' => 25000, 'bus_type' => 'Sprinter (14 Seater)', 'total_seats' => 14],
                ['origin' => 'Lagos', 'destination' => 'Rivers', 'price' => 22000, 'bus_type' => 'Toyota Hiace', 'total_seats' => 14],
                ['origin' => 'Rivers', 'destination' => 'Lagos', 'price' => 22000, 'bus_type' => 'Toyota Hiace', 'total_seats' => 14],
                ['origin' => 'Abuja', 'destination' => 'Enugu', 'price' => 18000, 'bus_type' => 'Sienna (7 Seater)', 'total_seats' => 7],
                ['origin' => 'Lagos', 'destination' => 'Enugu', 'price' => 20000, 'bus_type' => 'Sprinter (14 Seater)', 'total_seats' => 14],
                ['origin' => 'Abuja', 'destination' => 'Rivers', 'price' => 24000, 'bus_type' => 'Toyota Hiace', 'total_seats' => 14],
            ];

            // Adjust prices slightly for variation between companies
            $priceMultiplier = 1.0;
            if ($compData['name'] === 'Peace Mass Transit') {
                $priceMultiplier = 0.8; // PMT is usually more affordable
            } else if ($compData['name'] === 'GIG Mobility') {
                $priceMultiplier = 1.1; // GIGM is premium
            }

            foreach ($routes as $route) {
                $routeId = \Illuminate\Support\Facades\DB::table('bus_routes')->insertGetId([
                    'transport_company_id' => $companyId,
                    'origin' => $route['origin'],
                    'destination' => $route['destination'],
                    'price' => $route['price'] * $priceMultiplier,
                    'bus_type' => $route['bus_type'],
                    'total_seats' => $route['total_seats'],
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);

                // Generate schedules for the next 7 days
                for ($i = 0; $i < 7; $i++) {
                    $date = now()->addDays($i)->format('Y-m-d');
                    
                    $schedules = [
                        ['time' => '06:00:00', 'time_of_day' => 'Morning'],
                        ['time' => '08:30:00', 'time_of_day' => 'Morning'],
                        ['time' => '18:00:00', 'time_of_day' => 'Night'],
                    ];

                    foreach ($schedules as $sched) {
                        // Randomly simulate some booked seats
                        $bookedCount = rand(0, $route['total_seats'] - 2);
                        $bookedSeats = [];
                        while (count($bookedSeats) < $bookedCount) {
                            $seatNum = rand(1, $route['total_seats']);
                            if (!in_array($seatNum, $bookedSeats)) {
                                $bookedSeats[] = $seatNum;
                            }
                        }

                        \Illuminate\Support\Facades\DB::table('bus_schedules')->insert([
                            'bus_route_id' => $routeId,
                            'departure_date' => $date,
                            'departure_time' => $sched['time'],
                            'time_of_day' => $sched['time_of_day'],
                            'available_seats' => $route['total_seats'] - $bookedCount,
                            'booked_seat_numbers' => json_encode($bookedSeats),
                            'created_at' => now(),
                            'updated_at' => now(),
                        ]);
                    }
                }
            }
        }
    }
}
