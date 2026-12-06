<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;

#[Fillable(['user_id', 'vehicle_model', 'license_plate', 'license_number', 'status', 'is_online', 'current_location_lat', 'current_location_lng', 'vehicle_year', 'vehicle_doors', 'has_ac', 'national_id_path', 'lasdri_card_path', 'background_check_status', 'proof_of_ownership_path', 'insurance_path', 'roadworthiness_path', 'hackney_permit_path'])]
class Driver extends Model
{
    use HasUuids, HasFactory;

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
