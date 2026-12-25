<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\TopBooksReportRequest;
use App\Services\ReportService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use App\Http\Requests\ActivityReportRequest;

class ReportController extends Controller
{
    public function __construct(private ReportService $reportService) {}

    public function topBooks(TopBooksReportRequest $request): JsonResponse
    {
        $data = $request->validated();
        $books = $this->reportService->topBooks($data['from'], $data['to'], $data['limit'] ?? 10);
        return ApiResponse::success($books, 'Top borrowed books report retrieved successfully.');  // اكتب رسالة نجاح بالإنجليزية
    }

    public function activity(ActivityReportRequest $request): JsonResponse
    {
        $data = $request->validated();

        $report = $this->reportService->activity($data['from'], $data['to']);   // from و to

        return ApiResponse::success($report, 'Borrowing activity report retrieved successfully.');
    }
    public function summary(): JsonResponse
{
    $data = $this->reportService->summary();
    return ApiResponse::success($data, 'Dashboard summary retrieved successfully.');
}
}
