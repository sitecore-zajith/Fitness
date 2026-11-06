# App Router Package

## Overview
Root application router module defining the global HTML document shell, styling foundations, font configurations, primary landing page, and routed page subsystems.

## Interface
- `RootLayout({ children }: Readonly<{ children: React.ReactNode }>)`: Root application layout providing global font variables, `<Navbar />`, `<Footer />`, and main viewport constraints.
- `metadata`: Static Next.js metadata configuring site title and meta description.
- `Home()`: Default exported React server component rendering the root landing page (`/`).
- [About Page](./about/README.md): Presentation page detailing company background, coaches, stats, and testimonials.
- [Blog Subsystem](./blog/README.md): Fitness and nutrition publication hub with article index and detail views.
- [Contact Page](./contact/README.md): Contact details, inquiry messaging form, and location map.
- [Gallery Page](./gallery/README.md): Filterable photographic showcase of facilities and workouts.
- [Products Subsystem](./products/README.md): E-commerce equipment catalog with real-time search, filters, and detail pages.
- [Services Page](./services/README.md): Coaching, training, and personalized nutrition program listings.

## Invariants
- `[layout.tsx:RootLayout]`: All application routes inherit the global shell containing `Navbar` and `Footer`.
- `[layout.tsx:fonts]`: Fonts Poppins and Prata are initialized via `next/font/google` and exposed as CSS variables (`--font-poppins`, `--font-prata`).
- `[globals.css]`: Imports Tailwind CSS utility directives applied across all subroutes.

## Side Effects
- `[layout.tsx, page.tsx]`: None.

## Verification
- Run: `npm run build`

