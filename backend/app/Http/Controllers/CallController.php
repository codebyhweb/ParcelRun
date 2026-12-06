<?php

namespace App\Http\Controllers;

use App\Models\Call;
use App\Models\Ride;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class CallController extends Controller
{
    /**
     * Initiate a call to the other party in a ride.
     */
    public function initiate(Request $request)
    {
        $request->validate([
            'ride_id' => 'required|string|exists:rides,id',
            'offer_sdp' => 'nullable|string',
            'ice_candidates' => 'nullable|array',
        ]);

        $user = $request->user();
        $ride = Ride::findOrFail($request->ride_id);

        // Determine receiver
        $receiverId = ($ride->rider_id === $user->id) ? $ride->driver_id : $ride->rider_id;
        if (!$receiverId) {
            return response()->json(['success' => false, 'message' => 'No other party in this ride'], 400);
        }

        // End any existing ringing calls for this ride
        Call::where('ride_id', $request->ride_id)
            ->where('status', 'ringing')
            ->update(['status' => 'missed']);

        $call = Call::create([
            'id' => (string) Str::uuid(),
            'ride_id' => $request->ride_id,
            'caller_id' => $user->id,
            'receiver_id' => $receiverId,
            'status' => 'ringing',
            'offer_sdp' => $request->offer_sdp,
            'ice_candidates' => $request->ice_candidates,
            'started_at' => now(),
        ]);

        return response()->json([
            'success' => true,
            'call' => $call->load(['caller:id,first_name,last_name,phone', 'receiver:id,first_name,last_name,phone']),
        ]);
    }

    /**
     * Check for pending incoming calls (polled by receiver).
     */
    public function pending(Request $request)
    {
        $user = $request->user();
        $call = Call::where('receiver_id', $user->id)
            ->where('status', 'ringing')
            ->with(['caller:id,first_name,last_name,phone', 'ride:id,pickup_name,destination_name'])
            ->latest()
            ->first();

        return response()->json([
            'success' => true,
            'call' => $call,
        ]);
    }

    /**
     * Accept an incoming call.
     */
    public function accept(Request $request, $id)
    {
        $request->validate([
            'answer_sdp' => 'nullable|string',
            'ice_candidates' => 'nullable|array',
        ]);

        $call = Call::where('id', $id)
            ->where('receiver_id', $request->user()->id)
            ->where('status', 'ringing')
            ->firstOrFail();

        $call->update([
            'status' => 'active',
            'answer_sdp' => $request->answer_sdp,
            'ice_candidates' => $request->ice_candidates ?? $call->ice_candidates,
        ]);

        return response()->json([
            'success' => true,
            'call' => $call->load(['caller:id,first_name,last_name,phone']),
        ]);
    }

    /**
     * Decline an incoming call.
     */
    public function decline($id)
    {
        $call = Call::where('id', $id)
            ->where('status', 'ringing')
            ->firstOrFail();

        $call->update(['status' => 'declined', 'ended_at' => now()]);

        return response()->json(['success' => true]);
    }

    /**
     * Exchange WebRTC signaling data (SDP / ICE).
     */
    public function signal(Request $request, $id)
    {
        $request->validate([
            'offer_sdp' => 'nullable|string',
            'answer_sdp' => 'nullable|string',
            'ice_candidates' => 'nullable|array',
        ]);

        $call = Call::where('id', $id)
            ->whereIn('status', ['ringing', 'active'])
            ->firstOrFail();

        $data = [];
        if ($request->has('offer_sdp')) $data['offer_sdp'] = $request->offer_sdp;
        if ($request->has('answer_sdp')) $data['answer_sdp'] = $request->answer_sdp;
        if ($request->has('ice_candidates')) $data['ice_candidates'] = $request->ice_candidates;
        $call->update($data);

        return response()->json([
            'success' => true,
            'call' => $call,
        ]);
    }

    /**
     * End an active call.
     */
    public function end($id)
    {
        $call = Call::where('id', $id)
            ->whereIn('status', ['ringing', 'active'])
            ->firstOrFail();

        $call->update(['status' => 'ended', 'ended_at' => now()]);

        $duration = $call->started_at ? now()->diffInSeconds($call->started_at) : 0;

        return response()->json([
            'success' => true,
            'duration' => $duration,
        ]);
    }

    /**
     * Get call status (polled by caller while ringing).
     */
    public function status($id)
    {
        $call = Call::with(['caller:id,first_name,last_name,phone'])->findOrFail($id);

        return response()->json([
            'success' => true,
            'call' => $call,
        ]);
    }
}
