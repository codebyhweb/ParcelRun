<?php

namespace App\Http\Controllers;

use App\Models\Ride;
use App\Models\ChatMessage;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class ChatController extends Controller
{
    /**
     * Get all messages for a specific ride.
     */
    public function index(Request $request, $rideId)
    {
        $ride = Ride::findOrFail($rideId);
        $user = $request->user();

        // Security: Only the assigned rider or driver can see the chat
        if ($ride->rider_id !== $user->id && $ride->driver_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Unauthorized access to chat'], 403);
        }

        $messages = ChatMessage::where('ride_id', $rideId)
            ->with(['sender:id,first_name,last_name'])
            ->orderBy('created_at', 'asc')
            ->get();

        // Mark unread messages as read
        ChatMessage::where('ride_id', $rideId)
            ->where('sender_id', '!=', $user->id)
            ->where('is_read', false)
            ->update(['is_read' => true]);

        return response()->json([
            'success' => true,
            'messages' => $messages,
        ]);
    }

    /**
     * Send a new message.
     */
    public function store(Request $request, $rideId)
    {
        $request->validate([
            'message' => 'required|string|max:1000',
        ]);

        $ride = Ride::findOrFail($rideId);
        $user = $request->user();

        // Security: Only the assigned rider or driver can send messages
        if ($ride->rider_id !== $user->id && $ride->driver_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Unauthorized to send message'], 403);
        }

        $message = ChatMessage::create([
            'ride_id' => $rideId,
            'sender_id' => $user->id,
            'message' => $request->message,
            'is_read' => false,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Message sent successfully',
            'data' => $message->load(['sender:id,first_name,last_name']),
        ]);
    }
}
