# Playfield

A responsive browser-game discovery platform with a Cloudflare Worker frontend and a centralized Cloudflare D1 catalog.

## Architecture

- `index.html` — responsive Playfield interface and reusable game page template.
- `worker.js` — Cloudflare Worker entry point; serves the website and routes `/api/*`.
- `catalog-api.js` — D1-backed catalog API, validation, search, filters, sorting and CRUD.
- `database/schema.sql` — relational catalog schema and indexes.
- `docs/catalog-api.md` — API reference and game record format.

## Database

Cloudflare D1 database: `playfield-games` (EU jurisdiction, automatic read replication). The production catalog currently contains 26 placeholder entries across 16 categories. No real external game URLs or iframe embeds are configured.

## API

- `GET /api/games` — search, filter, sort and paginate games.
- `GET /api/games/:slug` — retrieve a game.
- `GET /api/games/:slug/similar` — retrieve similar games.
- `GET /api/categories` — categories and counts.
- `POST /api/games`, `PATCH /api/games/:id`, `PUT /api/games/:id`, `DELETE /api/games/:id` — admin CRUD protected by the Worker secret `ADMIN_API_KEY`.

See [Catalog API documentation](docs/catalog-api.md).

## Hosting

https://playfield-games.martgeluk11.workers.dev

The Worker uses a D1 binding named `DB`. Keep the admin key as a Cloudflare Worker secret; never expose it to client-side code.
