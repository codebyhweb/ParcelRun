<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\DB;
use App\Models\Wallet;
use App\Models\Transaction;
use App\Models\User;

class WebhookController extends Controller
{
    public function paystack(Request $request)
    {
        // 1. Verify Signature
        $signature = $request->header('x-paystack-signature');
        $payload = $request->getContent();
        
        $secret = env('PAYSTACK_SECRET_KEY');
        if (!$secret) {
            Log::error('Paystack webhook: Secret key not set');
            return response()->json(['status' => 'error', 'message' => 'Internal error'], 500);
        }

        $expectedSignature = hash_hmac('sha512', $payload, $secret);

        if ($signature !== $expectedSignature) {
            Log::warning('Paystack webhook: Invalid signature detected.');
            return response()->json(['status' => 'error', 'message' => 'Invalid signature'], 400);
        }

        // 2. Parse Event
        $event = json_decode($payload, true);

        if ($event['event'] === 'charge.success') {
            $data = $event['data'];
            $reference = $data['reference'];
            $amount = $data['amount'] / 100; // Paystack amount is in kobo
            $email = $data['customer']['email'];

            $user = User::where('email', $email)->first();
            
            if (!$user) {
                Log::error("Paystack webhook: User not found for email {$email}");
                return response()->json(['status' => 'success'], 200); // return 200 to acknowledge
            }

            // 3. Process Payment safely with DB locks and Idempotency check
            try {
                DB::transaction(function () use ($user, $amount, $reference) {
                    $wallet = Wallet::where('user_id', $user->id)->lockForUpdate()->first();
                    if (!$wallet) {
                        $wallet = Wallet::create(['user_id' => $user->id, 'balance' => 0.00]);
                    }

                    if (Transaction::where('reference', $reference)->exists()) {
                        Log::info("Paystack webhook: Transaction {$reference} already processed.");
                        return;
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
                        'description' => 'Wallet Funding via Paystack (Webhook)',
                        'reference' => $reference
                    ]);
                    
                    Log::info("Paystack webhook: Successfully funded wallet for user {$user->id} with {$amount}");
                });
            } catch (\Exception $e) {
                // If the reference unique constraint fails, it means it's a duplicate. We can just ignore.
                Log::error("Paystack webhook processing error: " . $e->getMessage());
            }
        }

        // Always return 200 to Paystack to acknowledge receipt
        return response()->json(['status' => 'success'], 200);
    }
}
