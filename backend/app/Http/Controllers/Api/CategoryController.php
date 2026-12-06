<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\CategoryResource;
use Illuminate\Http\JsonResponse;
use App\Models\Category;
use App\Support\ApiResponse;

class CategoryController extends Controller
{
    public function index() :JsonResponse
    {
        $categories = Category::select('id', 'name')->orderBy('name', 'asc')->get();

        return ApiResponse::success(
            CategoryResource::collection($categories),
            'Categories retrieved successfully.'
        );
    }
}
