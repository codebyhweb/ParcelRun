<?php
require 'vendor/autoload.php';
$app = require_once 'bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

try {
    $exists = Schema::hasTable('rides');
    echo "Table 'rides' exists: " . ($exists ? 'Yes' : 'No') . "\n";
    
    $migrations = DB::table('migrations')->pluck('migration');
    echo "Completed Migrations:\n";
    foreach ($migrations as $m) {
        echo "- $m\n";
    }
} catch (\Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
}
