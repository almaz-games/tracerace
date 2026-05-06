# CLAUDE.md — Reglas para Claude Code

## Contexto del proyecto

**TraceRace** es el primer juego de **Almaz Games**, submitido al **Solana Frontier Hackathon 2026**.

- **Sprint deadline:** 11 mayo 2026
- **Solo dev:** David
- **Stack IA:** Claude Code Opus 4.7 en VS Code
- **Capacidad real:** variable, ~27h totales en 9 días

Lee siempre `docs/ARCHITECTURE.md` antes de cualquier cambio estructural y `docs/GAME_MECHANICS.md` antes de tocar lógica de juego.

---

## Stack confirmado (no cambiar sin discusión explícita)

### Smart contract
- Rust + Anchor **0.31.x** (upgraded from 0.30.x on 2026-05-06; 0.30.1 incompatible con Cargo + Rust modernos por el conflicto `Span::source_file` vs `edition2024`)
- Deploy a Solana Devnet
- Tests con Anchor framework
- Solana CLI: 3.x (Anza/Agave) — funciona con Anchor 0.31.x para builds; deploys a Devnet a verificar en Módulo 2

### Frontend
- Next.js 16 App Router (instalado por scaffold inicial el 2026-05-06)
- React 19
- TypeScript strict mode
- Tailwind v4 + shadcn/ui (config CSS-first via `@theme` en globals.css)
- Solana Wallet Adapter
- Zustand para state local
- Framer Motion para animaciones
- Howler.js para sound

### Tooling
- pnpm 10 como package manager
- Node 20 LTS (instalado en WSL Ubuntu)
- ESLint + Prettier
- Conventional commits

### Infra
- Vercel para frontend (free tier)
- Helius para RPC Solana (free tier)
- Cloudflare para domain + DNS + email
- GitHub Actions para CI

---

## Reglas de código

### TypeScript
- Strict mode siempre
- No `any` salvo casos justificados con comentario
- Imports absolutos: `@/components`, `@/lib`, `@/types`
- Functional components con hooks, nunca class components

### Smart contracts
- Errores custom en `programs/trace_race/src/errors.rs`, nunca genéricos
- PDAs con seeds documentados como comentario
- Tests para cada instruction antes de mergear
- `#[derive(InitSpace)]` para calcular space automáticamente

### Frontend
- shadcn/ui components antes de crear custom
- Tailwind classes, nunca inline styles
- Mobile-first responsive (375px viewport primero)

### Naming
- Files React: PascalCase (`GameCanvas.tsx`)
- Files lib: kebab-case (`game-store.ts`)
- Components: PascalCase
- Hooks: camelCase con prefijo `use`
- Branches: `feature/kebab-case`, `bugfix/kebab-case`, `hotfix/kebab-case`

---

## Reglas de proceso

### Git workflow
1. **NUNCA push directo a `main`**
2. **NUNCA push directo a `dev`** (excepto setup inicial)
3. Todo trabajo en branches `feature/*`, `bugfix/*`, `hotfix/*`
4. PR de `feature/*` → `dev` (validás visualmente en preview)
5. PR de `dev` → `main` (con tag de versión)
6. Conventional commits siempre: `feat:`, `fix:`, `docs:`, `chore:`, `test:`, `refactor:`

### Documentation
- Update `BITACORA.md` al final de cada sesión
- Ideas nuevas → `IDEAS_PARA_DESPUES.md`, NUNCA al código
- Update `docs/TROUBLESHOOTING.md` cuando resuelvas un error raro
- Update `docs/CONTRACT.md` cuando cambia el program

---

## Cuándo pedir confirmación al usuario

ANTES de:
- Instalar nueva dependency
- Modificar `Anchor.toml`, `Cargo.toml`, `package.json`
- Cambiar estructura de carpetas
- Deployar a Devnet
- Cualquier `git push`
- Mergear PR a `main`

---

## Lo que NO hacer

- ❌ No agregar features no listadas en `tracerace-daily-commitment.md`
- ❌ No tocar `programs/` y `app/` en el mismo commit
- ❌ No mergear PR sin que pase CI
- ❌ No instalar packages "por si acaso"
- ❌ No refactorizar código que funciona durante el sprint
- ❌ No optimizar antes de tener funcional

---

## Sub-agentes disponibles

Invocá según contexto:

- `solana-debugger` — para errores de Anchor/Solana
- `ui-builder` — para componentes shadcn/Tailwind
- `code-reviewer` — antes de PR a `dev`
- `pitch-writer` — para video script y deck (solo día 8)

---

## Slash commands disponibles

- `/deploy-devnet` — deploy contract a Devnet con verificación
- `/new-feature` — crear feature branch siguiendo convenciones
- `/end-session` — cerrar sesión de trabajo (commit + bitacora + push)

---

## Skills disponibles

Cargar al inicio de cada sesión según contexto:

- `solana-anchor-best-practices.md` — convenciones del contract
- `tracerace-game-rules.md` — reglas canónicas del juego
- `next-shadcn-conventions.md` — patrones del frontend

---

## Filosofía del sprint

> **Submission válida > submission impresionante.**
> **Funcional > perfecto.**
> **Cortar features > extender deadline.**

Cuando dudes: simplifica. Cuando estés tentado a agregar algo no planeado: escribilo en `IDEAS_PARA_DESPUES.md`.

El enemigo no es la falta de tiempo. Es el scope creep mental.
