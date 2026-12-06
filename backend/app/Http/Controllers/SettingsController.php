<?php

namespace App\Http\Controllers;

use App\Models\Setting;
use Illuminate\Http\Request;

class SettingsController extends Controller
{
    /**
     * Get a specific legal or informational page by slug.
     */
    public function getLegalPage($page)
    {
        $allowedPages = ['privacy_policy', 'terms_and_conditions', 'about_us', 'legal', 'disclaimer'];
        
        if (!in_array($page, $allowedPages)) {
            return response()->json(['success' => false, 'message' => 'Page not found'], 404);
        }

        $content = Setting::get($page, 'Content for ' . str_replace('_', ' ', $page) . ' is not set yet.');

        return response()->json([
            'success' => true,
            'title' => ucwords(str_replace('_', ' ', $page)),
            'content' => $content
        ]);
    }
}
