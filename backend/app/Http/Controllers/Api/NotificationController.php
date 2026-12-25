<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotificationResource;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $notifications = $user->notifications()->paginate(20);

        $paginated = NotificationResource::collection($notifications)
            ->response()
            ->getData(true);

        return ApiResponse::success([
            'notifications' => $paginated['data'],
            'unread_count' => $user->unreadNotifications()->count(),      // عدد غير المقروء (تلميح: $user->unreadNotifications()->count())
            'links' => $paginated['links'],
            'meta' => $paginated['meta'],
        ], 'Notifications retrieved successfully.');
    }

    public function markAsRead(Request $request, string $id): JsonResponse
    {
        $notification = $request->user()->notifications()->findOrFail($id);
        $notification->markAsRead();                   // علّمه مقروءاً (تلميح: ->markAsRead())

        return ApiResponse::success(new NotificationResource($notification), 'Notification marked as read.');
    }
}
