<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Referral;

class ReferralController extends Controller
{
    public function getStats(Request $request)
    {
        $referrals = Referral::where('referrer_id', $request->user()->id)->with('referred')->get();
        $totalEarned = $referrals->sum('bonus_earned');
        $settings = \App\Models\ReferralSetting::first();
        return response()->json([
            'success' => true, 
            'total_earned' => $totalEarned, 
            'referrals' => $referrals,
            'settings' => $settings
        ]);
    }
}
