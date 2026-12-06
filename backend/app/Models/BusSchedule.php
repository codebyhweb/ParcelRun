<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class BusSchedule extends Model
{
    use HasFactory;

    protected $fillable = [
        'bus_route_id', 'departure_date', 'departure_time', 
        'time_of_day', 'available_seats', 'booked_seat_numbers'
    ];

    protected $casts = [
        'booked_seat_numbers' => 'array'
    ];

    public function route()
    {
        return $this->belongsTo(BusRoute::class, 'bus_route_id');
    }
}
