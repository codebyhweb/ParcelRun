<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
use App\Models\Ride;
use App\Models\Wallet;
use App\Models\Driver;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class AdminWebController extends Controller
{
    /**
     * Show admin login form.
     */
    public function showLoginForm()
    {
        if (Auth::guard('admin')->check()) {
            return redirect()->route('admin.dashboard');
        }
        return view('admin.login');
    }

    /**
     * Handle admin login.
     */
    public function login(Request $request)
    {
        $credentials = $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        if (Auth::guard('admin')->attempt($credentials)) {
            $request->session()->regenerate();
            return redirect()->route('admin.dashboard');
        }

        return back()->withErrors([
            'email' => 'The provided credentials do not match our records.',
        ]);
    }

    /**
     * Show admin dashboard.
     */
    public function dashboard()
    {
        $stats = [
            'total_users' => User::count(),
            'total_drivers' => Driver::count(),
            'total_rides' => Ride::count(),
            'ongoing_rides' => Ride::where('status', 'ongoing')->count(),
            'ecosystem_balance' => (float)Wallet::sum('balance'),
        ];

        $recentRides = Ride::with(['rider', 'driver'])->orderBy('created_at', 'desc')->limit(10)->get();
        $recentUsers = User::orderBy('created_at', 'desc')->limit(10)->get();

        return view('admin.dashboard', compact('stats', 'recentRides', 'recentUsers'));
    }

    /**
     * List all users.
     */
    public function usersIndex(Request $request)
    {
        $query = User::query();

        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function($q) use ($search) {
                $q->where('first_name', 'like', "%{$search}%")
                  ->orWhere('last_name', 'like', "%{$search}%")
                  ->orWhere('email', 'like', "%{$search}%")
                  ->orWhere('phone', 'like', "%{$search}%");
            });
        }

        if ($request->filled('status')) {
            if ($request->status === 'deleted') {
                $query->onlyTrashed();
            } else {
                $query->where('status', $request->status);
            }
        } else {
            // Include soft deleted users if filtering is active? 
            // Better to only include trashed if explicitly searching for deleted.
        }

        if ($request->filled('type')) {
            $query->where('user_type', $request->type);
        }

        $users = $query->orderBy('created_at', 'desc')->paginate(20)->withQueryString();
        
        return view('admin.users.index', compact('users'));
    }

    /**
     * Show form to create user.
     */
    public function usersCreate()
    {
        return view('admin.users.create');
    }

    /**
     * Store a new user.
     */
    public function usersStore(Request $request)
    {
        $request->validate([
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'phone' => 'required|string|max:20|unique:users,phone',
            'user_type' => 'required|in:rider,driver,admin',
            'password' => 'required|string|min:8',
        ]);

        $user = User::create([
            'first_name' => $request->first_name,
            'last_name' => $request->last_name,
            'email' => $request->email,
            'phone' => $request->phone,
            'user_type' => $request->user_type,
            'password' => Hash::make($request->password),
        ]);

        Wallet::create([
            'user_id' => $user->id,
            'balance' => 0.00
        ]);

        return redirect()->route('admin.users.index')->with('success', 'User created successfully!');
    }

    /**
     * Show user details.
     */
    public function usersShow(User $user)
    {
        $user->load(['wallet', 'rides', 'transactions']);
        return view('admin.users.show', compact('user'));
    }

    /**
     * Show form to edit user.
     */
    public function usersEdit(User $user)
    {
        return view('admin.users.edit', compact('user'));
    }

    /**
     * Update an existing user.
     */
    public function usersUpdate(Request $request, User $user)
    {
        $request->validate([
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email,' . $user->id,
            'phone' => 'required|string|max:20|unique:users,phone,' . $user->id,
            'user_type' => 'required|in:rider,driver,admin',
            'status' => 'required|in:active,inactive,suspended,deleted',
            'password' => 'nullable|string|min:8',
        ]);

        $user->first_name = $request->first_name;
        $user->last_name = $request->last_name;
        $user->email = $request->email;
        $user->phone = $request->phone;
        $user->user_type = $request->user_type;
        $user->status = $request->status;

        if ($request->filled('password')) {
            $user->password = Hash::make($request->password);
        }

        $user->save();

        if ($user->status === 'deleted' && !$user->trashed()) {
            $user->delete();
        } elseif ($user->status !== 'deleted' && $user->trashed()) {
            $user->restore();
        }

        return redirect()->route('admin.users.index')->with('success', 'User updated successfully!');
    }

    /**
     * Delete a user.
     */
    public function usersDestroy(User $user)
    {
        $user->delete();
        return redirect()->route('admin.users.index')->with('success', 'User deleted successfully!');
    }

    /**
     * List all drivers and candidates.
     */
    public function driversIndex()
    {
        $drivers = Driver::with('user')->orderBy('created_at', 'desc')->paginate(20);
        return view('admin.drivers.index', compact('drivers'));
    }

    /**
     * Approve a driver.
     */
    public function approveDriver(Driver $driver)
    {
        $driver->update(['is_verified' => true, 'status' => 'active']);
        
        // Update user type if not already driver
        $driver->user->update(['user_type' => 'driver']);

        return back()->with('success', 'Driver approved successfully!');
    }

    /**
     * List recent OTP requests.
     */
    public function otpIndex()
    {
        $users = User::whereNotNull('otp_code')
            ->orderBy('updated_at', 'desc')
            ->paginate(50);
        return view('admin.otps.index', compact('users'));
    }

    /**
     * Show SMS test page.
     */
    public function smsTest()
    {
        return view('admin.sms-test');
    }

    /**
     * Send a test SMS.
     */
    public function smsTestSend(Request $request)
    {
        $request->validate([
            'phone' => 'required|string|max:20',
        ]);

        $phone = $request->phone;
        $otp = (string) rand(111111, 999999);

        // Format phone to Nigerian local format (080xxxxxxxxx)
        $formattedPhone = $phone;
        if (str_starts_with($formattedPhone, '+')) {
            $formattedPhone = substr($formattedPhone, 1);
        }
        if (str_starts_with($formattedPhone, '234')) {
            $formattedPhone = '0' . substr($formattedPhone, 3);
        }
        if (!str_starts_with($formattedPhone, '0') && strlen($formattedPhone) === 10) {
            $formattedPhone = '0' . $formattedPhone;
        }

        $publicKey = env('STROWALLET_PUBLIC_KEY', 'JghhtydjJhg');

        try {
            $response = Http::post('https://strowallet.com/api/Otp-sms/', [
                'public_key' => $publicKey,
                'phone' => $formattedPhone,
                'otp' => $otp,
            ]);

            $data = $response->json();

            return redirect()->route('admin.otps.test-sms')->with(
                $data['success'] ?? false ? 'success' : 'error',
                $data['success'] ?? false
                    ? "OTP sent successfully to $phone (formatted: $formattedPhone). OTP: $otp"
                    : "Strowallet error: " . ($data['message'] ?? 'Unknown error') . " (formatted: $formattedPhone)"
            );
        } catch (\Exception $e) {
            Log::error("Test OTP SMS failed: " . $e->getMessage());
            return redirect()->route('admin.otps.test-sms')->with(
                'error',
                'Failed to send SMS: ' . $e->getMessage()
            );
        }
    }

    /**
     * Handle logout.
     */
    public function logout(Request $request)
    {
        Auth::guard('admin')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('admin.login');
    }
}
