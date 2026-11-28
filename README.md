# Playfield

A responsive browser-game discovery platform foundation, built as a lightweight static site and deployed on Cloudflare Workers.

## Development stages

### Stage 1 — Discovery foundation
- Responsive desktop, tablet and mobile navigation
- Featured-game hero with slide controls
- Data-driven game catalogue and reusable game cards
- Category browsing, search, collection pages and sorting
- Favorites and recently viewed catalogue entries saved locally
- Placeholder routes for sign-in, about, contact, privacy and terms

### Stage 2 — Individual game pages
- Reusable game detail/player template routed by game slug
- Responsive 16:9 player area with configurable aspect ratio
- Explicit HTTPS iframe configuration; no game is embedded by default
- Fullscreen and reload controls
- Optional provider-specific mute messaging via an explicitly configured `postMessage` contract
- Loading, timeout and iframe error states
- Description, tags, category, optional developer, favorites and share action
- Related, popular, recent and recommended catalogue sections

No game URLs are configured yet. A provider must explicitly permit embedding before setting `allowEmbedding: true`. Some websites block framing through their security headers; the page cannot override those restrictions. Cross-origin iframe load events also cannot reliably prove that the game itself rendered successfully.

## Configure a game embed

Add an embed object to the relevant game entry in `index.html` only after verifying the provider's embedding permission:

```js
{
  id: "example-game",
  title: "Example Game",
  category: "Arcade",
  rating: "4.8",
  art: 0,
  desc: "A short game description.",
  embed: {
    url: "https://games.example.com/embed/example",
    allowEmbedding: true,
    aspectRatio: 16 / 9,
    allow: "fullscreen; gamepad; autoplay"
  }
}
```

Mute controls are shown only when a provider-specific message contract is supplied, with a `targetOrigin` matching the iframe URL's origin and explicit mute/unmute messages.

## Run locally

Open `index.html` in a browser. No build step or dependencies are required.

## Hosting

Cloudflare Worker: https://playfield-games.martgeluk11.workers.dev
