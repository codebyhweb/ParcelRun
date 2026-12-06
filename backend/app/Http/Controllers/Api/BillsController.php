<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\BillPurchase;
use App\Models\Wallet;
use App\Models\Transaction;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class BillsController extends Controller
{
    public function getHistory(Request $request)
    {
        $history = BillPurchase::where('user_id', $request->user()->id)->latest()->get();
        return response()->json(['success' => true, 'history' => $history]);
    }

    public function buyAirtime(Request $request)
    {
        $request->validate([
            'provider' => 'required',
            'phone' => 'required',
            'amount' => 'required|numeric|min:10',
            'pin' => 'required|digits:4'
        ]);

        $user = $request->user();

        // Verify PIN
        if (!$user->transaction_pin || !Hash::check($request->pin, $user->transaction_pin)) {
            return response()->json(['success' => false, 'message' => 'Invalid transaction PIN'], 403);
        }

        return DB::transaction(function () use ($request, $user) {
            $wallet = Wallet::where('user_id', $user->id)->lockForUpdate()->first();
            if (!$wallet) {
                $wallet = Wallet::create(['user_id' => $user->id, 'balance' => 0, 'currency' => 'NGN']);
            }
            if ($wallet->balance < $request->amount) {
                return response()->json(['success' => false, 'message' => 'Insufficient wallet balance'], 400);
            }

            $balanceBefore = $wallet->balance;
            $wallet->balance -= $request->amount;
            $wallet->save();
            $balanceAfter = $wallet->balance;

            // Create Transaction record for the wallet history
            $reference = 'BILL-AIR-' . uniqid();
            Transaction::create([
                'user_id' => $user->id,
                'type' => 'debit',
                'amount' => $request->amount,
                'balance_before' => $balanceBefore,
                'balance_after' => $balanceAfter,
                'status' => 'completed',
                'description' => "Airtime purchase for {$request->phone} ({$request->provider})",
                'reference' => $reference
            ]);

            // Create BillPurchase record
            $bill = BillPurchase::create([
                'user_id' => $user->id,
                'service_type' => 'airtime',
                'provider' => $request->provider,
                'target_number' => $request->phone,
                'amount' => $request->amount,
                'reference' => $reference,
                'status' => 'pending'
            ]);

            // Call Strowallet API to purchase airtime
            $publicKey = env('STROWALLET_PUBLIC_KEY', 'JghhtydjJhg');
            $serviceName = strtolower($request->provider);
            // Map provider names to Strowallet format
            $serviceMap = ['mtn' => 'mtn', 'airtel' => 'airtel', 'glo' => 'glo', '9mobile' => 'etisalat'];
            $serviceName = $serviceMap[$serviceName] ?? $serviceName;

            try {
                $strowalletRes = Http::post('https://strowallet.com/api/buyairtime/request/', [
                    'public_key' => $publicKey,
                    'amount' => (string) $request->amount,
                    'phone' => $request->phone,
                    'service_name' => $serviceName,
                ]);

                $strowalletData = $strowalletRes->json();

                if ($strowalletData['success'] ?? false) {
                    $bill->update(['status' => 'successful']);
                    return response()->json(['success' => true, 'message' => 'Airtime purchased successfully.', 'receipt' => $bill]);
                } else {
                    // Refund wallet
                    $wallet->balance += $request->amount;
                    $wallet->save();
                    $bill->update(['status' => 'failed']);
                    $msg = $strowalletData['message'] ?? 'Airtime purchase failed via provider';
                    Log::error("Strowallet airtime failed: $msg");
                    return response()->json(['success' => false, 'message' => $msg], 400);
                }
            } catch (\Exception $e) {
                // Refund wallet on exception
                $wallet->balance += $request->amount;
                $wallet->save();
                $bill->update(['status' => 'failed']);
                Log::error("Strowallet airtime exception: " . $e->getMessage());
                return response()->json(['success' => false, 'message' => 'Airtime service unavailable. Please try again.'], 500);
            }
        });
    }

    public function getDataPlans(Request $request)
    {
        $request->validate(['provider' => 'required|string']);

        $publicKey = env('STROWALLET_PUBLIC_KEY', 'JghhtydjJhg');
        $serviceMap = ['mtn' => 'mtn-data', 'airtel' => 'airtel-data', 'glo' => 'glo-data', '9mobile' => 'etisalat-data'];
        $serviceName = $serviceMap[strtolower($request->provider)] ?? strtolower($request->provider) . '-data';

        try {
            $response = Http::get('https://strowallet.com/api/buydata/plans/', [
                'public_key' => $publicKey,
                'service_name' => $serviceName,
            ]);

            $data = $response->json();

            if (($data['success'] ?? false) && isset($data['data']['varations'])) {
                return response()->json([
                    'success' => true,
                    'plans' => $data['data']['varations'],
                    'service_name' => $data['data']['service_name'] ?? $serviceName,
                ]);
            }

            return response()->json(['success' => false, 'message' => 'No plans found'], 400);
        } catch (\Exception $e) {
            Log::error("Strowallet data plans error: " . $e->getMessage());
            return response()->json(['success' => false, 'message' => 'Failed to fetch data plans'], 500);
        }
    }

    public function buyData(Request $request)
    {
        $request->validate([
            'provider' => 'required',
            'phone' => 'required',
            'bundle' => 'required',
            'amount' => 'required|numeric|min:10',
            'pin' => 'required|digits:4',
            'service_id' => 'nullable|string',
            'variation_code' => 'nullable|string',
        ]);

        $user = $request->user();

        if (!$user->transaction_pin || !Hash::check($request->pin, $user->transaction_pin)) {
            return response()->json(['success' => false, 'message' => 'Invalid transaction PIN'], 403);
        }

        return DB::transaction(function () use ($request, $user) {
            $wallet = Wallet::where('user_id', $user->id)->lockForUpdate()->first();
            if (!$wallet) {
                $wallet = Wallet::create(['user_id' => $user->id, 'balance' => 0, 'currency' => 'NGN']);
            }
            if ($wallet->balance < $request->amount) {
                return response()->json(['success' => false, 'message' => 'Insufficient wallet balance'], 400);
            }

            $balanceBefore = $wallet->balance;
            $wallet->balance -= $request->amount;
            $wallet->save();
            $balanceAfter = $wallet->balance;

            $reference = 'BILL-DATA-' . uniqid();

            // Call Strowallet API to purchase data
            $publicKey = env('STROWALLET_PUBLIC_KEY', 'JghhtydjJhg');
            $serviceMap = ['mtn' => 'mtn-data', 'airtel' => 'airtel-data', 'glo' => 'glo-data', '9mobile' => 'etisalat-data'];
            $serviceName = $serviceMap[strtolower($request->provider)] ?? strtolower($request->provider) . '-data';
            $serviceId = $request->service_id ?? $serviceName;
            $variationCode = $request->variation_code ?? '';

            try {
                $strowalletRes = Http::post('https://strowallet.com/api/buydata/request/', [
                    'public_key' => $publicKey,
                    'amount' => (string) $request->amount,
                    'phone' => $request->phone,
                    'service_name' => $serviceName,
                    'service_id' => $serviceId,
                    'variation_code' => $variationCode,
                ]);

                $strowalletData = $strowalletRes->json();

                if ($strowalletData['success'] ?? false) {
                    Transaction::create([
                        'user_id' => $user->id,
                        'type' => 'debit',
                        'amount' => $request->amount,
                        'balance_before' => $balanceBefore,
                        'balance_after' => $balanceAfter,
                        'status' => 'completed',
                        'description' => "Data purchase for {$request->phone} ({$request->provider}) - {$request->bundle}",
                        'reference' => $reference
                    ]);

                    $bill = BillPurchase::create([
                        'user_id' => $user->id,
                        'service_type' => 'data',
                        'provider' => $request->provider,
                        'target_number' => $request->phone,
                        'amount' => $request->amount,
                        'reference' => $reference,
                        'status' => 'successful'
                    ]);

                    return response()->json(['success' => true, 'message' => 'Data bundle purchased successfully.', 'receipt' => $bill]);
                } else {
                    $wallet->balance += $request->amount;
                    $wallet->save();
                    $msg = $strowalletData['message'] ?? 'Data purchase failed via provider';
                    Log::error("Strowallet data failed: $msg");
                    return response()->json(['success' => false, 'message' => $msg], 400);
                }
            } catch (\Exception $e) {
                $wallet->balance += $request->amount;
                $wallet->save();
                Log::error("Strowallet data exception: " . $e->getMessage());
                return response()->json(['success' => false, 'message' => 'Data service unavailable. Please try again.'], 500);
            }
        });
    }

    public function payElectricity(Request $request)
    {
        $request->validate([
            'provider' => 'required',
            'meter_number' => 'required',
            'amount' => 'required|numeric|min:100',
            'pin' => 'required|digits:4'
        ]);

        $user = $request->user();

        if (!$user->transaction_pin || !Hash::check($request->pin, $user->transaction_pin)) {
            return response()->json(['success' => false, 'message' => 'Invalid transaction PIN'], 403);
        }

        return DB::transaction(function () use ($request, $user) {
            $wallet = Wallet::where('user_id', $user->id)->lockForUpdate()->first();
            if (!$wallet) {
                $wallet = Wallet::create(['user_id' => $user->id, 'balance' => 0, 'currency' => 'NGN']);
            }
            if ($wallet->balance < $request->amount) {
                return response()->json(['success' => false, 'message' => 'Insufficient wallet balance'], 400);
            }

            $balanceBefore = $wallet->balance;
            $wallet->balance -= $request->amount;
            $wallet->save();
            $balanceAfter = $wallet->balance;

            $reference = 'BILL-ELEC-' . uniqid();
            Transaction::create([
                'user_id' => $user->id,
                'type' => 'debit',
                'amount' => $request->amount,
                'balance_before' => $balanceBefore,
                'balance_after' => $balanceAfter,
                'status' => 'completed',
                'description' => "Electricity payment for Meter: {$request->meter_number} ({$request->provider})",
                'reference' => $reference
            ]);

            $bill = BillPurchase::create([
                'user_id' => $user->id,
                'service_type' => 'electricity',
                'provider' => $request->provider,
                'target_number' => $request->meter_number,
                'amount' => $request->amount,
                'reference' => $reference,
                'token' => rand(1000, 9999) . '-' . rand(1000, 9999) . '-' . rand(1000, 9999),
                'status' => 'successful'
            ]);

            return response()->json(['success' => true, 'message' => 'Electricity token generated.', 'receipt' => $bill]);
        });
    }
}
