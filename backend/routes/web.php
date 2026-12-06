<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

// Landing Pages
Route::view('/why-choose-us', 'pages.why-choose-us');

Route::get('/paystack/callback', function (\Illuminate\Http\Request $request) {
    return "<h2>Payment completed! You can close this window to return to the app.</h2>";
});
Route::view('/ride', 'pages.ride');
Route::view('/interstate', 'pages.interstate');
Route::view('/about', 'pages.about');
Route::view('/drive', 'pages.drive');
Route::view('/faq', 'pages.faq');
Route::view('/contact', 'pages.contact');
Route::view('/terms', 'pages.terms');
Route::view('/privacy', 'pages.privacy');
Route::view('/safety', 'pages.safety');

// Admin Routes
Route::prefix('admin')->group(function () {
    Route::get('/login', 'App\Http\Controllers\AdminWebController@showLoginForm')->name('admin.login');
    Route::post('/login', 'App\Http\Controllers\AdminWebController@login')->name('admin.login.post');
    Route::post('/logout', 'App\Http\Controllers\AdminWebController@logout')->name('admin.logout');

    Route::middleware(['auth:admin'])->group(function () {
        Route::get('/dashboard', 'App\Http\Controllers\AdminWebController@dashboard')->name('admin.dashboard');

        // Users Management
        Route::get('/users', 'App\Http\Controllers\AdminWebController@usersIndex')->name('admin.users.index');
        Route::get('/users/create', 'App\Http\Controllers\AdminWebController@usersCreate')->name('admin.users.create');
        Route::post('/users', 'App\Http\Controllers\AdminWebController@usersStore')->name('admin.users.store');
        Route::get('/users/{user}', 'App\Http\Controllers\AdminWebController@usersShow')->name('admin.users.show');
        Route::get('/users/{user}/edit', 'App\Http\Controllers\AdminWebController@usersEdit')->name('admin.users.edit');
        Route::put('/users/{user}', 'App\Http\Controllers\AdminWebController@usersUpdate')->name('admin.users.update');
        Route::delete('/users/{user}', 'App\Http\Controllers\AdminWebController@usersDestroy')->name('admin.users.destroy');

        // Riders Management
        Route::resource('riders', 'App\Http\Controllers\AdminRiderController')->names('admin.riders');

        Route::get('/otps', 'App\Http\Controllers\AdminWebController@otpIndex')->name('admin.otps.index');
        Route::get('/otps/test-sms', 'App\Http\Controllers\AdminWebController@smsTest')->name('admin.otps.test-sms');
        Route::post('/otps/test-sms', 'App\Http\Controllers\AdminWebController@smsTestSend')->name('admin.otps.test-sms.send');

        // Drivers Management
        Route::resource('drivers', 'App\Http\Controllers\AdminDriverController')->names('admin.drivers');
        Route::post('/drivers/{driver}/approve', 'App\Http\Controllers\AdminDriverController@approve')->name('admin.drivers.approve');

        // Transport Management
        Route::get('/transport', 'App\Http\Controllers\TransportController@index')->name('admin.transport.index');
        Route::post('/transport/company', 'App\Http\Controllers\TransportController@storeCompany')->name('admin.transport.company.store');
        Route::post('/transport/company/{company}/route', 'App\Http\Controllers\TransportController@storeRoute')->name('admin.transport.route.store');
        Route::post('/transport/route/{route}/schedule', 'App\Http\Controllers\TransportController@storeSchedule')->name('admin.transport.schedule.store');
        Route::delete('/transport/company/{company}', 'App\Http\Controllers\TransportController@destroyCompany')->name('admin.transport.company.destroy');
        Route::delete('/transport/route/{route}', 'App\Http\Controllers\TransportController@destroyRoute')->name('admin.transport.route.destroy');
        Route::delete('/transport/schedule/{schedule}', 'App\Http\Controllers\TransportController@destroySchedule')->name('admin.transport.schedule.destroy');

        // Financials & Settings
        Route::get('/transactions', 'App\Http\Controllers\TransactionController@index')->name('admin.transactions.index');
        Route::get('/settings', 'App\Http\Controllers\TransactionController@settings')->name('admin.settings');
        Route::post('/settings', 'App\Http\Controllers\TransactionController@updateSettings')->name('admin.settings.update');
    });
});

// Secure System Migration URL (for cPanel without terminal)
Route::withoutMiddleware('web')->group(function () {
    Route::get('/system/migrate', function () {
    $key = request('key');
    if ($key !== env('MIGRATE_KEY')) {
        return response('Unauthorized Access', 403);
    }

    $fresh = request('fresh');

    try {
        // Reconcile any renamed migration files so Laravel doesn't try to re-run them
        $renames = [
            '2026_04_03_000000_create_chat_messages_table' => '2026_04_03_092000_create_chat_messages_table',
        ];

        foreach ($renames as $oldName => $newName) {
            $exists = \Illuminate\Support\Facades\DB::table('migrations')->where('migration', $oldName)->exists();
            $alreadyMapped = \Illuminate\Support\Facades\DB::table('migrations')->where('migration', $newName)->exists();
            if ($exists && !$alreadyMapped) {
                \Illuminate\Support\Facades\DB::table('migrations')->where('migration', $oldName)->update(['migration' => $newName]);
            }
        }

        if ($fresh === 'true') {
            \Illuminate\Support\Facades\Artisan::call('migrate:fresh', ['--force' => true]);
            return "Fresh Migration Successful: " . \Illuminate\Support\Facades\Artisan::output();
        } else {
            \Illuminate\Support\Facades\Artisan::call('migrate', ['--force' => true]);
            return "Migration Successful: " . \Illuminate\Support\Facades\Artisan::output();
        }
    } catch (\Exception $e) {
        return "Migration Failed: " . $e->getMessage();
    }
});

Route::get('/system/seed', function () {
    $key = request('key');
    if ($key !== env('MIGRATE_KEY')) {
        return response('Unauthorized Access', 403);
    }

    try {
        \Illuminate\Support\Facades\Artisan::call('db:seed', ['--force' => true]);
        return "Seeding Successful: " . \Illuminate\Support\Facades\Artisan::output();
    } catch (\Exception $e) {
        return "Seeding Failed: " . $e->getMessage();
    }
});

Route::get('/system/reset', function () {
    $key = request('key');
    if ($key !== env('MIGRATE_KEY')) {
        return response('Unauthorized Access', 403);
    }

    // Extend PHP execution time for large migrations on shared hosting
    set_time_limit(300);

    // Clear opcache so updated migration files are used, not stale compiled versions
    if (function_exists('opcache_reset')) {
        opcache_reset();
    }

    try {
        \Illuminate\Support\Facades\Artisan::call('migrate:fresh', ['--seed' => true, '--force' => true]);
        $output = \Illuminate\Support\Facades\Artisan::output();

        // Switch session driver to array so Laravel doesn't try to write
        // to the DB sessions table at request teardown (it was just re-created fresh)
        config(['session.driver' => 'array']);

        return "Platform Reset Successful:<br>" . nl2br($output);
    } catch (\Exception $e) {
        config(['session.driver' => 'array']);
        return "Platform Reset Failed: " . $e->getMessage();
    }
});
Route::get('/system/optimize', function () {
    $key = request('key');
    if ($key !== env('MIGRATE_KEY')) {
        return response('Unauthorized Access', 403);
    }

    try {
        \Illuminate\Support\Facades\Artisan::call('optimize:clear');
        return "System Optimized: " . \Illuminate\Support\Facades\Artisan::output();
    } catch (\Exception $e) {
        return "Optimization Failed: " . $e->getMessage();
    }
});

Route::get('/temp/seed', function () {
    try {
        \Illuminate\Support\Facades\Artisan::call('db:seed', ['--class' => 'StateLgaSeeder', '--force' => true]);
        $output1 = \Illuminate\Support\Facades\Artisan::output();
        \Illuminate\Support\Facades\Artisan::call('db:seed', ['--class' => 'TransportCompanySeeder', '--force' => true]);
        $output2 = \Illuminate\Support\Facades\Artisan::output();
        return "Seeding Successful:<br>" . nl2br($output1) . "<br>" . nl2br($output2);
    } catch (\Exception $e) {
        return "Seeding Failed: " . $e->getMessage();
    }
});

});

