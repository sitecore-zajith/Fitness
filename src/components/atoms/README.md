# Atoms Component Package

## Overview
Fundamental atomic UI primitives providing basic interactive elements and animated display widgets.

## Interface
- `Button(props: ButtonProps)`: Polymorphic action button rendering either an HTML `<button>` or a Next.js `<Link>` based on the presence of `href`. Supports `primary`, `secondary`, and `outline` variants.
- `StatItem(props: StatItemProps)`: Framer Motion animated numeric/metric display with delayed viewport-entry transitions.

## Invariants
- `[Button.tsx:href]`: If `href` is provided, renders a Next.js `Link`; otherwise renders a native HTML `<button>` element.
- `[StatItem.tsx:"use client"]`: Client directive required for Framer Motion viewport triggers.

## Side Effects
- `[Button.tsx, StatItem.tsx]`: None.

## Verification
- Run: `npm run build`

