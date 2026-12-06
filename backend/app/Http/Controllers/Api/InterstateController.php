<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\TransportCompany;
use App\Models\BusRoute;
use App\Models\BusSchedule;
use App\Models\SeatBooking;

class InterstateController extends Controller
{
    public function getCompanies()
    {
        return response()->json(['success' => true, 'companies' => TransportCompany::all()]);
    }

    public function searchRoutes(Request $request)
    {
        $request->validate(['origin' => 'required', 'destination' => 'required', 'date' => 'required|date']);
        $schedules = BusSchedule::with('route.company')
            ->whereDate('departure_date', $request->date)
            ->whereHas('route', function($q) use ($request) {
                $q->where('origin', $request->origin)->where('destination', $request->destination);
            })->get();
        return response()->json(['success' => true, 'schedules' => $schedules]);
    }

    public function bookSeat(Request $request)
    {
        $request->validate([
            'bus_schedule_id' => 'required|exists:bus_schedules,id', 
            'seat_numbers' => 'required|array', 
            'passenger_name' => 'required|string',
            'passenger_phone' => 'required|string',
            'next_of_kin_phone' => 'required|string',
            'amount' => 'required|numeric',
            'payment_method' => 'required|string',
        ]);

        return \Illuminate\Support\Facades\DB::transaction(function () use ($request) {
            $user = $request->user();
            $schedule = BusSchedule::with('route.company')->findOrFail($request->bus_schedule_id);
            $totalAmount = $request->amount;

            if ($request->payment_method === 'wallet') {
                $wallet = \App\Models\Wallet::where('user_id', $user->id)->lockForUpdate()->first();
                if (!$wallet) {
                    $wallet = \App\Models\Wallet::create(['user_id' => $user->id, 'balance' => 0, 'currency' => 'NGN']);
                }

                if ($wallet->balance < $totalAmount) {
                    return response()->json(['success' => false, 'message' => 'Insufficient wallet balance. Please fund your wallet.'], 400);
                }

                $balanceBefore = $wallet->balance;
                $wallet->balance -= $totalAmount;
                $wallet->save();

                $companyName = $schedule->route && $schedule->route->company ? $schedule->route->company->name : 'Bus Company';
                \App\Models\Transaction::create([
                    'user_id' => $user->id,
                    'type' => 'debit',
                    'amount' => $totalAmount,
                    'balance_before' => $balanceBefore,
                    'balance_after' => $wallet->balance,
                    'status' => 'completed',
                    'description' => "Interstate Ticket - {$companyName} (" . implode(', ', $request->seat_numbers) . ")",
                    'reference' => 'TKT-PAY-' . strtoupper(uniqid())
                ]);
            }
            
            $booking = SeatBooking::create([
                'user_id' => $user->id, 
                'bus_schedule_id' => $schedule->id,
                'seat_numbers' => $request->seat_numbers, 
                'pickup_option' => $request->pickup_option ?? 'Park',
                'passenger_name' => $request->passenger_name, 
                'passenger_phone' => $request->passenger_phone,
                'next_of_kin_phone' => $request->next_of_kin_phone,
                'total_amount' => $totalAmount,
                'status' => 'confirmed', 
                'ticket_qr_code' => 'TKT-'.strtoupper(uniqid())
            ]);

            $existingBooked = $schedule->booked_seat_numbers ?? [];
            $schedule->booked_seat_numbers = array_merge($existingBooked, $request->seat_numbers);
            $schedule->available_seats -= count($request->seat_numbers);
            $schedule->save();
            
            return response()->json(['success' => true, 'booking' => $booking]);
        });
    }

    public function getBookings(Request $request)
    {
        $bookings = SeatBooking::with(['schedule.route.company'])
            ->where('user_id', $request->user()->id)
            ->orderBy('created_at', 'desc')
            ->get();
        return response()->json(['success' => true, 'bookings' => $bookings]);
    }
}
