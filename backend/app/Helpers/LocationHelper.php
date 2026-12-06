<?php

namespace App\Helpers;

class LocationHelper
{
    /**
     * Calculate straight-line distance using Haversine formula (in meters)
     * and multiply by a detour index (1.3) to estimate city driving distance.
     */
    public static function estimateDistanceAndDuration(float $lat1, float $lng1, float $lat2, float $lng2): array
    {
        $earthRadius = 6371000; // meters

        $dLat = deg2rad($lat2 - $lat1);
        $dLng = deg2rad($lng2 - $lng1);

        $a = sin($dLat / 2) * sin($dLat / 2) +
            cos(deg2rad($lat1)) * cos(deg2rad($lat2)) *
            sin($dLng / 2) * sin($dLng / 2);

        $c = 2 * atan2(sqrt($a), sqrt(1 - $a));

        $straightDistance = $earthRadius * $c;
        
        // City detour index ~ 1.3
        $estimatedDistance = $straightDistance * 1.3;

        // Assuming average city speed of 30 km/h (8.33 m/s)
        $estimatedDuration = $estimatedDistance / 8.33;

        return [
            'distance' => round($estimatedDistance, 2),
            'duration' => round($estimatedDuration, 2)
        ];
    }
}
