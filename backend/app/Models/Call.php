<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Model;

#[Fillable([
    'ride_id', 'caller_id', 'receiver_id', 'status',
    'offer_sdp', 'answer_sdp', 'ice_candidates',
    'started_at', 'ended_at',
])]
class Call extends Model
{
    protected $keyType = 'string';
    public $incrementing = false;
    protected $casts = [
        'ice_candidates' => 'array',
        'started_at' => 'datetime',
        'ended_at' => 'datetime',
    ];

    public function ride(): BelongsTo
    {
        return $this->belongsTo(Ride::class);
    }

    public function caller(): BelongsTo
    {
        return $this->belongsTo(User::class, 'caller_id');
    }

    public function receiver(): BelongsTo
    {
        return $this->belongsTo(User::class, 'receiver_id');
    }
}
