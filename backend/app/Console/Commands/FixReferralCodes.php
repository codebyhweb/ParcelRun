<?php

namespace App\Console\Commands;

use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;

#[Signature('app:fix-referral-codes')]
#[Description('Command description')]
class FixReferralCodes extends Command
{
    /**
     * Execute the console command.
     */
    public function handle()
    {
        $users = \App\Models\User::all();
        $count = 0;
        foreach ($users as $u) {
            if (empty($u->referral_code)) {
                $u->referral_code = strtoupper(\Illuminate\Support\Str::random(7));
                $u->save();
                $count++;
            }
        }
        $this->info("Generated codes for $count users.");
    }
}
