<?php

namespace App\Services;

use App\Models\Setting;
use App\Models\Driver;
use App\Models\Ride;
use Illuminate\Support\Facades\Cache;

class PricingService
{
    /**
     * Calculate upfront price for a ride.
     */
    public function calculateFare(float $distanceMeters, float $durationSeconds, float $pickupLat, float $pickupLng, string $category = 'metroride')
    {
        // 1. Fetch current settings with defaults
        $baseFare = (float) Setting::get('base_fare', 300);
        $perKmRate = (float) Setting::get('per_km_rate', 100);
        $perMinuteRate = (float) Setting::get('per_minute_rate', 20);
        $minFare = (float) Setting::get('min_fare', 1200);
        $serviceFee = (float) Setting::get('service_fee', 50);

        // Category multipliers
        $multiplier = 1.0;
        if ($category === 'metrolite') $multiplier = 0.7;
        if ($category === 'metropremium') $multiplier = 1.6;

        // 2. Base calculation
        $distanceKm = $distanceMeters / 1000;
        $durationMin = $durationSeconds / 60;

        $calculatedFare = ($baseFare + ($distanceKm * $perKmRate) + ($durationMin * $perMinuteRate) + $serviceFee) * $multiplier;

        // 3. Apply Surge (Dynamic Pricing)
        $surgeMultiplier = $this->calculateSurge($pickupLat, $pickupLng);
        $surgeFare = $calculatedFare * $surgeMultiplier;

        // 4. Enforce Minimum Fare
        $finalFare = max($minFare, $surgeFare);

        return [
            'base_calculation' => round($calculatedFare, 2),
            'surge_multiplier' => round($surgeMultiplier, 2),
            'surge_fare' => round($surgeFare, 2),
            'final_fare' => round($finalFare, 2),
            'distance_km' => round($distanceKm, 2),
            'duration_min' => round($durationMin, 2)
        ];
    }

    /**
     * Calculate surge multiplier based on Demand vs Supply in the pickup area.
     */
    private function calculateSurge(float $lat, float $lng)
    {
        $surgeEnabled = Setting::get('surge_enabled', true);
        if (!$surgeEnabled) return 1.0;

        $cacheKey = "surge_multiplier_" . round($lat, 3) . "_" . round($lng, 3);

        return Cache::remember($cacheKey, 60, function () use ($lat, $lng) {
            $radiusKm = 3; // Focus on 3km radius

            // 1. Count Demand (Unassigned Pending rides in area)
            $pendingRiderCount = Ride::where('status', 'pending')
                ->whereNull('driver_id')
                ->selectRaw("(6371 * acos(cos(radians(?)) * cos(radians(pickup_lat)) * cos(radians(pickup_lng) - radians(?)) + sin(radians(?)) * sin(radians(pickup_lat)))) AS distance", [$lat, $lng, $lat])
                ->having('distance', '<=', $radiusKm)
                ->count();

            // 2. Count Supply (Online drivers in area)
            $availableDriverCount = Driver::where('is_online', true)
                ->where('status', 'active')
                ->selectRaw("(6371 * acos(cos(radians(?)) * cos(radians(current_location_lat)) * cos(radians(current_location_lng) - radians(?)) + sin(radians(?)) * sin(radians(current_location_lat)))) AS distance", [$lat, $lng, $lat])
                ->having('distance', '<=', $radiusKm)
                ->count();

            // 3. Logic: If demand > supply, trigger surge
            $triggerRatio = (float) Setting::get('surge_threshold_ratio', 1.5);
            $maxMultiplier = (float) Setting::get('surge_max_multiplier', 2.5);

            if ($availableDriverCount == 0 && $pendingRiderCount > 0) {
                return $maxMultiplier; 
            }

            if ($availableDriverCount > 0) {
                $demandSupplyRatio = ($pendingRiderCount + 1) / $availableDriverCount;

                if ($demandSupplyRatio > $triggerRatio) {
                    // Gradual surge based on severity
                    $surge = 1.0 + (($demandSupplyRatio - $triggerRatio) * 0.5);
                    return min($surge, $maxMultiplier);
                }
            }

            return 1.0;
        });
    }
}
