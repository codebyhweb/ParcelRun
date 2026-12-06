<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;

#[Fillable([
    'rider_id', 'driver_id', 'pickup_name', 'pickup_lat', 'pickup_lng',
    'destination_name', 'destination_lat', 'destination_lng',
    'status', 'fare', 'distance', 'duration', 'ride_otp', 'started_at', 'completed_at', 'vehicle_category', 'payment_method'
])]
class Ride extends Model
{
    use HasUuids, HasFactory;

    public function rider(): BelongsTo
    {
        return $this->belongsTo(User::class, 'rider_id');
    }

    public function driver(): BelongsTo
    {
        return $this->belongsTo(User::class, 'driver_id');
    }
}
