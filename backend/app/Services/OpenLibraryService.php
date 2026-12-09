<?php

namespace App\Services;

use App\Exceptions\ExternalServiceException;
use App\Models\Category;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Http;

class OpenLibraryService
{
    private function extractNames(mixed $items): array
    {
        if (! is_array($items)) {
            return [];
        }

        $names = array_column($items, 'name');

        return array_values(array_filter(
            $names,
            fn ($name) => is_string($name) && trim($name) !== ''
        ));
    }

    private function matchCategories(array $subjects): array
    {
        $normalizedSubjects = array_map(
            fn ($subject) => strtolower(trim($subject)),
            $subjects
        );

        return Category::select('id', 'name')
            ->get()
            ->filter(function ($category) use ($normalizedSubjects) {
                return in_array(
                    strtolower(trim($category->name)),
                    $normalizedSubjects,
                    true
                );
            })
            ->values()
            ->toArray();
    }

    private function fetchBookData(string $isbn): ?array
    {
        $response = Http::connectTimeout(10)->timeout(20)->get(
            'https://openlibrary.org/api/books',
            [
                'bibkeys' => 'ISBN:'.$isbn,
                'format' => 'json',
                'jscmd' => 'data',
            ]
        );

        if (! $response->successful()) {
            throw new ExternalServiceException(
                'Open Library request failed.'
            );
        }

        $data = $response->json();

        if (! is_array($data)) {
            throw new ExternalServiceException(
                'Invalid Open Library response.'
            );
        }

        $book = $data['ISBN:'.$isbn] ?? null;

        if ($book !== null && ! is_array($book)) {
            throw new ExternalServiceException(
                'Invalid book data received from Open Library.'
            );
        }

        return $book;
    }

    private function fetchDescription(string $isbn): ?string
    {
        try {
            $response = Http::timeout(5)->get(
                'https://openlibrary.org/isbn/'.$isbn.'.json'
            );

            if (! $response->successful()) {
                return null;
            }

            $edition = $response->json();
            $workKey = $edition['works'][0]['key'] ?? null;

            if (! is_string($workKey) ||
                ! preg_match('#^/works/OL[0-9]+W$#', $workKey)) {
                return null;
            }
            $response = Http::timeout(5)->get(
                'https://openlibrary.org'.$workKey.'.json'
            );

            if (! $response->successful()) {
                return null;
            }

            $work = $response->json();
            $description = $work['description'] ?? null;

            if (is_array($description)) {
                $description = $description['value'] ?? null;
            }

            return is_string($description) ? $description : null;
        } catch (ConnectionException $e) {
            return null;
        }
    }

    public function lookupByIsbn(string $isbn): ?array
    {
        $book = $this->fetchBookData($isbn);

        if ($book === null) {
            return null;
        }

        $authors = $this->extractNames($book['authors'] ?? []);
        $author = implode(', ', $authors);

        $subjects = $this->extractNames($book['subjects'] ?? []);

        $coverUrl = $book['cover']['large']
            ?? $book['cover']['medium']
            ?? $book['cover']['small']
            ?? null;

        $title = $book['title'] ?? null;

        $numberOfPages = $book['number_of_pages'] ?? null;
        $numberOfPages = is_int($numberOfPages) && $numberOfPages > 0 ? $numberOfPages : null;

        $description = $this->fetchDescription($isbn);

        return [
            'isbn' => $isbn,
            'title' => is_string($title) ? $title : null,
            'author' => $author,
            'number_of_pages' => $numberOfPages,
            'cover_url' => is_string($coverUrl) ? $coverUrl : null,
            'suggested_categories' => $this->matchCategories($subjects),
            'description' => $description,
        ];
    }
}
