<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Wallet;
use App\Models\Transaction;
use Illuminate\Support\Facades\DB;

class WalletController extends Controller
{
    public function getBalance(Request $request)
    {
        $wallet = Wallet::firstOrCreate(['user_id' => $request->user()->id], [
            'balance' => 0.00, 
            'referral_balance' => 0.00,
            'currency' => 'NGN'
        ]);
        return response()->json([
            'success' => true, 
            'balance' => (float)$wallet->balance, 
            'referral_balance' => (float)$wallet->referral_balance,
            'currency' => $wallet->currency
        ]);
    }

    public function getHistory(Request $request)
    {
        $query = Transaction::where('user_id', $request->user()->id);

        if ($request->has('type')) {
            $query->where('type', $request->type);
        }

        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        if ($request->has('start_date')) {
            $query->whereDate('created_at', '>=', $request->start_date);
        }

        if ($request->has('end_date')) {
            $query->whereDate('created_at', '<=', $request->end_date);
        }

        if ($request->has('search')) {
            $query->where('description', 'like', '%' . $request->search . '%');
        }

        $history = $query->orderBy('created_at', 'desc')->paginate($request->per_page ?? 15);
        return response()->json(['success' => true, 'transactions' => $history]);
    }

    public function initializeFund(Request $request)
    {
        $request->validate(['amount' => 'required|numeric|min:100']);
        $user = $request->user();
        $reference = 'MD-' . \Illuminate\Support\Str::random(10);
        $email = $user->email ?? $user->phone . '@metrodrop.com';
        
        $response = \Illuminate\Support\Facades\Http::withToken(env('PAYSTACK_SECRET_KEY'))
            ->post('https://api.paystack.co/transaction/initialize', [
                'amount' => $request->amount * 100, // Paystack uses kobo
                'email' => $email,
                'reference' => $reference,
                'callback_url' => 'https://metrodrop.codebyhweb.name.ng/paystack/callback'
            ]);

        if ($response->successful() && $response['status'] == true) {
            return response()->json([
                'success' => true,
                'message' => 'Transaction initialized.',
                'reference' => $reference,
                'authorization_url' => $response['data']['authorization_url'],
                'amount' => $request->amount,
                'email' => $email
            ]);
        }

        \Illuminate\Support\Facades\Log::error('Paystack Initialize Error: ' . $response->body());

        return response()->json([
            'success' => false,
            'message' => 'Could not initialize payment with Paystack.',
            'error' => $response->json()['message'] ?? 'Unknown error'
        ], 400);
    }

    public function verifyFund(Request $request)
    {
        $request->validate(['reference' => 'required|string']);
        $user = $request->user();

        // Verify with Paystack
        $response = \Illuminate\Support\Facades\Http::withToken(env('PAYSTACK_SECRET_KEY'))
            ->get('https://api.paystack.co/transaction/verify/' . $request->reference);

        if (!$response->successful() || !$response['status']) {
            return response()->json(['success' => false, 'message' => 'Failed to verify transaction with Paystack.'], 400);
        }

        $paystackData = $response['data'];

        if ($paystackData['status'] !== 'success') {
            return response()->json(['success' => false, 'message' => 'Transaction was not successful.'], 400);
        }

        $amount = $paystackData['amount'] / 100; // Convert kobo back to NGN

        return DB::transaction(function () use ($user, $amount, $request) {
            $wallet = Wallet::where('user_id', $user->id)->lockForUpdate()->first();
            if (!$wallet) {
                $wallet = Wallet::create(['user_id' => $user->id, 'balance' => 0.00]);
            }
            
            if (Transaction::where('reference', $request->reference)->exists()) {
                return response()->json(['success' => false, 'message' => 'Transaction already processed.'], 400);
            }

            $balanceBefore = $wallet->balance;
            $wallet->balance += $amount;
            $wallet->save();
            $balanceAfter = $wallet->balance;

            Transaction::create([
                'user_id' => $user->id,
                'type' => 'credit',
                'amount' => $amount,
                'balance_before' => $balanceBefore,
                'balance_after' => $balanceAfter,
                'status' => 'completed',
                'description' => 'Wallet Funding via Paystack',
                'reference' => $request->reference
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Wallet funded successfully.',
                'balance' => (float)$wallet->balance
            ]);
        });
    }

    public function withdraw(Request $request)
    {
        $request->validate(['amount' => 'required|numeric|min:500']);
        $user = $request->user();

        return DB::transaction(function () use ($user, $request) {
            $wallet = Wallet::where('user_id', $user->id)->lockForUpdate()->first();
            
            if (!$wallet || $wallet->balance < $request->amount) {
                return response()->json(['success' => false, 'message' => 'Insufficient balance']);
            }

            $balanceBefore = $wallet->balance;
            $wallet->balance -= $request->amount;
            $wallet->save();
            $balanceAfter = $wallet->balance;

            Transaction::create([
                'user_id' => $user->id, 
                'type' => 'debit', 
                'amount' => $request->amount, 
                'balance_before' => $balanceBefore,
                'balance_after' => $balanceAfter,
                'description' => 'Bank Withdrawal', 
                'status' => 'pending',
                'reference' => 'WD-' . uniqid()
            ]);

            return response()->json([
                'success' => true, 
                'message' => 'Withdrawal request submitted successfully.', 
                'balance' => $wallet->balance
            ]);
        });
    }

    public function referralWithdraw(Request $request)
    {
        $request->validate(['amount' => 'required|numeric|min:100']);
        $user = $request->user();

        return DB::transaction(function () use ($user, $request) {
            $wallet = Wallet::where('user_id', $user->id)->lockForUpdate()->first();
            if (!$wallet) {
                $wallet = Wallet::create(['user_id' => $user->id, 'balance' => 0.00, 'referral_balance' => 0.00]);
            }

            if ($wallet->referral_balance < $request->amount) {
                return response()->json(['success' => false, 'message' => 'Insufficient referral balance'], 400);
            }

            $balanceBefore = $wallet->balance;
            $wallet->referral_balance -= $request->amount;
            $wallet->balance += $request->amount;
            $wallet->save();
            $balanceAfter = $wallet->balance;

            Transaction::create([
                'user_id' => $user->id,
                'type' => 'credit',
                'amount' => $request->amount,
                'balance_before' => $balanceBefore,
                'balance_after' => $balanceAfter,
                'status' => 'completed',
                'description' => 'Referral Bonus Payout to Wallet',
                'reference' => 'REF-PAY-' . uniqid()
            ]);

            return response()->json([
                'success' => true, 
                'message' => 'Referral balance moved to main wallet successfully',
                'balance' => (float)$wallet->balance,
                'referral_balance' => (float)$wallet->referral_balance
            ]);
        });
    }
}
