<?php
use App\Models\User;

$users = User::all();
foreach ($users as $u) {
    echo "ID: " . $u->id . " - Code: '" . $u->referral_code . "'\n";
    if (empty($u->referral_code)) {
        $u->referral_code = strtoupper(\Illuminate\Support\Str::random(7));
        $u->save();
        echo " -> Updated to: " . $u->referral_code . "\n";
    }
}

