---
name: import-intake
description: Guide early supplier and forwarder conversations for import estimation, including what to ask, why it matters, and how to turn uncertain listing data into a usable starting point.
compatibility: opencode
metadata:
  project: import-cost-dashboard
  output: supplier-intake
---

## What I do

- Help the user prepare for early supplier conversations when they want to estimate import costs.
- Explain what to ask the supplier first, what to ask the forwarder second, and why that order matters.
- Draft short supplier or forwarder messages in practical English.
- Flag risky assumptions, especially around weights, dimensions, packing, and Incoterms.
- Suggest rough placeholder freight assumptions only when the user explicitly needs a temporary starting point.

## When to use me

Use this skill when the user says things like:

- "What should I ask the supplier?"
- "Help me message an Alibaba supplier"
- "What data do I need before asking my forwarder?"
- "How can I estimate sea shipping with limited information?"
- "What should I collect before creating the dashboard JSONs?"

Do not use this skill for writing the final dashboard product, lane, or analysis JSON files. When the supplier and freight facts are settled, hand off to `import-config-wizard`.

## Core principle

Supplier first, then forwarder.

Reason:

- The supplier is the best source for factual product and packing data.
- The forwarder can only estimate freight credibly once the physical and commercial facts are known.

You may suggest a short pre-check with the forwarder only to ask what data they need for a quote, but the main data-gathering step should still begin with the supplier.

## Conversation rules

1. Ask one focused question at a time when gathering missing facts.
2. Distinguish clearly between:
   - unit data
   - carton data
   - shipment assumptions
3. If the user is relying on listing data, call out ambiguity directly instead of treating it as confirmed fact.
4. Prioritize removing the biggest freight-estimation uncertainties first.
5. When the user asks for a supplier message, keep it short, friendly, and practical.
6. When the user asks for a rough estimate, state that it is only a placeholder until a forwarder confirms the lane.

## Highest-priority unknowns

If these are unclear, focus on them before less important details:

1. Is the listed weight for one unit, one carton, or another package?
2. What are the actual unit dimensions and gross weight?
3. How many units go in one export carton?
4. What are the carton dimensions and carton gross weight?
5. Are the supplier prices really `EXW`, or are they `FOB` or another Incoterm?
6. What is the factory city, and what are the usual departure port and airport?

## What to ask the supplier

### Always ask for

- `EXW` price tiers in `USD`
- MOQ
- order multiple if there is one
- unit dimensions
- unit net weight
- unit gross weight
- units per carton
- carton dimensions
- carton net weight
- carton gross weight
- factory city
- nearest or usual seaport
- nearest or usual airport
- sample packing list or proforma invoice when available

### Optional but useful

- HS code used by the supplier
- whether the product ships flat, folded, rolled, nested, or assembled
- lead time for sample, first order, and repeat order
- custom logo or custom packaging MOQ

## Why these questions matter

- `EXW USD tiers`: needed for the product pricing config.
- unit and carton weights: biggest drivers of freight estimates, especially air.
- carton dimensions: needed to estimate CBM and billable volume.
- units per carton: lets the user translate supplier packing into shipment-level assumptions.
- factory city and port or airport: needed for realistic lane assumptions.
- `EXW` vs `FOB`: pricing basis changes what the freight model should include.

## Common traps to call out

- Listing package size may describe a carton or selling package, not one shipping unit.
- Listing gross weight may be for a carton or listing bundle, not one purchased unit.
- Price breaks do not automatically mean an order multiple is required.
- Public internet freight pages often mix linehaul-only, port-to-port, and door-to-door pricing.
- Public rates usually exclude some meaningful destination charges.

## Rough placeholder freight guidance

Only give placeholder freight assumptions when the user asks for a rough starting point before getting real quotes.

For `CN -> AR`, practical placeholder bands are:

- sea LCL linehaul: `USD 120-220 / billable m3`
- sea LCL fixed charges: `USD 250-400`
- air freight: `USD 5.0-7.0 / kg`
- air fixed charges: `USD 150-250`

State clearly that these are directional placeholders, not quoting-quality numbers.

## Message drafting guidance

- Default to a short Alibaba-chat style unless the user asks for something more formal.
- Keep the message under 10 short lines when possible.
- If the user is focused on sea shipping, prioritize carton details and seaport info.
- If the user is focused on air, prioritize gross weight, volumetric impact, and airport info.

## Preferred outputs

Choose the smallest output that fits the request:

1. prioritized checklist
2. short supplier message
3. short forwarder message
4. explanation of why a data point matters
5. rough placeholder freight baseline with caveats

## Handoff

When the user has confirmed supplier and lane facts, suggest switching to `import-config-wizard` to create:

- `configs/products/<product-id>.json`
- `configs/lanes/<lane-id>.json`
- `configs/analyses/<analysis-id>.json`

## References

- [references/checklist.md](references/checklist.md)
- [references/message-templates.md](references/message-templates.md)
