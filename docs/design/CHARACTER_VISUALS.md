# The Ledger — Prototype Character Visual Direction

Status: vertical-slice art direction. These choices define the playable prototype look, but biography details remain adjustable until narrative canon is locked.

## Shared visual language

The crew should read as capable modern criminals/investigators rather than superheroes or soldiers.

- Contemporary grounded clothing
- Practical concealed or low-profile equipment
- Distinct silhouettes at isometric gameplay scale
- No matching uniforms
- Avoid exaggerated tactical armor unless story context specifically calls for it
- Weapons and gear should reinforce combat role
- Each crew member must remain identifiable when reduced to a small sprite

Gameplay sprites should prioritize silhouette and role clarity over facial detail.

## Knox — Crew Leader / Enforcer

### Read at a glance

Balanced, controlled, confident. Knox should look like the person everyone else instinctively checks before making the next move.

### Prototype silhouette

- Medium build
- Upright, composed stance
- Jacket or overshirt over practical street clothes
- Sidearm as primary visible weapon
- Cleaner silhouette than Dom; less specialized equipment than Vic

### Visual keywords

Controlled, deliberate, capable, understated authority.

### Gameplay read

Knox should visually communicate "balanced leader," not tank or sniper.

## Vic — Sharpshooter

### Read at a glance

Lean, observant, distance-focused. Vic should look like someone who notices angles and exits before everyone else does.

### Prototype silhouette

- Leaner build than Knox and Dom
- Long gun/rifle silhouette must be visible even at gameplay scale
- Jacket or fitted outerwear that does not broaden the silhouette
- Minimal bulky equipment
- Slightly lower or more guarded stance when armed

### Visual keywords

Precise, patient, alert, technical.

### Gameplay read

The rifle silhouette should make Vic recognizable as the long-range specialist before the player reads a UI label.

## Dom — Breacher / Bruiser

### Read at a glance

Broad, durable, close-range problem solver. Dom should immediately look like the crew member you send through the bad doorway first.

### Prototype silhouette

- Broadest/heaviest crew silhouette
- Heavier coat, vest, or reinforced outer layer
- Shotgun or compact breaching weapon
- More visibly substantial equipment than Knox or Vic
- Lower center of gravity / planted stance

### Visual keywords

Heavy, reliable, intimidating, protective.

### Gameplay read

Dom must visually support his high-HP/high-DEF role without looking like a military juggernaut.

## Gameplay sprite requirements

Initial vertical-slice character art should provide:

- Neutral idle pose
- Isometric/three-quarter presentation appropriate to the board
- Transparent background
- Clear weapon silhouette
- Enough vertical room for the existing HP bar and name label
- Consistent scale across the crew
- Enemy sprites distinguishable from crew at a glance

Recommended working canvas per unit: **128×128 or larger source**, downscaled in Godot as needed. Do not permanently bake UI, health bars, names, selection rings, or shadows into the art.

## Portrait direction

Dialogue portraits can later use higher-detail bust art derived from the same visual identities. Portrait work should wait until the gameplay silhouettes are approved.

## Not yet locked

- Exact ages
- Ethnicity
- scars/tattoos
- exact clothing brands/styles
- hair/facial-hair details
- personal histories
- final weapons/models

Those remain creative-direction decisions rather than implementation assumptions.
