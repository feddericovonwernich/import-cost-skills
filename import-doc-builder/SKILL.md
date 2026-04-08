---
name: import-doc-builder
description: Build or update product import analysis markdown documents from supplier or product sources of any kind. Use for extracting supplier and product specs, creating or updating document sections, running quantity-based logistics calculations, rough sea/air shipping estimates, and EXW-based pre-estimates. Ask targeted follow-up questions when critical data is missing.
---

# Product Import Analysis Doc Builder

Create structured import documents from mixed data sources (web pages, PDFs, screenshots, existing notes, or user-provided values).

This skill is source-agnostic: Alibaba is a common input, not a requirement.

## When to use

- The user wants a new sourcing/import markdown document created from one or more links.
- The user wants an existing document updated with new supplier data, specs, pricing, or calculations.
- The user asks for quantity-based space/weight calculations.
- The user asks for rough air/sea freight estimates and pre-import cost views (for example EXW + freight).

## Do not use

- Final customs/legal classification decisions (for example official HS code determination).
- Binding freight quotes or guaranteed transit times.
- Safety/compliance claims that are not present in source data.

## Principles

- Be evidence-first: extract from provided sources before asking.
- Be source-agnostic: accept any credible source, not only Alibaba.
- Be explicit about assumptions and missing fields.
- Do not fabricate values.
- Keep formulas visible so users can audit calculations.

## Socratic intake flow

When critical data is missing, ask targeted questions to unlock calculations.

Ask for these in priority order:

1. Target document path (new or existing).
2. Quantity for each product/listing.
3. Per-unit package dimensions (L x W x H) and gross weight.
4. Unit price and incoterm (EXW/FOB/CIF/DDP) if cost estimates are requested.
5. Origin and destination country/city/port or airport (if route-specific estimate is needed).

Optional clarifiers:

- Currency preference.
- Which variants to include/exclude.
- Whether to combine products in one shipping scenario.

If still missing after questions, continue with partial output and mark missing data under `Assumptions used`.

## Data extraction workflow

1. Gather sources from user prompt and existing document links.
2. Extract normalized fields:
   - Supplier: name, location, contact, website, platform metrics.
   - Product/listing: model, materials, dimensions, packaging, weights, MOQ, lead time, certifications.
   - Pricing: unit price, price tiers, incoterm if available.
3. Convert units to a consistent format:
   - Dimensions in `cm`, weight in `kg`, volume in `m3` and `ft3`.
4. Track origin of key fields:
   - URL/source or "Provided by user".
5. Flag conflicts (for example two different package sizes) and ask one focused follow-up if the conflict affects calculations.

## Document behavior

Support both create and update workflows.

- If the file does not exist: create a new markdown document.
- If the file exists: update sections in place by heading.
- Preserve unrelated user notes.
- Refresh only sections requested or impacted by new data.

### Template conformance (strict)

When the user asks for exact format, treat the existing document format as locked.

- Do not rename the document title.
- Do not change heading names, heading order, or bullet label wording.
- Do not collapse detailed bullet lists into short summary bullets.
- Keep the same language style used by the file (for example Spanish/English mix).
- Keep numeric formatting style consistent with the file (for example decimal places, thousand separators).
- If a new section is required by user request, append it without altering existing section shapes.

Before finishing, run a template checklist:

1. Title unchanged.
2. Existing heading names unchanged.
3. Existing heading order unchanged.
4. Existing field labels preserved.
5. Calculation basis matches template rules below.

Preferred section layout:

1. `## Supplier`
2. `## Listings`
3. `## Pre-calculations (<qty> units)`
4. `## Rough shipping estimate (<qty> units)`
5. `## EXW-based estimate (still before import costs)` (only when EXW price is available)
6. `## Assumptions used`
7. `## Data sources`

If multiple listings exist, number them:

- `### 1) <listing name>`
- `### 2) <listing name>`

## Calculation rules

Use these formulas unless the user provides different rules:

- Per-unit volume (cm3): `L x W x H`
- Total volume (cm3): `per-unit volume x quantity`
- Total volume (m3): `cm3 / 1,000,000`
- Total volume (ft3): `m3 x 35.3147`
- Total gross weight (kg): `unit gross weight x quantity`

Packaging/weight basis priority (important):

1. If `Selling unit package` and `Gross weight per unit package` are available, use those for logistics calculations.
2. Else use `Single package size` and `Single gross weight`.
3. Else use clearly labeled assumptions and ask a targeted follow-up.

Always state which basis was used.

### Ocean LCL rough estimate

- Chargeable RT: `max(CBM, metric tons)` where `metric tons = kg / 1000`
- Practical minimum: many forwarders charge minimum `1.0 CBM` for LCL; mention when applied.
- Default rough ranges (if user gives no lane-specific rates):
  - Line-haul: `USD 90-190` per RT/CBM
  - Origin + destination local charges: `USD 350-900` per shipment

### Air freight rough estimate

- Volumetric kg: `CBM x 167`
- Chargeable kg: `max(actual kg, volumetric kg)`
- Default rough ranges (if user gives no lane-specific rates):
  - Air rate: `USD 4.5-8.5/kg`
  - Handling/docs: `USD 120-700` depending on shipment size

### EXW-based pre-estimate

When EXW price is provided:

- Goods value: `EXW unit price x quantity`
- EXW + ocean: `goods value + ocean estimate range`
- EXW + air: `goods value + air estimate range`
- Per-unit totals: `total range / quantity`

Always include this disclaimer in shipping/cost sections:

`These estimates are still before duties, taxes/VAT, customs clearance, destination local charges, and last-mile delivery.`

## Output requirements

- Keep outputs concise but audit-friendly.
- Show formulas and final values.
- Use consistent units and decimal formatting.
- Identify when values are assumptions.
- If any critical field is missing, add a short `Missing to refine estimate` list.

## Minimal template for new files

```markdown
# <Product Name>

## Supplier
- Name:
- Location:

## Listings
### 1) <Listing name>
- Listing URL:
- Model:

## Pre-calculations (<qty> units)
- ...

## Rough shipping estimate (<qty> units)
- ...

## Assumptions used
- ...

## Data sources
- <url or source note>
```
