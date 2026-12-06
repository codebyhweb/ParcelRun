<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class BillPurchase extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id', 'service_type', 'provider', 'target_number', 
        'amount', 'status', 'reference', 'token'
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
