<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

class LocationController extends Controller
{
    public function getStates()
    {
        $states = \Illuminate\Support\Facades\DB::table('states')->orderBy('name')->get();
        return response()->json([
            'success' => true,
            'data' => $states
        ]);
    }
}
