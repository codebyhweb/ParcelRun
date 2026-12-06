<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

// Auth Routes (Public)
Route::post('/auth/otp/send', 'App\Http\Controllers\AuthController@sendOtp');
Route::post('/auth/otp/verify', 'App\Http\Controllers\AuthController@verifyOtp');

// Webhooks (Public)
Route::post('/paystack/webhook', 'App\Http\Controllers\Api\WebhookController@paystack');

// Secure Routes
Route::middleware('token.auth')->group(function () {
    // Profile Completion & Management
    Route::post('/auth/complete-profile', 'App\Http\Controllers\AuthController@completeProfile');

    Route::get('/user', function (Request $request) {
        return $request->user()->load($request->user()->user_type ?: 'rider');
    });

    Route::post('/logout', function (Request $request) {
        $user = $request->user();
        if ($user) {
            $user->api_token = null;
            $user->save();
        }
        return response()->json(['success' => true, 'message' => 'Logged out successfully']);
    });

    // Wallet Flow
    Route::get('/wallet/balance', 'App\Http\Controllers\Api\WalletController@getBalance');
    Route::post('/wallet/fund/initialize', 'App\Http\Controllers\Api\WalletController@initializeFund');
    Route::post('/wallet/fund/verify', 'App\Http\Controllers\Api\WalletController@verifyFund');
    Route::get('/wallet/transactions', 'App\Http\Controllers\Api\WalletController@getHistory');
    Route::post('/wallet/withdraw', 'App\Http\Controllers\Api\WalletController@withdraw');
    Route::post('/wallet/referral-withdraw', 'App\Http\Controllers\Api\WalletController@referralWithdraw');

    // Driver Flow
    Route::post('/driver/register', 'App\Http\Controllers\DriverController@register');
    Route::post('/driver/status', 'App\Http\Controllers\DriverController@updateStatus');
    Route::post('/driver/update-location', 'App\Http\Controllers\DriverController@updateLocation');
    Route::get('/driver/ride-request', 'App\Http\Controllers\DriverController@getPendingRide');
    Route::get('/driver/history', 'App\Http\Controllers\RideController@driverHistory');

    // Ride Flow
    Route::post('/ride/request', 'App\Http\Controllers\RideController@request');
    Route::get('/ride/available-drivers', 'App\Http\Controllers\RideController@availableDrivers');
    Route::post('/ride/cancel/{id}', 'App\Http\Controllers\RideController@cancel');
    Route::get('/ride/status/{id}', 'App\Http\Controllers\RideController@status');
    
    // Driver Ride Actions
    Route::post('/ride/accept/{id}', 'App\Http\Controllers\RideController@accept');
    Route::post('/ride/start/{id}', 'App\Http\Controllers\RideController@startTrip');
    Route::post('/ride/end/{id}', 'App\Http\Controllers\RideController@endTrip');
    Route::get('/rides/history', 'App\Http\Controllers\RideController@history');

    // Packages & Rewards
    Route::get('/user/rewards', 'App\Http\Controllers\RewardController@index');
    Route::get('/packages', 'App\Http\Controllers\PackageController@index');
    Route::post('/packages/purchase', 'App\Http\Controllers\PackageController@purchase');

    // Promocodes
    Route::get('/promocodes', 'App\Http\Controllers\PromocodeController@index');
    Route::post('/promocodes/apply', 'App\Http\Controllers\PromocodeController@apply');

    // Payment Methods
    Route::get('/payment-methods', 'App\Http\Controllers\PaymentMethodController@index');
    Route::post('/payment-methods', 'App\Http\Controllers\PaymentMethodController@store');
    Route::delete('/payment-methods/{id}', 'App\Http\Controllers\PaymentMethodController@destroy');

    // Addresses
    Route::get('/user/addresses', 'App\Http\Controllers\AddressController@index');
    Route::post('/user/addresses', 'App\Http\Controllers\AddressController@store');
    Route::delete('/user/addresses/{id}', 'App\Http\Controllers\AddressController@destroy');

    // --- Phase 3 Extensions ---
    
    // Interstate Travel
    Route::get('/interstate/companies', 'App\Http\Controllers\Api\InterstateController@getCompanies');
    Route::post('/interstate/search', 'App\Http\Controllers\Api\InterstateController@searchRoutes');
    Route::post('/interstate/book', 'App\Http\Controllers\Api\InterstateController@bookSeat');
    Route::get('/interstate/bookings', 'App\Http\Controllers\Api\InterstateController@getBookings');

    // Bills & Utilities
    Route::get('/bills/history', 'App\Http\Controllers\Api\BillsController@getHistory');
    Route::post('/bills/airtime', 'App\Http\Controllers\Api\BillsController@buyAirtime');
    Route::get('/bills/data/plans', 'App\Http\Controllers\Api\BillsController@getDataPlans');
    Route::post('/bills/data', 'App\Http\Controllers\Api\BillsController@buyData');
    Route::post('/bills/electricity', 'App\Http\Controllers\Api\BillsController@payElectricity');

    // Referrals
    Route::get('/referrals/stats', 'App\Http\Controllers\Api\ReferralController@getStats');

    // Profile & Preferences
    Route::get('/user/profile', 'App\Http\Controllers\Api\ProfileController@getProfile');
    Route::get('/profile/preferences', 'App\Http\Controllers\Api\ProfileController@getPreferences');
    Route::post('/profile/preferences', 'App\Http\Controllers\Api\ProfileController@updatePreferences');
    Route::post('/profile/update', 'App\Http\Controllers\Api\ProfileController@updateProfile');
    Route::post('/profile/set-pin', 'App\Http\Controllers\Api\ProfileController@setTransactionPin');
    
    // --- Map Stack Routes ---
    Route::post('/map/route', 'App\Http\Controllers\MapController@getRoute');
    Route::post('/map/geocode', 'App\Http\Controllers\MapController@geocode');
    Route::post('/map/reverse', 'App\Http\Controllers\MapController@reverseGeocode');

    // --- Admin Settings ---
    Route::get('/admin/settings', 'App\Http\Controllers\AdminSettingsController@getSettings');
    Route::post('/admin/settings', 'App\Http\Controllers\AdminSettingsController@updateSettings');

    // --- Public Settings (Legal Pages) ---
    Route::get('/legal/{page}', 'App\Http\Controllers\SettingsController@getLegalPage');

    // --- Consolidated Wallet Routes are above ---
    Route::post('/driver/bank-details', 'App\Http\Controllers\PaymentController@updateDriverBankDetails');

    // --- Chat Flow ---
    Route::get('/ride/{id}/messages', 'App\Http\Controllers\ChatController@index');
    Route::post('/ride/{id}/messages', 'App\Http\Controllers\ChatController@store');

    // --- Call Flow (WebRTC signaling) ---
    Route::post('/call/initiate', 'App\Http\Controllers\CallController@initiate');
    Route::get('/call/pending', 'App\Http\Controllers\CallController@pending');
    Route::post('/call/{id}/accept', 'App\Http\Controllers\CallController@accept');
    Route::post('/call/{id}/decline', 'App\Http\Controllers\CallController@decline');
    Route::post('/call/{id}/signal', 'App\Http\Controllers\CallController@signal');
    Route::post('/call/{id}/end', 'App\Http\Controllers\CallController@end');
    Route::get('/call/{id}/status', 'App\Http\Controllers\CallController@status');

    // --- Locations ---
    Route::get('/locations/states', 'App\Http\Controllers\LocationController@getStates');
});

// --- Public Webhooks ---
Route::post('/webhooks/paystack', 'App\Http\Controllers\PaymentController@handleWebhook');
