<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class BookResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'title' => $this->title,
            'author' => $this->author,
            'isbn' => $this->isbn,
            'categories' => CategoryResource::collection(
                $this->whenLoaded('categories')),
            'price' => $this->price,
            'number_of_pages' => $this->number_of_pages,
            'total_quantity' => $this->total_quantity,
            'available_quantity' => $this->available_quantity,
            'description' => $this->description,
            'cover_url' => $this->cover_image
            ? asset('storage/'.$this->cover_image)
            : null,
            'created_at' => $this->created_at,
        ];
    }
}
