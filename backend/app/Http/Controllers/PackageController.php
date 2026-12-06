<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Package;

class PackageController extends Controller
{
    public function index()
    {
        $packages = Package::all();
        if ($packages->isEmpty()) {
            // Provide default seeded data for frontend if DB is empty
            $packages = [
                ['id' => 1, 'name' => '3 Rides', 'total_rides' => 3, 'price' => 45.00, 'discount_percentage' => 10, 'valid_days' => 30],
                ['id' => 2, 'name' => '6 Rides', 'total_rides' => 6, 'price' => 80.00, 'discount_percentage' => 20, 'valid_days' => 60],
                ['id' => 3, 'name' => '10 Rides', 'total_rides' => 10, 'price' => 120.00, 'discount_percentage' => 30, 'valid_days' => 90],
            ];
        }

        return response()->json([
            'success' => true,
            'packages' => $packages
        ]);
    }

    public function purchase(Request $request)
    {
        $request->validate([
            'package_id' => 'required|exists:packages,id'
        ]);

        $package = Package::find($request->package_id);

        $user = $request->user();

        return \Illuminate\Support\Facades\DB::transaction(function () use ($package, $user) {
            $wallet = \App\Models\Wallet::where('user_id', $user->id)->lockForUpdate()->first();
            
            if (!$wallet || $wallet->balance < $package->price) {
                return response()->json(['success' => false, 'message' => 'Insufficient wallet balance.'], 400);
            }

            $balanceBefore = $wallet->balance;
            $wallet->balance -= $package->price;
            $wallet->save();
            $balanceAfter = $wallet->balance;

            \App\Models\Transaction::create([
                'user_id' => $user->id,
                'type' => 'debit',
                'amount' => $package->price,
                'balance_before' => $balanceBefore,
                'balance_after' => $balanceAfter,
                'status' => 'completed',
                'description' => "Purchased Package: {$package->name}",
                'reference' => 'PKG-' . uniqid()
            ]);
            
            $user->ridePackages()->create([
                'package_id' => $package->id,
                'rides_remaining' => $package->total_rides,
                'valid_until' => now()->addDays($package->valid_days)
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Package purchased successfully.'
            ]);
        });
    }
}
