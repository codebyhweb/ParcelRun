<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
use App\Models\Wallet;

class AdminRiderController extends Controller
{
    /**
     * List all riders.
     */
    public function index(Request $request)
    {
        $query = User::where('user_type', 'rider');

        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function($q) use ($search) {
                $q->where('first_name', 'like', "%{$search}%")
                  ->orWhere('last_name', 'like', "%{$search}%")
                  ->orWhere('email', 'like', "%{$search}%")
                  ->orWhere('phone', 'like', "%{$search}%");
            });
        }

        if ($request->filled('status')) {
            if ($request->status === 'deleted') {
                $query->onlyTrashed();
            } else {
                $query->where('status', $request->status);
            }
        }

        $riders = $query->orderBy('created_at', 'desc')->paginate(20)->withQueryString();
        
        return view('admin.riders.index', compact('riders'));
    }

    /**
     * Show form to create rider.
     */
    public function create()
    {
        return view('admin.riders.create');
    }

    /**
     * Store a new rider.
     */
    public function store(Request $request)
    {
        $request->validate([
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'phone' => 'required|string|max:20|unique:users,phone',
            'password' => 'required|string|min:8',
        ]);

        $user = User::create([
            'first_name' => $request->first_name,
            'last_name' => $request->last_name,
            'email' => $request->email,
            'phone' => $request->phone,
            'user_type' => 'rider',
            'password' => Hash::make($request->password),
            'status' => 'active',
        ]);

        Wallet::create([
            'user_id' => $user->id,
            'balance' => 0.00
        ]);

        return redirect()->route('admin.riders.index')->with('success', 'Rider created successfully!');
    }

    /**
     * Show rider details.
     */
    public function show(User $rider)
    {
        abort_if($rider->user_type !== 'rider', 404);
        $rider->load(['wallet', 'rides', 'transactions']);
        return view('admin.riders.show', compact('rider'));
    }

    /**
     * Show form to edit rider.
     */
    public function edit(User $rider)
    {
        abort_if($rider->user_type !== 'rider', 404);
        return view('admin.riders.edit', compact('rider'));
    }

    /**
     * Update an existing rider.
     */
    public function update(Request $request, User $rider)
    {
        abort_if($rider->user_type !== 'rider', 404);

        $request->validate([
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email,' . $rider->id,
            'phone' => 'required|string|max:20|unique:users,phone,' . $rider->id,
            'status' => 'required|in:active,inactive,suspended,deleted',
            'password' => 'nullable|string|min:8',
        ]);

        $rider->first_name = $request->first_name;
        $rider->last_name = $request->last_name;
        $rider->email = $request->email;
        $rider->phone = $request->phone;
        $rider->status = $request->status;

        if ($request->filled('password')) {
            $rider->password = Hash::make($request->password);
        }

        $rider->save();

        if ($rider->status === 'deleted' && !$rider->trashed()) {
            $rider->delete();
        } elseif ($rider->status !== 'deleted' && $rider->trashed()) {
            $rider->restore();
        }

        return redirect()->route('admin.riders.index')->with('success', 'Rider updated successfully!');
    }

    /**
     * Soft delete rider.
     */
    public function destroy(User $rider)
    {
        abort_if($rider->user_type !== 'rider', 404);
        $rider->status = 'deleted';
        $rider->save();
        $rider->delete();

        return redirect()->route('admin.riders.index')->with('success', 'Rider deleted successfully!');
    }
}
