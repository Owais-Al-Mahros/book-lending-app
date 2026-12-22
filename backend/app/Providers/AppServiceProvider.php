<?php

namespace App\Providers;

use App\Contracts\PaymentGateway;
use App\Services\FakePaymentGateway;
use App\Services\StripePaymentGateway;
use Illuminate\Support\ServiceProvider;
use App\Models\Order;
use App\Observers\OrderObserver;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(PaymentGateway::class, function () {
            return config('services.payment.driver') === 'stripe'
                ? new StripePaymentGateway()
                : new FakePaymentGateway();
        });
    }
    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        Order::observe(OrderObserver::class);
    }
}
