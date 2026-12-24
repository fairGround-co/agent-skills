---
name: map-kit
description: Route fairGround mapping work across basemaps, geometry, rendering, map UI, and app-owned GIS data. Use when integrating or changing map packages, MapLibre GL, PMTiles, overlays, projections, or map editing.
---

Check the consuming app's `package.json` and lockfile for installed `@fairground-co/map-*` versions. Read `docs/design.md` and `docs/gis-sources.md` in [`fairGround-co/map-kit`](https://github.com/fairGround-co/map-kit) for versioned contracts and GIS guidance. Consult [docs-research](../docs-research/SKILL.md) before coding against unfamiliar MapLibre GL v6 or PMTiles v4 APIs.

## Package routing

| Work | Where it belongs |
| --- | --- |
| `@fairground-co/map-basemap` | `fairGround-co/map-kit`. Node CLI `fg-basemap`, `fairground-basemap/1` manifest schema, browser-safe `./client` helpers, and regional overlays. |
| `@fairground-co/map-geometry` | `fairGround-co/map-kit`. Pure planar and geodesic geometry and reducer, with zero React, DOM, or WebGL dependencies. |
| `@fairground-co/map-runtime` | `fairGround-co/map-kit`. `MapView`, styles, color normalization, hit-testing, and `transformRequest` hooks, with zero `@fairground-co/core` dependency. |
| `@fairground-co/map-chrome` | `fairGround-co/design-system`. Presentation-only React shell, tool rail, modifier HUD, and hover/pin card, with zero dependencies on `maplibre-gl`, `pmtiles`, or `@fairground-co/map-runtime`. |
| PostGIS / MVT SQL | Each app owns its SQL in its API. Move repeated generic database helpers only to `fairGround-co/db-kit`. |

## Invariants

- Configure the MapLibre GL v6 ES worker explicitly and verify that the map renders in a production build. Compile-only checks miss blank maps caused by worker setup failures.
- In browser code, import basemap helpers exclusively from `@fairground-co/map-basemap/client`. The root entry is Node-only.
- In `@fairground-co/map-runtime`, read `--map-*` and contract CSS custom properties from the map container DOM and provide neutral fallbacks.
- Tag every projection boundary with an explicit CRS and linear unit. Specify international feet (0.3048 m) or US survey feet (1200/3937 m, as in `EPSG:3433`). A bare `"feet"` is ambiguous. Distinguish metric UTM from Web Mercator, whose local ground length is approximately the projected length times `cos(latitude)`.
- Use restrictive attribute allow-lists for public basemap overlays. Exclude parcel owner names, assessed values, and tax fields. Keep sensitive or licensed parcel overlays separately classified as application assets.
- Use tile geometry only for display and picking. Fetch the complete authoritative geometry before editing.
