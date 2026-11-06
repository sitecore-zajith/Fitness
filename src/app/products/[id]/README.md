# Product Detail Page

## Overview
Dynamic route component for displaying single fitness product specifications, price, image gallery carousel, quantity selection, tabbed specifications/reviews, and add-to-cart actions.

## Interface
- `ProductDetailPage({ params }: { params: { id: string } })`: Default exported React client component rendering the product detail page for route `/products/[id]`.

## Invariants
- `[page.tsx:params]`: Route parameter `params.id` is expected as a string from dynamic route segments.
- `[page.tsx:quantity]`: Quantity counter state enforces bounded integers `1 <= quantity <= 10`.
- `[page.tsx:activeTab]`: Active tab state switches between `"description"`, `"specifications"`, and `"reviews"`.

## Side Effects
- `[page.tsx]`: None. Cart additions and review submissions are mock UI triggers without remote persistence.

## Verification
- Run: `npm run build`

