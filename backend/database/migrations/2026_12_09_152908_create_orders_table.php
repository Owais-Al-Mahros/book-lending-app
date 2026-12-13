<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('orders', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->restrictOnDelete();
            $table->string('status')->default('pending_payment');
            $table->string('payment_status')->default('unpaid');
            $table->text('delivery_address');
            $table->string('stripe_payment_intent_id')->nullable()->unique();
            $table->uuid('payment_idempotency_key')->unique();
            $table->dateTime('payment_expires_at')->index();
            $table->text('cancellation_reason')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('orders');
    }
};
