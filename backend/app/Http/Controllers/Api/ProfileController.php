<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\UserPreference;

class ProfileController extends Controller
{
    public function getProfile(Request $request)
    {
        $user = $request->user();
        if (empty($user->referral_code)) {
            $user->referral_code = strtoupper(\Illuminate\Support\Str::random(7));
            $user->save();
        }
        
        $userData = $user->toArray();
        $userData['has_pin'] = !empty($user->transaction_pin);
        
        return response()->json(['success' => true, 'user' => $userData]);
    }

    public function setTransactionPin(Request $request)
    {
        $request->validate([
            'pin' => 'required|digits:4|confirmed',
        ]);

        $user = $request->user();
        $user->transaction_pin = $request->pin; // Hashed by model cast
        $user->save();

        return response()->json(['success' => true, 'message' => 'Transaction PIN set successfully']);
    }

    public function getPreferences(Request $request)
    {
        $prefs = UserPreference::firstOrCreate(['user_id' => $request->user()->id]);
        return response()->json(['success' => true, 'preferences' => $prefs]);
    }

    public function updatePreferences(Request $request)
    {
        $prefs = UserPreference::firstOrCreate(['user_id' => $request->user()->id]);
        $prefs->update($request->all());
        return response()->json(['success' => true, 'message' => 'Preferences updated', 'preferences' => $prefs]);
    }

    public function updateProfile(Request $request)
    {
        $user = $request->user();
        $user->update($request->only(['first_name', 'last_name', 'email', 'phone']));
        return response()->json(['success' => true, 'message' => 'Profile updated successfully']);
    }
}
