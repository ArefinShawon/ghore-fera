# Third-party assets

Every third-party file in the game is listed here with its source and license.
Files whose license forbids public redistribution live in the private assets
repo (`assets_private/`, not in this repo) and are marked **private**.

| Asset | Path | Source | License | Used for |
|---|---|---|---|---|
| Hind Siliguri (Regular, SemiBold, Bold) | `assets/fonts/` | [Google Fonts](https://fonts.google.com/specimen/Hind+Siliguri) | SIL OFL 1.1 (`assets/fonts/OFL.txt`) | All UI text, Bangla and English |
| Tree, Palm Tree, Bushes, Bush with Flowers, Fence, Cow (by Quaternius) | `assets/models/quaternius/` | [Quaternius](https://quaternius.com) via [poly.pizza](https://poly.pizza/u/Quaternius): tree_round [i4QMw4L64D](https://poly.pizza/m/i4QMw4L64D), palm [A6cKJYFsIb](https://poly.pizza/m/A6cKJYFsIb), bushes [J2h3HrO356](https://poly.pizza/m/J2h3HrO356), bush_flowers [U1ymDy8tbY](https://poly.pizza/m/U1ymDy8tbY), fence_rail [r0n40F7FKx](https://poly.pizza/m/r0n40F7FKx), cow [26zM1outCr](https://poly.pizza/m/26zM1outCr) | CC0 1.0 | Courtyard plants, fence; cow for later chores |
| Placeholder sound set (flute + tanpura music, ambience, birds, cow, footsteps, UI tap) | `assets/audio/` | Original, synthesized by `tools/gen_audio.py` (rerun to regenerate; output is deterministic) | Same as this project | Placeholders until real recordings |

## Tools bundled in the repo

| Tool | Path | Source | License |
|---|---|---|---|
| GUT 9.6.1 (unit tests) | `addons/gut/` | [bitwes/Gut](https://github.com/bitwes/Gut) | MIT |
