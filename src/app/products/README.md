# Products Shop Page

## Overview
E-commerce catalog page displaying equipment inventory with real-time text search and category filtration controls.

## Interface
- `ProductsPage()`: Default exported React client component rendering the `/products` store catalog.
- [Product Detail Page](./[id]/README.md): Dynamic child route package rendering product detail specifications.

## Invariants
- `[page.tsx:"use client"]`: Client component directive required for category filtering and search query state management.
- `[page.tsx:activeCategory]`: Default filter selection begins at `"All Products"`.

## Side Effects
- `[page.tsx]`: None. Filtering occurs in-memory on static product lists without external API queries.

## Verification
- Run: `npm run build`

