# Family Relay area maps

Offline street maps for the Family Relay app (familyrelay.co.uk). The app downloads the map for its own area once and keeps it on the phone, so the map works with no signal.

- One file per grid cell of about 20 by 22 km across the UK, with about 5 km of overlap round each cell.
- Format: PMTiles (Protomaps basemap vector tiles), zoom 0 to 15 (14 in the densest cells).
- Files are attached to the releases of this repository (tag `cells-N` holds grid columns 6N to 6N+5); each release also carries `index-N.tsv`.

## Licence and attribution

Map data © OpenStreetMap contributors, available under the Open Database License (ODbL 1.0): https://www.openstreetmap.org/copyright. These files are a derived database, extracted from the Protomaps daily build (https://protomaps.com), and are offered under the same licence.
