<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreCategoryRequest;
use App\Http\Requests\UpdateCategoryRequest;
use App\Http\Resources\CategoryResource;
use App\Models\Category;
use App\Services\CategoryService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;

class CategoryController extends Controller
{
    public function index(): JsonResponse
    {
        $categories = Category::select('id', 'name')->orderBy('name', 'asc')->get();

        return ApiResponse::success(
            CategoryResource::collection($categories),
            'Categories retrieved successfully.'
        );
    }

    public function store(StoreCategoryRequest $request, CategoryService $service)
    {
        $category = $service->create($request->validated());

        return ApiResponse::success(
            new CategoryResource($category),
            'Category created successfully.',
            201
        );
    }

    public function update(UpdateCategoryRequest $request, Category $category, CategoryService $service)
    {
        $category = $service->update(
            $category,
            $request->validated()
        );

        return ApiResponse::success(
            new CategoryResource($category),
            'Category updated successfully.'
        );
    }

    public function destroy(Category $category, CategoryService $service)
    {
        $service->delete($category);

        return ApiResponse::success(
            null,
            'Category deleted successfully.'
        );
    }
}
