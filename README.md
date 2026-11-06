# Fitness Master Blueprint

This is a [Next.js](https://nextjs.org) health, wellness, and fitness coaching web application bootstrapped with [`create-next-app`](https://nextjs.org/docs/app/api-reference/cli/create-next-app).

## System Overview
Fitness Master provides a modern web interface for personal coaching, workout programs, nutritional advice, fitness equipment e-commerce, and appointment bookings. It is architected using Next.js App Router, Tailwind CSS, and Atomic Design component structuring.

## Getting Started

First, run the development server:

```bash
npm run dev
# or
yarn dev
# or
pnpm dev
# or
bun dev
```

Open [http://localhost:3000](http://localhost:3000) with your browser to see the result.

## Subdirectories & System Boundaries
- [Source Code (src)](./src/README.md): Contains the application routing tree (`app`) and reusable UI component library (`components`).

## Global Invariants
- Next.js 16 App Router architecture utilizing React 19 client and server components.
- Modern CSS styling driven by Tailwind CSS v4 and Google Fonts (`Poppins`, `Prata`).
- Static type verification enforced through TypeScript (`tsconfig.json`).
- Component separation strictly adheres to Atomic Design tiers (`atoms`, `molecules`, `organisms`).

## Global Side Effects
- None. The current system operates statelessly with static catalog data and mock user inquiries; no external database writes or third-party service mutations are performed.

## System Verification
- Run: `npm run build`
