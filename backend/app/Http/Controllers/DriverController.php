<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Driver;
use App\Models\Ride;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\DB;

class DriverController extends Controller
{
    /**
     * Register a new driver profile and vehicle.
     */
    public function register(Request $request)
    {
        $request->validate([
            'make' => 'required',
            'model' => 'required',
            'year' => 'required',
            'license_plate' => 'required|unique:drivers,license_plate',
            'color' => 'required',
            'date_of_birth' => 'required|date|before_or_equal:' . now()->subYears(21)->format('Y-m-d'),
            'doors' => 'required|integer|min:4',
            'has_ac' => 'required|boolean',
            
            'national_id' => 'required|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'lasdri_card' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'proof_of_ownership' => 'required|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'insurance' => 'required|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'roadworthiness' => 'required|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'hackney_permit' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
        ], [
            'date_of_birth.before_or_equal' => 'You must be at least 21 years old to register as a driver.',
        ]);

        $user = $request->user();
        
        $user->update([
            'user_type' => 'driver',
            'date_of_birth' => $request->date_of_birth
        ]);
        
        $driverData = [
            'user_id' => $user->id,
            'vehicle_model' => $request->make . ' ' . $request->model,
            'vehicle_year' => $request->year,
            'license_plate' => $request->license_plate,
            'vehicle_color' => $request->color,
            'vehicle_doors' => $request->doors,
            'has_ac' => $request->has_ac,
            'status' => 'pending', 
            'is_verified' => false,
            'background_check_status' => 'pending'
        ];

        // Handle file uploads
        $fileFields = [
            'national_id' => 'national_id_path', 
            'lasdri_card' => 'lasdri_card_path', 
            'proof_of_ownership' => 'proof_of_ownership_path', 
            'insurance' => 'insurance_path', 
            'roadworthiness' => 'roadworthiness_path', 
            'hackney_permit' => 'hackney_permit_path'
        ];
        
        foreach ($fileFields as $inputKey => $dbField) {
            if ($request->hasFile($inputKey)) {
                $driverData[$dbField] = $request->file($inputKey)->store('driver_documents', 'public');
            }
        }

        $driver = Driver::updateOrCreate(
            ['user_id' => $user->id],
            $driverData
        );

        return response()->json([
            'success' => true, 
            'message' => 'Driver registered successfully. Pending verification.',
            'driver' => $driver
        ]);
    }

    /**
     * Update driver online status.
     */
    public function updateStatus(Request $request)
    {
        $user = $request->user();

        if ($user->user_type !== 'driver') {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized. Only drivers can update their status.'
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'is_online' => 'required|boolean',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $driver = Driver::where('user_id', $user->id)->first();
        
        if (!$driver) {
            return response()->json([
                'success' => false,
                'message' => 'Driver profile not found.'
            ], 404);
        }

        $driver->update([
            'is_online' => $request->is_online,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Driver status updated successfully.',
            'is_online' => (bool)$driver->is_online
        ]);
    }

    /**
     * Update driver's current location.
     */
    public function updateLocation(Request $request)
    {
        $user = $request->user();
        $driver = Driver::where('user_id', $user->id)->first();

        if (!$driver) {
            return response()->json(['success' => false, 'message' => 'Driver not found.'], 404);
        }

        $validator = Validator::make($request->all(), [
            'latitude' => 'required|numeric',
            'longitude' => 'required|numeric',
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'errors' => $validator->errors()], 422);
        }

        $driver->update([
            'current_location_lat' => $request->latitude,
            'current_location_lng' => $request->longitude,
        ]);

        return response()->json(['success' => true, 'message' => 'Location updated.']);
    }

    /**
     * Get pending ride requests for the driver.
     */
    public function getPendingRide(Request $request)
    {
        $user = $request->user();
        $driver = Driver::where('user_id', $user->id)->first();

        if (!$driver || !$driver->is_online) {
            return response()->json([
                'success' => false, 
                'message' => 'Driver must be online to receive requests.'
            ], 400);
        }

        // Find rides with 'pending' status that haven't been assigned
        // Haversine formula to find rides within 5km radius
        $latitude = $driver->current_location_lat;
        $longitude = $driver->current_location_lng;

        if (!$latitude || !$longitude) {
            return response()->json([
                'success' => false,
                'message' => 'Driver location unknown.'
            ], 400);
        }

        $distanceSql = "(6371 * acos(cos(radians(?)) * cos(radians(pickup_lat)) * cos(radians(pickup_lng) - radians(?)) + sin(radians(?)) * sin(radians(pickup_lat))))";

        $ride = Ride::where('status', 'pending')
            ->where(function($q) use ($user, $latitude, $longitude, $distanceSql) {
                // Broadcast: any driver within 5km
                $q->whereNull('driver_id')
                  ->whereRaw("{$distanceSql} < 5", [$latitude, $longitude, $latitude]);
                // Assigned: this specific driver, any distance
                $q->orWhere('driver_id', $user->id);
            })
            ->select('*')
            ->selectRaw("{$distanceSql} AS distance", [$latitude, $longitude, $latitude])
            ->orderBy('distance', 'asc')
            ->first();

        if (!$ride) {
            return response()->json([
                'success' => true,
                'message' => 'No active ride requests nearby.',
                'ride' => null
            ]);
        }

        return response()->json([
            'success' => true,
            'ride' => $ride
        ]);
    }
}
