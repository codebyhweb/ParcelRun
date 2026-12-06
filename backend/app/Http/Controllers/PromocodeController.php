<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Promocode;

class PromocodeController extends Controller
{
    public function index()
    {
        return response()->json([
            'success' => true,
            'promocodes' => Promocode::where('is_active', true)->get()
        ]);
    }

    public function apply(Request $request)
    {
        $request->validate([
            'code' => 'required|string'
        ]);

        $promo = Promocode::where('code', $request->code)->where('is_active', true)->first();

        if (!$promo) {
            return response()->json(['success' => false, 'message' => 'Invalid or expired promocode'], 400);
        }

        return response()->json([
            'success' => true,
            'message' => 'Promocode applied successfully',
            'discount' => $promo
        ]);
    }
}
