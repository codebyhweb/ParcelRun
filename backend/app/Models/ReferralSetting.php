<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ReferralSetting extends Model
{
    protected $fillable = ['reward_type', 'reward_amount', 'trigger_event', 'is_active'];
}
