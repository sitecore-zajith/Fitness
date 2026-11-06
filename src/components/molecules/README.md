# Molecules Component Package

## Overview
Composite UI units combining atomic primitives and icons to form cohesive informational cards, filters, navigation bars, and headers.

## Interface
- `BlogCard(props: BlogCardProps)`: Renders article thumbnail, publication date, title, author, comment count, and excerpt.
- `Breadcrumb(props: BreadcrumbProps)`: Renders breadcrumb trail for subpage header banners.
- `CategoryFilterList(props: CategoryFilterListProps)`: Sidebar category list with item counts and category selection callbacks.
- `CoachCard(props: CoachCardProps)`: Instructor profile preview card with animated hover effects.
- `ContactInfoItem(props: ContactInfoItemProps)`: Icon-backed contact detail row (email, phone, address).
- `GalleryCard(props: GalleryCardProps)`: Image thumbnail with category badge and zoom hover styling.
- `GalleryFilter(props: GalleryFilterProps)`: Tabbed category selector for filtering gallery items.
- `Pagination(props: PaginationProps)`: Numbered page navigation with previous/next triggers.
- `PriceFilterWidget(props: PriceFilterWidgetProps)`: Price range slider and filter controls.
- `ProductCard(props: ProductCardProps)`: Product shop preview card with price, sale badge, and link to detail route.
- `ProductSortBar(props: ProductSortBarProps)`: Toolbar showing active item counts and sorting dropdown.
- `QuoteBlock(props: QuoteBlockProps)`: Stylized blockquote for testimonial and mission callouts.
- `SectionHeading(props: SectionHeadingProps)`: Standardized heading block supporting centered or left-aligned text.
- `ServiceCard(props: ServiceCardProps)`: Card displaying service icon/image, description, and learn-more link.

## Invariants
- `[BlogCard.tsx, CoachCard.tsx, ServiceCard.tsx]`: Animated cards require client-side Framer Motion viewport triggers.
- `[ProductCard.tsx]`: Links to `/products/${id}` using the product's numeric or string ID.

## Side Effects
- `[molecules/*.tsx]`: None.

## Verification
- Run: `npm run build`

