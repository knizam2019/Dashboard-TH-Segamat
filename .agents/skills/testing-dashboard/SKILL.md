---
name: testing-dashboard
description: Run and test the Dashboard TH Segamat app (React/Vite frontend + Hono backend) end-to-end. Use when verifying dashboard UI or analytics/department API changes.
---

# Testing Dashboard TH Segamat

## Important: the repo may not run out of the box
As of this writing the repo is a skeleton and needs temporary, uncommitted scaffolding to run. These gaps may be fixed later — check first, only add what is actually missing:

- **Frontend** (`frontend/`) may be missing the Vite entry files: `index.html` (with `<div id="root">` + `<script type="module" src="/src/main.tsx">`), `src/main.tsx` (renders `<App/>`, imports `./index.css`), `tailwind.config.js`, and `postcss.config.js`. `frontend/package.json` already lists react/vite/tailwind deps — just `npm install`.
- **Backend** (`backend/`) may have no `package.json`, and `backend/src/index.ts` may not mount the route modules (`routes/analytics.ts`, `routes/auth.ts`, `routes/departments.ts`) nor attach Hono to the HTTP server. In that case run a tiny harness that imports the real route modules so you test the real data/logic.

## Run for testing (temporary harness)
1. Frontend deps: `cd frontend && npm install`, then `npm run dev` (serves on :5173, points at `http://localhost:3000` for the API).
2. Backend harness (test-only, do not commit): create `backend/package.json` with deps `hono`, `@hono/node-server`, `tsx`, then `npm install`, then a `backend/test-server.ts`:
   ```ts
   import { serve } from '@hono/node-server';
   import { Hono } from 'hono';
   import { cors } from 'hono/cors';
   import analytics from './src/routes/analytics';
   import auth from './src/routes/auth';
   const app = new Hono();
   app.use(cors({ origin: '*', credentials: true }));
   app.route('/api/v1/analytics', analytics);
   app.route('/api/v1/auth', auth);
   serve({ fetch: app.fetch, port: 3000 });
   ```
   Run with `npx tsx test-server.ts`. This serves the REAL route files, so data changes in `analytics.ts` are faithfully tested.

## Login
Login page is prefilled with `admin@segamat.my` / `admin@2024!`. The backend `auth.ts` accepts any non-empty email+password and returns a mock JWT, so login always succeeds once the harness is up.

## Gotchas
- `MainDashboard.fetchDashboardData` only sets `loading=false` inside the try after a successful fetch, so if the API is unreachable the UI stays on "Loading Dashboard..." forever. If the page never loads, the backend harness is probably down or CORS-blocked.
- Department cards render metrics generically from the `metrics` object via `Object.entries`. Metric key labels are derived by inserting a space before capitals (`totalBudget` -> "total Budget"). Numeric values >100 are shown with `toLocaleString()`; values <=100 are shown as `X%`. Use this to predict exact expected on-screen text.
- Budget/finance figures for Segamat live in the uploaded `*BAJET ALL.xlsx` files, sheet `1006` (Segamat), totals row: WORKING/APPROVED BAJET, BAKI (remaining), BELANJA (spent), STATUS (% spent). Use `openpyxl` (`pip install openpyxl`) to read them.

## Devin Secrets Needed
None — the app uses mock auth and in-memory mock data; no external secrets or DB required for UI testing.
