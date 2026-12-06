<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use App\Models\Driver;
use App\Models\User;
use App\Models\Wallet;

class AdminDriverController extends Controller
{
    /**
     * List all drivers.
     */
    public function index(Request $request)
    {
        $query = Driver::with('user');

        if ($request->filled('search')) {
            $search = $request->search;
            $query->whereHas('user', function($q) use ($search) {
                $q->where('first_name', 'like', "%{$search}%")
                  ->orWhere('last_name', 'like', "%{$search}%")
                  ->orWhere('email', 'like', "%{$search}%")
                  ->orWhere('phone', 'like', "%{$search}%");
            });
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        $drivers = $query->orderBy('created_at', 'desc')->paginate(20)->withQueryString();
        
        return view('admin.drivers.index', compact('drivers'));
    }

    /**
     * Show form to create driver.
     */
    public function create()
    {
        return view('admin.drivers.create');
    }

    /**
     * Store a new driver.
     */
    public function store(Request $request)
    {
        $request->validate([
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'phone' => 'required|string|max:20|unique:users,phone',
            'password' => 'required|string|min:8',
            'date_of_birth' => 'required|date|before_or_equal:' . now()->subYears(21)->format('Y-m-d'),
            
            'vehicle_model' => 'required|string|max:255',
            'vehicle_color' => 'required|string|max:50',
            'license_plate' => 'required|string|max:50',
            'license_number' => 'required|string|max:255',
            
            'vehicle_year' => 'required|integer|min:2008|max:' . (date('Y') + 1),
            'vehicle_doors' => 'required|integer|min:4',
            'has_ac' => 'boolean',
            
            'national_id_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'lasdri_card_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'proof_of_ownership_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'insurance_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'roadworthiness_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'hackney_permit_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
        ], [
            'date_of_birth.before_or_equal' => 'The driver must be at least 21 years old.',
            'vehicle_year.min' => 'The vehicle must be a 2008 model or newer.',
            'vehicle_doors.min' => 'The vehicle must have at least 4 doors.',
        ]);

        $user = User::create([
            'first_name' => $request->first_name,
            'last_name' => $request->last_name,
            'email' => $request->email,
            'phone' => $request->phone,
            'user_type' => 'driver',
            'password' => Hash::make($request->password),
            'status' => 'active',
            'date_of_birth' => $request->date_of_birth,
        ]);

        Wallet::create([
            'user_id' => $user->id,
            'balance' => 0.00
        ]);

        $driverData = [
            'user_id' => $user->id,
            'vehicle_model' => $request->vehicle_model,
            'vehicle_color' => $request->vehicle_color,
            'license_plate' => $request->license_plate,
            'license_number' => $request->license_number,
            'status' => 'pending',
            'is_verified' => false,
            
            'vehicle_year' => $request->vehicle_year,
            'vehicle_doors' => $request->vehicle_doors,
            'has_ac' => $request->has('has_ac'),
            'background_check_status' => $request->background_check_status ?? 'pending',
        ];

        // Handle file uploads
        $fileFields = ['national_id_path', 'lasdri_card_path', 'proof_of_ownership_path', 'insurance_path', 'roadworthiness_path', 'hackney_permit_path'];
        foreach ($fileFields as $field) {
            if ($request->hasFile($field)) {
                $driverData[$field] = $request->file($field)->store('driver_documents', 'public');
            }
        }

        Driver::create($driverData);

        return redirect()->route('admin.drivers.index')->with('success', 'Driver created successfully!');
    }

    /**
     * Show driver details.
     */
    public function show(Driver $driver)
    {
        $driver->load(['user.wallet', 'user.rides', 'user.transactions']);
        return view('admin.drivers.show', compact('driver'));
    }

    /**
     * Show form to edit driver.
     */
    public function edit(Driver $driver)
    {
        return view('admin.drivers.edit', compact('driver'));
    }

    /**
     * Update an existing driver.
     */
    public function update(Request $request, Driver $driver)
    {
        $request->validate([
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email,' . $driver->user_id,
            'phone' => 'required|string|max:20|unique:users,phone,' . $driver->user_id,
            'status' => 'required|in:active,inactive,suspended,deleted,pending,verified',
            'password' => 'nullable|string|min:8',
            'date_of_birth' => 'required|date|before_or_equal:' . now()->subYears(21)->format('Y-m-d'),
            
            'vehicle_model' => 'required|string|max:255',
            'vehicle_color' => 'required|string|max:50',
            'license_plate' => 'required|string|max:50',
            
            'vehicle_year' => 'required|integer|min:2008|max:' . (date('Y') + 1),
            'vehicle_doors' => 'required|integer|min:4',
            'has_ac' => 'boolean',
            
            'national_id_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'lasdri_card_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'proof_of_ownership_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'insurance_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'roadworthiness_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'hackney_permit_path' => 'nullable|file|mimes:jpg,jpeg,png,pdf|max:5120',
            'background_check_status' => 'nullable|in:pending,passed,failed',
        ], [
            'date_of_birth.before_or_equal' => 'The driver must be at least 21 years old.',
            'vehicle_year.min' => 'The vehicle must be a 2008 model or newer.',
            'vehicle_doors.min' => 'The vehicle must have at least 4 doors.',
        ]);

        // Update User
        $user = $driver->user;
        $user->first_name = $request->first_name;
        $user->last_name = $request->last_name;
        $user->email = $request->email;
        $user->phone = $request->phone;
        $user->date_of_birth = $request->date_of_birth;
        
        // Map driver status to user status
        if (in_array($request->status, ['suspended', 'deleted', 'inactive'])) {
            $user->status = $request->status;
        } else {
            $user->status = 'active';
        }

        if ($request->filled('password')) {
            $user->password = Hash::make($request->password);
        }
        $user->save();

        if ($user->status === 'deleted' && !$user->trashed()) {
            $user->delete();
        } elseif ($user->status !== 'deleted' && $user->trashed()) {
            $user->restore();
        }

        // Update Driver
        $driver->vehicle_model = $request->vehicle_model;
        $driver->vehicle_color = $request->vehicle_color;
        $driver->license_plate = $request->license_plate;
        $driver->status = $request->status;
        
        $driver->vehicle_year = $request->vehicle_year;
        $driver->vehicle_doors = $request->vehicle_doors;
        $driver->has_ac = $request->has('has_ac');
        
        if ($request->filled('background_check_status')) {
            $driver->background_check_status = $request->background_check_status;
        }

        if ($request->status === 'verified' || $request->status === 'active') {
            $driver->is_verified = true;
        }
        
        // Handle file uploads
        $fileFields = ['national_id_path', 'lasdri_card_path', 'proof_of_ownership_path', 'insurance_path', 'roadworthiness_path', 'hackney_permit_path'];
        foreach ($fileFields as $field) {
            if ($request->hasFile($field)) {
                $driver->$field = $request->file($field)->store('driver_documents', 'public');
            }
        }

        $driver->save();

        return redirect()->route('admin.drivers.index')->with('success', 'Driver updated successfully!');
    }

    /**
     * Soft delete driver.
     */
    public function destroy(Driver $driver)
    {
        $user = $driver->user;
        if ($user) {
            $user->status = 'deleted';
            $user->save();
            $user->delete();
        }
        $driver->status = 'deleted';
        $driver->save();

        return redirect()->route('admin.drivers.index')->with('success', 'Driver deleted successfully!');
    }

    /**
     * Approve a driver.
     */
    public function approve(Driver $driver)
    {
        $driver->update(['is_verified' => true, 'status' => 'active']);
        
        // Update user type if not already driver
        if ($driver->user) {
            $driver->user->update(['user_type' => 'driver', 'status' => 'active']);
        }

        return back()->with('success', 'Driver approved successfully!');
    }
}
