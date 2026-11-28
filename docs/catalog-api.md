# Playfield Catalog API

The game catalog is stored in Cloudflare D1. The Worker exposes a same-origin JSON API under `/api`. The browser does not contain a full copy of the game database.

## Database

- D1 database: `playfield-games`
- Region/jurisdiction: EU
- Read replication: automatic
- Tables: `games`, `categories`, `tags`, `game_tags`, `controls`, `game_controls`
- IDs and slugs are unique. Game tags and supported controls are many-to-many relations.
- Indexes cover category, popularity, release date, rating, verification, multiplayer, tags and controls.

Apply `database/schema.sql` to a new D1 database before deploying the Worker. The current production database already has the schema and 26 existing placeholder catalog entries.

## Read endpoints

### `GET /api/games`

Query parameters:

| Parameter | Meaning |
| --- | --- |
| `q` | Search title, slug, description, category and tags |
| `category` | Exact category name |
| `tag` | Tag slug |
| `control` | Supported-control slug |
| `featured`, `verified`, `mobile`, `multiplayer` | Boolean filters |
| `embedStatus` | Embed state |
| `availability` | Availability state |
| `provider` | Source/provider name |
| `control` | Supported-control slug |
| `ids` | Comma-separated game IDs (maximum 100) |
| `sort` | `featured`, `popular`, `plays`, `newest`, `rating`, `title` |
| `page` | Page number, starting at 1 |
| `limit` | Page size, maximum 60 |

Example: `/api/games?q=drift&category=Racing&sort=popular&page=1&limit=24`

Returns `data` and `pagination` metadata including total, totalPages and hasMore.

### Other reads

- `GET /api/games/:slug` — one game record
- `GET /api/games/:slug/similar?limit=8` — related games ranked by shared tags, category and popularity
- `GET /api/categories` — categories with game counts

## Admin write endpoints

All writes require the Cloudflare Worker secret `ADMIN_API_KEY` in the header:

```http
Authorization: Bearer YOUR_ADMIN_API_KEY
Content-Type: application/json
```

- `POST /api/games` — add a game
- `PATCH /api/games/:id` — update supplied fields
- `PUT /api/games/:id` — update supplied fields (merged with the current record)
- `DELETE /api/games/:id` — delete a game and its tag/control links

The admin key is a Worker secret. Never put it in `index.html`, browser JavaScript, or a public repository.

### Example create request

```json
{
  "id": "sample-game",
  "slug": "sample-game",
  "title": "Sample Game",
  "description": "A short description.",
  "thumbnailUrl": "https://cdn.example.com/sample.webp",
  "gameUrl": "https://provider.example.com/game",
  "iframeUrl": null,
  "category": "Arcade",
  "tags": ["casual", "quick-play"],
  "developer": "Example Studio",
  "releaseDate": "2026-11-28",
  "popularityScore": 0,
  "playCount": 0,
  "rating": null,
  "featured": false,
  "verified": false,
  "mobileCompatible": true,
  "multiplayer": false,
  "supportedControls": ["Keyboard", "Touchscreen"],
  "sourceProvider": "Example Provider",
  "embedPermissions": {},
  "embedStatus": "not_configured",
  "availabilityStatus": "catalog_only"
}
```

Game and iframe URLs must use HTTPS. Setting `embedStatus: "allowed"` additionally requires an iframe URL and `embedPermissions.allowEmbedding: true`. This is an explicit catalog assertion; the API does not bypass provider frame restrictions.

## Reusable catalog helpers

The module exports `addGame`, `editGame`, `removeGame`, `searchGames`, `filterGames`, `sortGames`, `getGamesByCategory`, and `getSimilarGames`. These helpers accept the D1 database binding and can also be reused by future trusted Worker routes or admin tools.

## Frontend integration

The homepage and catalog routes request records from the API. Catalog browsing is server-filtered and paginated; game records are not hardcoded into the frontend. The existing homepage collection IDs remain editorial navigation metadata, not the game database.

The frontend uses a bounded first-page request and server-side search/category filtering. Further collection curation and automated recommendations are separate future work.
