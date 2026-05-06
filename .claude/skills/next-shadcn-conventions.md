# Next.js + shadcn/ui Conventions for TraceRace

Reference for working on `app/`. Load when working on frontend.

## Project structure

```
app/
├── src/
│   ├── app/                    # Next.js 14 App Router
│   │   ├── layout.tsx          # Root layout
│   │   ├── page.tsx            # Landing
│   │   ├── play/page.tsx       # Game canvas
│   │   ├── leaderboard/page.tsx
│   │   └── globals.css
│   ├── components/
│   │   ├── ui/                 # shadcn components (auto-generated)
│   │   ├── game/               # Game-specific components
│   │   ├── leaderboard/
│   │   └── wallet/
│   ├── lib/
│   │   ├── anchor/             # Anchor client setup
│   │   ├── game/               # Game logic (pure functions)
│   │   ├── solana/             # Solana RPC + helpers
│   │   └── utils.ts            # cn() helper from shadcn
│   ├── stores/                 # Zustand stores
│   └── types/                  # Shared types
├── public/
│   ├── sounds/
│   └── images/
└── package.json
```

## TypeScript conventions

### Strict mode

`tsconfig.json` must have `"strict": true`. No exceptions.

### Imports

Always absolute imports via `@/` alias:

```typescript
// ✅ Good
import { Button } from "@/components/ui/button";
import { useGameStore } from "@/stores/gameStore";

// ❌ Bad
import { Button } from "../../components/ui/button";
```

### Types

Define types in `src/types/` for shared types, inline for component-local.

```typescript
// src/types/game.ts
export type Track = {
  id: string;
  name: string;
  difficulty: "easy" | "medium" | "hard";
  path: Point[];
};

export type Point = { x: number; y: number };

export type ScoreEntry = {
  player: string;
  score: number;
  precision: number;
  timeMs: number;
  submittedAt: number;
};
```

## Component patterns

### Server vs Client components

Default to Server Components. Use `"use client"` only when needed:

- Wallet interactions (need browser context)
- Canvas rendering (need browser API)
- State with hooks (useState, useEffect)
- Event handlers

### Component template

```typescript
"use client"; // only if needed

import { cn } from "@/lib/utils";
import { Button } from "@/components/ui/button";

interface GameCanvasProps {
  trackId: string;
  onComplete: (score: number) => void;
  className?: string;
}

export function GameCanvas({ trackId, onComplete, className }: GameCanvasProps) {
  // hooks here
  
  return (
    <div className={cn("relative", className)}>
      {/* content */}
    </div>
  );
}
```

### Prop conventions

- Required props before optional
- `className?: string` always optional, last
- Event handlers: `onX` pattern (`onClick`, `onComplete`, `onScoreSubmit`)
- Boolean props: positive (`isActive`, not `isInactive`)

## Styling

### Tailwind only

```typescript
// ✅ Good
<div className="flex items-center gap-4 p-6 rounded-lg bg-card">

// ❌ Bad - inline styles
<div style={{ display: "flex", padding: "1.5rem" }}>

// ❌ Bad - CSS modules during sprint
import styles from "./Button.module.css";
```

### cn() helper

Always use for conditional classes:

```typescript
import { cn } from "@/lib/utils";

<div className={cn(
  "base-classes",
  isActive && "active-classes",
  variant === "primary" && "primary-classes",
  className // user-provided last
)} />
```

### Spacing scale

Use Tailwind's defined scale: 1, 2, 3, 4, 6, 8, 12, 16, 24, 32, 48, 64

Never arbitrary: `p-[17px]` ❌

### Mobile first

Default styles = mobile (375px). Use breakpoints for larger:

```typescript
<div className="flex flex-col gap-4 sm:flex-row sm:gap-6 lg:gap-8">
```

Breakpoints:
- `sm:` 640px
- `md:` 768px  
- `lg:` 1024px
- `xl:` 1280px

## State management

### Local UI state

`useState` for component-internal state.

### Global state

Zustand for cross-component state.

```typescript
// src/stores/gameStore.ts
import { create } from "zustand";

interface GameState {
  currentTrack: string | null;
  isPlaying: boolean;
  score: number;
  setTrack: (trackId: string) => void;
  startGame: () => void;
  endGame: (finalScore: number) => void;
}

export const useGameStore = create<GameState>((set) => ({
  currentTrack: null,
  isPlaying: false,
  score: 0,
  setTrack: (trackId) => set({ currentTrack: trackId }),
  startGame: () => set({ isPlaying: true, score: 0 }),
  endGame: (finalScore) => set({ isPlaying: false, score: finalScore }),
}));
```

### Server state (Anchor / Solana)

For data from chain, use SWR or TanStack Query. Don't put it in Zustand.

```typescript
import useSWR from "swr";

export function useLeaderboard(tournamentPda: PublicKey) {
  return useSWR(
    ["leaderboard", tournamentPda.toString()],
    () => fetchLeaderboard(tournamentPda),
    { refreshInterval: 5000 }
  );
}
```

## shadcn/ui

### Adding components

```bash
pnpm dlx shadcn-ui@latest add button
pnpm dlx shadcn-ui@latest add card
pnpm dlx shadcn-ui@latest add dialog
```

Components install to `app/src/components/ui/`. Don't modify them unless necessary.

### Common components for TraceRace

- `Button` - all interactive actions
- `Card` - leaderboard rows, score display
- `Dialog` - wallet connect modal
- `Toast` - submission confirmations
- `Skeleton` - loading states
- `Badge` - tournament status, ranks

### Theme customization

Done in `tailwind.config.ts` and `app/src/app/globals.css`. Define CSS variables for the Almaz Games palette:

```css
:root {
  --background: 222 47% 11%;
  --foreground: 213 31% 91%;
  --primary: 263 70% 60%;        /* Adjust to Almaz brand */
  --primary-foreground: 210 40% 98%;
  /* ... */
}
```

## Animations

### Framer Motion for component animations

```typescript
import { motion } from "framer-motion";

<motion.div
  initial={{ opacity: 0, y: 20 }}
  animate={{ opacity: 1, y: 0 }}
  transition={{ duration: 0.3 }}
>
```

### CSS for hover/focus states

Use Tailwind transition utilities:

```typescript
className="transition-colors hover:bg-primary/90"
```

### Performance

- No layout animations during gameplay (canvas only)
- Limit concurrent animations to 3-4 max
- Use `will-change` sparingly

## Performance considerations

### Canvas

- Render at fixed resolution, scale with CSS
- `requestAnimationFrame` for smooth updates
- Throttle expensive calculations
- Disable React updates during active gameplay (use refs)

### Bundle size

- Avoid client-side imports of large libraries
- Dynamic imports for heavy components: `dynamic(() => import("@/components/Heavy"))`
- Tree-shake icon libraries

### Solana RPC

- Cache RPC responses with SWR
- Don't poll faster than every 5s
- Use `commitment: "confirmed"` not "finalized" for UX

## Common pitfalls

1. **Hydration errors:** ensure server/client render the same. Use `useEffect` for browser-only logic.
2. **Wallet adapter mounting:** always conditional render after `mounted` state
3. **Touch events:** must handle separately from mouse events for mobile
4. **Image optimization:** always use `next/image` for static images
5. **Font loading:** use `next/font` for web fonts
