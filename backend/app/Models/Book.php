<?php

namespace App\Models;

use App\Enums\OrderStatus;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Book extends Model
{
    use SoftDeletes;

    protected $fillable = ['title', 'author', 'isbn', 'price', 'number_of_pages',
        'total_quantity', 'description', 'cover_image'];

    protected function casts(): array
    {
        return [
            'price' => 'decimal:2',
            'number_of_pages' => 'integer',
            'total_quantity' => 'integer',
            'available_quantity' => 'integer',
            'reserved_quantity' => 'integer',
        ];
    }

    public function categories(): BelongsToMany
    {
        return $this->belongsToMany(Category::class);
    }

    public function orderItems(): HasMany
    {
        return $this->hasMany(OrderItem::class);
    }

    public function reservedOrderItems(): HasMany
    {
        return $this->orderItems()
            ->whereHas('order', function ($query) {
                $query->whereIn('status', [
                    OrderStatus::PendingPayment,
                    OrderStatus::Preparing,
                ]);
            });
    }

    public function scopeWithReservedQuantity(Builder $query): Builder
    {
        return $query->withSum(
            'reservedOrderItems as reserved_quantity',
            'quantity'
        );
    }

    public function scopeWithIsFavorite(Builder $query, int $userId): Builder
    {
        return $query->withExists([
            'favoritedByUsers as is_favorite' => function ($query) use ($userId) {
                $query->where('users.id', $userId);
            },
        ]);
    }

    public function favoritedByUsers(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'favorites', 'book_id', 'user_id')
            ->withTimestamps();
    }
}
