<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

class RewardController extends Controller
{
    public function index(Request $request)
    {
        // For now, mock user rewards as it's not fully defined in DB requirements beyond the mockup.
        return response()->json([
            'success' => true,
            'rewards' => [
                'points' => 3125,
                'tier' => 'Platinum',
                'points_expiring' => 'Dec 25, 2026',
                'description' => 'Complete 20 more rides by Dec 30 to reach Platinum Status'
            ]
        ]);
    }
}
