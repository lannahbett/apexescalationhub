# Apex Escalation Hub

**Customer promises are kept on time despite component shortages.**

Apex Escalation Hub is a high-density operations cockpit for manufacturing teams. It brings material planners, buyers, plant supply chain managers and order management onto one shared shortage board, so a single missing component is caught, owned and resolved before it stops an assembly line or breaks a customer delivery date.

- **Live app:** https://apexescalationhub.lovable.app
- **Workspace:** https://apexescalationhub.lovable.app/demo
- **Evaluators:** on the sign-in page, enter the judge access code shared with the submission and choose *Enter as judge or evaluator* to open a private sample board without a Google account.

---

## The problem

Shortage information in a plant is scattered across ERP exports, supplier emails, spreadsheets and standup notes. Each team holds part of the picture:

| Team | What they see | What they miss |
| --- | --- | --- |
| Material planning | Part shortages and line need dates | Which customer orders are exposed |
| Purchasing | Supplier POs and confirmations | Real production urgency |
| Order management | Customer orders and commit dates | Why a shipment is about to slip |
| Plant leadership | Late escalations | An early, ranked view of risk |

The result is late escalations, unplanned line stops and contractual penalties. Apex turns these fragments into one ranked, auditable list of actions.

## Core capabilities

| Area | What it does |
| --- | --- |
| **Shortage board** | Searchable, filterable table and five-stage Kanban (drag and drop) with risk scores, KPIs and a part detail panel with timeline and actions. |
| **Role perspectives** | Planner, buyer, plant manager and order management lenses over the same shared data. Lenses are presentation only and never fork the board. |
| **Customer order pegging** | Links shortages to sales orders, commit dates, priority tiers and/or contractual €/day penalties (user-configurable). Order changes apply atomically to every pegged occurrence. |
| **Order operations** | Pull-ins, push-outs, cancellations, freight mode changes and read-only expedite scenarios that keep other blockers visible. |
| **Shipping & customs gate** | Derives required outbound documents (delivery note, invoice, AWB, CMR, B/L, EUR.1 and more) from freight mode and destination. |
| **Data exchange** | Validated CSV/XLSX import with column mapping, SAP ECC header aliases, `DD.MM.YYYY` and unambiguous decimal-comma parsing. All rows validate before one atomic import; ambiguous values such as `1,200` are rejected. |
| **Ask Apex (grounded AI)** | Answers only from an allowlisted handbook and live board evidence, renders original source excerpts, flags conflicting records and refuses steering or unknown questions. |
| **AI assistants** | Standup briefing, supplier escalation drafts, inbound update parsing and advisory risk explanations. Extracted changes require planner confirmation. |
| **Live action plan** | Deterministic playbook guidance for line stops, stalled supply, lead-time drift, demand surges and penalty exposure, with cited facts. |
| **Continuous improvement** | Recovery records, root-cause Pareto, repeat escalations and recorded (not projected) costs. |
| **Plant triage & standup mode** | Alternate sourcing requests, explicit-snapshot stock projections, assembly-line slices and a timed top-five standup. |
| **Team collaboration** | Shared live board with realtime updates, an append-only activity log and invite-only membership. |

## Architecture

```text
 Browser (React 19, TanStack Router)
   │  business rules: shortages.ts, data-exchange.ts, copilot-guidance.ts
   │  store.tsx ── diff sync (changed rows only)
   ▼
 Server functions (TanStack Start)
   │  viewer resolution · judge access · AI calls (Groq)
   ▼
 Lovable Cloud
   PostgreSQL (board_parts, board_activity, board_members, site_feedback)
   Row Level Security · Auth · Realtime
```

**Design decisions**

- **Business rules run client-side** in pure, tested TypeScript modules, so the same logic drives the local and shared boards.
- **One JSON row per part** plus diff-based sync limits overwrite conflicts between teammates.
- **Safe sync:** the board pushes nothing until a successful initial cloud snapshot, so a failed load can never overwrite team data with browser data.
- **Membership-gated access:** Row Level Security restricts reads and writes of shared data to invited board members. Non-members and evaluators get an isolated private board.
- **AI never edits data on its own.** Model output is sanitized, validated and confirmed by a person; prompts keep user content out of system instructions to resist prompt injection.

## Tech stack

| Layer | Technology |
| --- | --- |
| Framework | TanStack Start (React 19, SSR, server functions), Vite |
| Language | TypeScript (strict) |
| UI | Tailwind CSS v4, Radix UI primitives, Lucide icons, Recharts |
| Data | Lovable Cloud: PostgreSQL, Row Level Security, Auth, Realtime |
| Schema | Drizzle migrations |
| AI | Groq API (`openai/gpt-oss-120b`) via server functions |
| Import/export | PapaParse, ExcelJS (lazy-loaded) |
| Validation | Zod |
| Testing | Vitest, Testing Library, jsdom |

## Quality, security and accessibility

- **Automated tests** cover shortage scoring, imports, sync safety, reset guards, AI parsing, copilot guidance, team invites and more.
- **WCAG AA:** measured text contrast of at least 5.03:1 and UI contrast of at least 4.54:1, 44px minimum primary touch targets, zero axe violations at the last audit.
- **Security:** RLS on every table, server-side AI with a stored secret, sign-in required for AI features and the workspace.

## Getting started

```bash
git clone <repository-url>
cd apexescalationhub
npm install
npm run dev        # http://localhost:8080
npm test           # run the test suite
npm run build      # production build
```

Environment: the Cloud connection is provided through `VITE_SUPABASE_*` variables, and AI features need a `GROQ_API_KEY` server secret.

## Project structure

```text
src/
  routes/            pages: landing (/), workspace (/demo), auth, terms, privacy
  components/hub/    board, Kanban, copilot, shipping gate, analytics, dashboards
  lib/               business rules, data exchange, AI server functions
drizzle/migrations/  database schema and access policies
```

## Limitations

Apex does not write back to SAP, send emails, book freight or connect to carrier or customs systems; those actions stay with people. Sample data and example costs are fictional. AI answers can be incomplete, so every suggestion shows its evidence and needs human review.

## License

© Lannara S. All rights reserved. See the in-app Terms of Use for permitted use of the software, name and branding.
