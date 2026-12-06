<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Ride;
use App\Models\Driver;
use App\Models\Wallet;
use Illuminate\Http\Request;

class AdminController extends Controller
{
    /**
     * Get platform stats.
     */
    public function getStats(Request $request)
    {
        if ($request->user()->user_type !== 'admin') {
            return response()->json(['success' => false, 'message' => 'Unauthorized Access'], 403);
        }

        $totalUsers = User::count();
        $totalDrivers = User::where('user_type', 'driver')->count();
        $totalRides = Ride::count();
        $ongoingRides = Ride::where('status', 'ongoing')->count();
        $platformEarnings = Wallet::sum('balance'); // Mock metric

        return response()->json([
            'success' => true,
            'stats' => [
                'total_users' => $totalUsers,
                'total_drivers' => $totalDrivers,
                'total_rides' => $totalRides,
                'ongoing_rides' => $ongoingRides,
                'ecosystem_balance' => (float)$platformEarnings,
            ]
        ]);
    }

    /**
     * List all users.
     */
    public function getUsers(Request $request)
    {
        if ($request->user()->user_type !== 'admin') {
            return response()->json(['success' => false, 'message' => 'Unauthorized Access'], 403);
        }

        $users = User::with(['driver', 'rider', 'wallet'])
            ->orderBy('created_at', 'desc')
            ->paginate(20);

        return response()->json([
            'success' => true,
            'users' => $users
        ]);
    }

    /**
     * List all rides.
     */
    public function getRides(Request $request)
    {
        if ($request->user()->user_type !== 'admin') {
            return response()->json(['success' => false, 'message' => 'Unauthorized Access'], 403);
        }

        $rides = Ride::with(['rider', 'driver'])
            ->orderBy('created_at', 'desc')
            ->paginate(20);

        return response()->json([
            'success' => true,
            'rides' => $rides
        ]);
    }
}
