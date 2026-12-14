<?php

namespace App\Http\Controllers\Api;

use App\Enums\OrderStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\IndexOrderRequest;
use App\Http\Requests\ReturnOrderItemRequest;
use App\Http\Requests\StoreOrderRequest;
use App\Http\Requests\UpdateOrderStatusRequest;
use App\Http\Resources\OrderResource;
use App\Models\Order;
use App\Services\OrderService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Gate;

class OrderController extends Controller
{
    public function index(IndexOrderRequest $request, OrderService $service): JsonResponse
    {
        $validated = $request->validated();

        $perPage = $validated['per_page'] ?? 12;

        $orders = $service->getOrders($request->user(), $perPage);

        $paginatedData = OrderResource::collection($orders)
            ->response()
            ->getData(true);

        return ApiResponse::success([
            'orders' => $paginatedData['data'],
            'links' => $paginatedData['links'],
            'meta' => $paginatedData['meta'],
        ], 'Orders retrieved successfully.');
    }

    public function show(Order $order, OrderService $service): JsonResponse
    {
        Gate::authorize('view', $order);
        $order = $service->getOrder($order);

        return ApiResponse::success(
            new OrderResource($order),
            'Order found successfully.'
        );
    }

    public function store(StoreOrderRequest $request, OrderService $service): JsonResponse
    {
        $order = $service->createOrder($request->user(), $request->validated());

        return ApiResponse::success(
            new OrderResource($order),
            'Order created successfully.',
            201
        );
    }

    public function updateStatus(UpdateOrderStatusRequest $request, Order $order, OrderService $service): JsonResponse
    {
        $newStatus = OrderStatus::from($request->validated('status'));

        $order = $service->updateStatus($order, $newStatus);

        return ApiResponse::success(
            new OrderResource($order),
            'Order status updated successfully.'
        );
    }

    public function returnBooks(ReturnOrderItemRequest $request, Order $order, int $item, OrderService $service): JsonResponse
    {
        $order = $service->returnBooks($order, $item, (int) $request->validated('quantity'));

        return ApiResponse::success(
            new OrderResource($order),
            'Books returned successfully.'
        );
    }
}
