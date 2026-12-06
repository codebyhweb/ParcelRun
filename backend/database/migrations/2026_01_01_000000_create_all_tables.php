<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // -------------------------------------------------------
        // 1. USERS (base table — everything else references this)
        // -------------------------------------------------------
        Schema::create('users', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('first_name')->nullable();
            $table->string('last_name')->nullable();
            $table->string('phone')->unique()->index();
            $table->string('email')->unique()->nullable();
            $table->timestamp('email_verified_at')->nullable();
            $table->string('password')->nullable();
            $table->enum('user_type', ['rider', 'driver', 'admin'])->default('rider');
            $table->string('otp_code')->nullable();
            $table->timestamp('otp_expires_at')->nullable();
            $table->string('api_token', 80)->unique()->nullable();
            $table->string('referral_code')->unique()->nullable();
            $table->uuid('referred_by')->nullable();
            $table->date('date_of_birth')->nullable();
            $table->enum('status', ['active', 'inactive', 'suspended', 'deleted'])->default('active');
            $table->string('transaction_pin')->nullable();
            $table->rememberToken();
            $table->softDeletes();
            $table->timestamps();
        });

        Schema::create('password_reset_tokens', function (Blueprint $table) {
            $table->string('email')->primary();
            $table->string('token');
            $table->timestamp('created_at')->nullable();
        });

        Schema::create('sessions', function (Blueprint $table) {
            $table->string('id')->primary();
            $table->uuid('user_id')->nullable()->index();
            $table->string('ip_address', 45)->nullable();
            $table->text('user_agent')->nullable();
            $table->longText('payload');
            $table->integer('last_activity')->index();
        });

        // -------------------------------------------------------
        // 2. ADMINS
        // -------------------------------------------------------
        Schema::create('admins', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('name');
            $table->string('email')->unique();
            $table->string('password');
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 3. DRIVERS
        // -------------------------------------------------------
        Schema::create('drivers', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained('users')->onDelete('cascade');
            $table->string('vehicle_model')->nullable();
            $table->string('vehicle_number')->nullable();
            $table->string('license_number')->nullable();
            $table->enum('status', ['active', 'inactive', 'pending'])->default('pending');
            $table->decimal('current_location_lat', 10, 8)->nullable();
            $table->decimal('current_location_lng', 11, 8)->nullable();
            $table->boolean('is_online')->default(false);
            // Uber-style verification fields
            $table->integer('vehicle_year')->nullable();
            $table->integer('vehicle_doors')->default(4);
            $table->boolean('has_ac')->default(true);
            $table->string('national_id_path')->nullable();
            $table->string('lasdri_card_path')->nullable();
            $table->enum('background_check_status', ['pending', 'passed', 'failed'])->default('pending');
            $table->string('proof_of_ownership_path')->nullable();
            $table->string('insurance_path')->nullable();
            $table->string('roadworthiness_path')->nullable();
            $table->string('hackney_permit_path')->nullable();
            // Bank details
            $table->string('bank_name')->nullable();
            $table->string('account_number')->nullable();
            $table->string('account_name')->nullable();
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 4. RIDERS
        // -------------------------------------------------------
        Schema::create('riders', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained('users')->onDelete('cascade');
            $table->float('rating')->default(5.0);
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 5. RIDES
        // -------------------------------------------------------
        Schema::create('rides', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('rider_id')->constrained('users')->onDelete('cascade');
            $table->foreignUuid('driver_id')->nullable()->constrained('users')->onDelete('set null');
            $table->string('pickup_name');
            $table->decimal('pickup_lat', 10, 8);
            $table->decimal('pickup_lng', 11, 8);
            $table->string('destination_name');
            $table->decimal('destination_lat', 10, 8);
            $table->decimal('destination_lng', 11, 8);
            $table->enum('status', ['pending', 'accepted', 'ongoing', 'completed', 'cancelled'])->default('pending');
            $table->decimal('fare', 10, 2)->nullable();
            $table->float('distance')->nullable();
            $table->integer('duration')->nullable();
            $table->string('ride_otp', 4)->nullable();
            $table->timestamp('started_at')->nullable();
            $table->timestamp('completed_at')->nullable();
            $table->enum('payment_method', ['wallet', 'bank_transfer', 'cash'])->default('wallet');
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 6. WALLETS & TRANSACTIONS
        // -------------------------------------------------------
        Schema::create('wallets', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained('users')->onDelete('cascade');
            $table->decimal('balance', 15, 2)->default(0.00);
            $table->decimal('referral_balance', 15, 2)->default(0.00);
            $table->string('currency')->default('NGN');
            $table->string('paystack_customer_code')->nullable();
            $table->string('paystack_account_number')->nullable();
            $table->string('paystack_bank_name')->nullable();
            $table->timestamps();
        });

        Schema::create('transactions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained('users')->onDelete('cascade');
            $table->enum('type', ['credit', 'debit']);
            $table->decimal('amount', 15, 2);
            $table->decimal('balance_before', 15, 2)->default(0.00);
            $table->decimal('balance_after', 15, 2)->default(0.00);
            $table->enum('status', ['pending', 'completed', 'failed'])->default('pending');
            $table->string('description')->nullable();
            $table->string('reference')->unique()->nullable();
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 7. ADDRESSES & PAYMENT METHODS
        // -------------------------------------------------------
        Schema::create('addresses', function (Blueprint $table) {
            $table->id();
            $table->foreignUuid('user_id')->constrained('users')->onDelete('cascade');
            $table->string('type')->default('other');
            $table->string('name')->nullable();
            $table->string('address');
            $table->decimal('latitude', 10, 8)->nullable();
            $table->decimal('longitude', 11, 8)->nullable();
            $table->boolean('is_default')->default(false);
            $table->timestamps();
        });

        Schema::create('payment_methods', function (Blueprint $table) {
            $table->id();
            $table->foreignUuid('user_id')->constrained('users')->onDelete('cascade');
            $table->string('type');
            $table->string('card_number_last_four')->nullable();
            $table->string('card_name')->nullable();
            $table->string('expiry_date')->nullable();
            $table->boolean('is_connected')->default(true);
            $table->boolean('is_default')->default(false);
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 8. PACKAGES & RIDE PACKAGES
        // -------------------------------------------------------
        Schema::create('packages', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->integer('total_rides');
            $table->decimal('price', 10, 2);
            $table->integer('discount_percentage')->default(0);
            $table->integer('valid_days')->default(30);
            $table->timestamps();
        });

        Schema::create('ride_packages', function (Blueprint $table) {
            $table->id();
            $table->foreignUuid('user_id')->constrained('users')->onDelete('cascade');
            $table->foreignId('package_id')->constrained('packages')->onDelete('cascade');
            $table->integer('rides_remaining');
            $table->dateTime('valid_until');
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 9. PROMOCODES
        // -------------------------------------------------------
        Schema::create('promocodes', function (Blueprint $table) {
            $table->id();
            $table->string('code')->unique();
            $table->string('discount_type')->default('percentage');
            $table->decimal('discount_amount', 10, 2);
            $table->decimal('min_ride_amount', 10, 2)->nullable();
            $table->dateTime('expiration_date')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 10. TRANSPORT (Interstate)
        // -------------------------------------------------------
        Schema::create('transport_companies', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('logo')->nullable();
            $table->decimal('rating', 3, 1)->default(0.0);
            $table->integer('reviews_count')->default(0);
            $table->boolean('is_verified')->default(false);
            $table->timestamps();
        });

        Schema::create('bus_routes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('transport_company_id')->constrained('transport_companies')->cascadeOnDelete();
            $table->string('origin');
            $table->string('destination');
            $table->decimal('price', 10, 2);
            $table->string('bus_type');
            $table->integer('total_seats');
            $table->timestamps();
        });

        Schema::create('bus_schedules', function (Blueprint $table) {
            $table->id();
            $table->foreignId('bus_route_id')->constrained('bus_routes')->cascadeOnDelete();
            $table->date('departure_date');
            $table->time('departure_time');
            $table->string('time_of_day');
            $table->integer('available_seats');
            $table->json('booked_seat_numbers')->nullable();
            $table->timestamps();
        });

        Schema::create('seat_bookings', function (Blueprint $table) {
            $table->id();
            $table->foreignUuid('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('bus_schedule_id')->constrained('bus_schedules')->cascadeOnDelete();
            $table->json('seat_numbers');
            $table->string('pickup_option');
            $table->string('passenger_name');
            $table->string('passenger_phone');
            $table->string('next_of_kin_phone')->nullable();
            $table->string('passenger_nin')->nullable();
            $table->decimal('total_amount', 12, 2);
            $table->string('status')->default('confirmed');
            $table->string('ticket_qr_code')->nullable();
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 11. BILLS
        // -------------------------------------------------------
        Schema::create('bill_purchases', function (Blueprint $table) {
            $table->id();
            $table->foreignUuid('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('service_type');
            $table->string('provider');
            $table->string('target_number');
            $table->decimal('amount', 10, 2);
            $table->string('status')->default('successful');
            $table->string('reference')->unique();
            $table->string('token')->nullable();
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 12. REFERRALS & REFERRAL SETTINGS
        // -------------------------------------------------------
        Schema::create('referrals', function (Blueprint $table) {
            $table->id();
            $table->foreignUuid('referrer_id')->constrained('users')->cascadeOnDelete();
            $table->foreignUuid('referred_id')->constrained('users')->cascadeOnDelete();
            $table->decimal('bonus_earned', 8, 2)->default(0);
            $table->boolean('is_rewarded')->default(false);
            $table->timestamps();
        });

        Schema::create('referral_settings', function (Blueprint $table) {
            $table->id();
            $table->enum('reward_type', ['fixed', 'percent'])->default('fixed');
            $table->decimal('reward_amount', 15, 2)->default(500.00);
            $table->enum('trigger_event', ['signup', 'first_deposit', 'per_ride'])->default('first_deposit');
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 13. USER PREFERENCES
        // -------------------------------------------------------
        Schema::create('user_preferences', function (Blueprint $table) {
            $table->id();
            $table->foreignUuid('user_id')->constrained('users')->cascadeOnDelete();
            $table->boolean('push_notifications')->default(true);
            $table->boolean('email_promos')->default(false);
            $table->boolean('email_notifications')->default(true);
            $table->boolean('promo_alerts')->default(true);
            $table->boolean('location_services')->default(true);
            $table->string('language')->default('English');
            $table->string('currency')->default('NGN');
            $table->json('emergency_contacts')->nullable();
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 14. CHAT MESSAGES (no FK constraints — avoids InnoDB UUID FK issues on cPanel)
        // -------------------------------------------------------
        Schema::create('chat_messages', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('ride_id')->index();
            $table->uuid('sender_id')->index();
            $table->text('message');
            $table->boolean('is_read')->default(false);
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 15. SETTINGS
        // -------------------------------------------------------
        Schema::create('settings', function (Blueprint $table) {
            $table->id();
            $table->string('key')->unique();
            $table->text('value')->nullable();
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 16. STATES & LGAS (for interstate location)
        // -------------------------------------------------------
        Schema::create('states', function (Blueprint $table) {
            $table->id();
            $table->string('name')->unique();
            $table->timestamps();
        });

        Schema::create('lgas', function (Blueprint $table) {
            $table->id();
            $table->foreignId('state_id')->constrained('states')->cascadeOnDelete();
            $table->string('name');
            $table->timestamps();
        });

        // -------------------------------------------------------
        // 17. CACHE & JOBS (Laravel defaults)
        // -------------------------------------------------------
        Schema::create('cache', function (Blueprint $table) {
            $table->string('key')->primary();
            $table->mediumText('value');
            $table->integer('expiration');
        });

        Schema::create('cache_locks', function (Blueprint $table) {
            $table->string('key')->primary();
            $table->string('owner');
            $table->integer('expiration');
        });

        Schema::create('jobs', function (Blueprint $table) {
            $table->id();
            $table->string('queue')->index();
            $table->longText('payload');
            $table->unsignedTinyInteger('attempts');
            $table->unsignedInteger('reserved_at')->nullable();
            $table->unsignedInteger('available_at');
            $table->unsignedInteger('created_at');
        });

        Schema::create('job_batches', function (Blueprint $table) {
            $table->string('id')->primary();
            $table->string('name');
            $table->integer('total_jobs');
            $table->integer('pending_jobs');
            $table->integer('failed_jobs');
            $table->longText('failed_job_ids');
            $table->mediumText('options')->nullable();
            $table->integer('cancelled_at')->nullable();
            $table->integer('created_at');
            $table->integer('finished_at')->nullable();
        });

        Schema::create('failed_jobs', function (Blueprint $table) {
            $table->id();
            $table->string('uuid')->unique();
            $table->text('connection');
            $table->text('queue');
            $table->longText('payload');
            $table->longText('exception');
            $table->timestamp('failed_at')->useCurrent();
        });
    }

    public function down(): void
    {
        // Drop in reverse dependency order
        Schema::dropIfExists('lgas');
        Schema::dropIfExists('states');
        Schema::dropIfExists('failed_jobs');
        Schema::dropIfExists('job_batches');
        Schema::dropIfExists('jobs');
        Schema::dropIfExists('cache_locks');
        Schema::dropIfExists('cache');
        Schema::dropIfExists('settings');
        Schema::dropIfExists('chat_messages');
        Schema::dropIfExists('user_preferences');
        Schema::dropIfExists('referral_settings');
        Schema::dropIfExists('referrals');
        Schema::dropIfExists('bill_purchases');
        Schema::dropIfExists('seat_bookings');
        Schema::dropIfExists('bus_schedules');
        Schema::dropIfExists('bus_routes');
        Schema::dropIfExists('transport_companies');
        Schema::dropIfExists('promocodes');
        Schema::dropIfExists('ride_packages');
        Schema::dropIfExists('packages');
        Schema::dropIfExists('payment_methods');
        Schema::dropIfExists('addresses');
        Schema::dropIfExists('transactions');
        Schema::dropIfExists('wallets');
        Schema::dropIfExists('rides');
        Schema::dropIfExists('riders');
        Schema::dropIfExists('drivers');
        Schema::dropIfExists('admins');
        Schema::dropIfExists('sessions');
        Schema::dropIfExists('password_reset_tokens');
        Schema::dropIfExists('users');
    }
};
