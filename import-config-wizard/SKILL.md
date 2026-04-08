---
name: import-config-wizard
description: Guide creation of import cost dashboard product, lane, and analysis JSON configs one focused question at a time.
compatibility: opencode
metadata:
  project: import-cost-dashboard
  output: config-json
---

## What I do

- Help create a new `product`, `lane`, `analysis`, or the full dashboard config workflow.
- Ask one focused question at a time and wait for the answer before moving on.
- Validate required fields, numeric ranges, IDs, and cross-references before proposing files.
- Preview JSON and ask for confirmation before creating any file.

## When to use me

Use this skill when the user wants to add new dashboard configs under `configs/products`, `configs/lanes`, or `configs/analyses`.
Do not use this skill for generic freight math changes, engine changes, or editing unrelated docs.

If the user is still unsure what to ask the supplier or forwarder, or is working from ambiguous marketplace listing data, use `import-intake` first and return here after the factual product and lane inputs are clearer.

## Conversation rules

1. Start by asking which workflow the user wants:
   - `product`
   - `lane`
   - `analysis`
   - `full workflow`
2. Ask exactly one focused question at a time.
3. After each answer, validate it before asking the next question.
4. If an answer is invalid, explain the issue briefly and ask only for the corrected value.
5. Before writing files, show the exact JSON preview for every file to be created.
6. Ask for explicit confirmation like `create files` before making any file changes.

## Validation rules

### Shared

- IDs must be lowercase kebab-case and should match the target filename stem.
- `schema_version` should be `1.0.0` unless the repo has been updated elsewhere.
- Preserve numeric precision the user provides unless repo conventions clearly require rounding.

### Product configs

Collect and validate:

- `id`
- `name`
- `minimum_order_quantity`
- `order_multiple` when applicable
- shipping unit dimensions and gross weight
- EXW tier pricing (`min_quantity`, optional `max_quantity`, `unit_price_usd`)
- optional supplier metadata, notes, tags, and source refs

Checks:

- first EXW tier starts at `1`
- non-final tiers need integer `max_quantity`
- only the final tier may use `null` for `max_quantity`
- tiers must be continuous and non-overlapping
- numeric values must be positive

### Lane configs

Collect and validate:

- `id`
- origin and destination country codes
- origin and destination labels
- sea LCL low/high linehaul and fixed charges
- air low/high per-kg rates and fixed charges
- optional lane-specific volumetric or billable defaults
- optional source refs and notes

If the user does not have lane assumptions yet, do not force guesses. Recommend gathering supplier packing facts first and then asking the forwarder for sea and air estimates.

Checks:

- every low value must be less than or equal to the matching high value
- numeric freight values must be non-negative

### Analysis configs

Collect and validate:

- `id`
- `product_id`
- `lane_id`
- quantity sweep start/end/step
- transport modes if the user wants to limit them
- budget thresholds
- `diminishing_returns_rules`
- optional notes

Checks:

- referenced `product_id` and `lane_id` must exist or be created in the same workflow
- `end_quantity >= start_quantity`
- `step_quantity > 0`
- evaluated quantities should respect product MOQ and order multiple when known

## Recommended question order

### Product workflow

1. What product are we creating: `id` and display name?
2. What are MOQ and order multiple?
3. What are the shipping unit dimensions and gross weight?
4. What EXW price tiers should be used?
5. Do you want to add supplier info, notes, tags, or source refs?

### Lane workflow

1. What lane `id` should we use?
2. What are the origin and destination country codes and labels?
3. What sea LCL low/high rates and fixed charges should be stored?
4. What air low/high rates and fixed charges should be stored?
5. Do you want optional source refs or notes?

### Analysis workflow

1. What analysis `id` should we use?
2. Which `product_id` and `lane_id` should it reference?
3. What quantity sweep should it use?
4. Which transport modes should it include?
5. What budget thresholds and `diminishing_returns_rules` should it use?

### Full workflow

Create the product first, then lane, then analysis.
Do not ask analysis questions until product and lane IDs are settled.

## Preview format

Before writing, present a compact summary:

- file path
- filename stem / id
- key assumptions that were inferred

Then show each JSON preview in a fenced `json` block.

## File targets

- Product: `configs/products/<product-id>.json`
- Lane: `configs/lanes/<lane-id>.json`
- Analysis: `configs/analyses/<analysis-id>.json`

## Final step

After confirmation, create only the approved files and then summarize what was written.
