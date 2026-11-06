# Organisms Component Package

## Overview
High-level section and layout components composing atoms, molecules, and layout structures into complete page sections and global shell elements.

## Interface
- `AboutSnippet()`: Introductory home section featuring company narrative and highlight bullets.
- `AppointmentForm()`: Interactive consultation scheduling form with client input fields.
- `BlogGrid(props: BlogGridProps)`: Responsive grid layout rendering blog article cards with pagination.
- `CoachesSection(props: CoachesSectionProps)`: Grid container presenting head coaches and trainers.
- `ContactForm()`: User message inquiry form with field validation styles.
- `ContactInfoSection(props?: ContactInfoSectionProps)`: Business hours, address, phone, and contact details list.
- `ContactMap(props?: ContactMapProps)`: Facility location map display.
- `Footer()`: Global site footer containing copyright, social links, newsletter signup, and navigation.
- `GalleryGrid(props: GalleryGridProps)`: Filterable media grid with tab switching.
- `HeroSection(props: HeroSectionProps)`: Subpage banner displaying title, background image, and breadcrumb indicator.
- `HomeHero()`: Landing page banner with headline typography and primary call-to-action buttons.
- `Navbar()`: Global navigation bar supporting responsive mobile navigation drawer and active route highlights.
- `Procedure()`: Workflow step-by-step feature breakdown illustrating client onboarding stages.
- `ProductCatalog(props: ProductCatalogProps)`: Shop catalog grid organizing product cards and sort controls.
- `ProductSidebar(props: ProductSidebarProps)`: Store sidebar combining text search, category list, and price filtering.
- `ServicesGrid(props: ServicesGridProps)`: Full services listing grid.
- `ServicesPreview()`: Curated homepage teaser section for featured services.
- `StatsSection(props: StatsSectionProps)`: Quantitative metrics banner composed of animated `StatItem` components.
- `Testimonials()`: Customer review carousel and social proof section.

## Invariants
- `[Navbar.tsx, Footer.tsx]`: Mounted globally within `RootLayout` (`src/app/layout.tsx`).
- `[AppointmentForm.tsx, ContactForm.tsx]`: Client forms manage submission states locally without backend dispatch.

## Side Effects
- `[organisms/*.tsx]`: None.

## Verification
- Run: `npm run build`

