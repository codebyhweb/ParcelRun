<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class UserPreference extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id', 'push_notifications', 'email_notifications', 'promo_alerts',
        'language', 'currency', 'emergency_contacts'
    ];

    protected $casts = [
        'push_notifications' => 'boolean',
        'email_notifications' => 'boolean',
        'promo_alerts' => 'boolean',
        'emergency_contacts' => 'array'
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
