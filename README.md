# Freshmart-Case-Study-


## Project overview

FreshMart is a mid-sized grocery chain operating **42 stores** across Gauteng, Western Cape and KwaZulu-Natal, with Large, Medium and Express formats. Leadership reported approximately **6% year-on-year growth in footfall**, while revenue remained broadly flat. The business question was whether customers were spending less per visit, where that pattern was concentrated, and what FreshMart could do about it.

This case study turns that broad concern into measurable questions, analyses the supplied 2025 dashboard summaries, assesses competing explanations and proposes a controlled basket-recovery pilot. **The reported footfall increase is part of the case brief; it cannot be independently verified from the available workbook.**

## Business questions

1. Is average **basket value (ZAR per completed transaction)** declining, and by how much?
2. Are the patterns different by month, province, store format, store, loyalty status, stockout exposure or competitor timing?
3. Is the apparent decline caused by fewer items, changing prices, customer mix, stock availability or competition?
4. Which interventions can recover basket value **without sacrificing gross margin or transaction volume**?

## KPI definitions

| Metric | Definition | Availability |
|---|---|---|
| Valid sales | Sum of numeric, non-negative basket values; missing values are not treated as zero | Available |
| Transactions | Number of recorded completed transactions | Available |
| Average basket value | Valid sales ÷ valid transactions | Available |
| Units per basket | Total purchased units ÷ valid transactions | Not available in summary |
| Footfall | Count of store visits | Not available in source workbook |
| Conversion | Completed transactions ÷ footfall | Not calculable |
| Customer trip frequency | Transactions per identified customer over a defined period | Not reliably calculable |
| Like-for-like YoY growth | Same-store, same-period change versus prior year | Not calculable without 2024 data |

**Analysis period:** January–December 2025. January-to-December comparisons are *within-year*, not year-on-year comparisons.

## Executive findings

| Measure | Finding |
|---|---:|
| 2025 valid sales | **R17,696,114** |
| Recorded transactions | **64,330** |
| Full-year average basket value | **R275.08** |
| January average basket | **R299.82** |
| December average basket | **R248.56** |
| January-to-December basket change | **−R51.26 (−17.1%)** |
| January-to-December transaction change | **+9.6%** |
| January-to-December monthly sales change | **−9.1%** |

**Main conclusion:** The dashboard shows a substantial decline in average rand basket value during 2025, even as transaction counts increased between January and December. The evidence does **not** yet prove that individual customers bought fewer items, or establish a single causal driver.

### Segment findings

- **Loyalty:** R294.12 average basket for loyalty transactions versus R259.79 for non-loyalty transactions, a difference of **R34.33 (+13.2%)**. This is an association, not proof that membership causes higher spending.
- **Stockouts:** R232.24 average basket for **606 stockout-matched transactions** versus R275.49 without a recorded match. An unmatched transaction is not proof that stock was available.
- **Competition:** R285.58 before a recorded competitor opening versus R225.09 on or after opening. Different store and time mixes, together with missing dates, prevent a causal conclusion.
- **Store formats:** Express R273.05; Large R274.34; Medium R276.69 average basket. Differences in the pooled 2025 means are relatively small.
- **Provinces:** Gauteng R274.26; KwaZulu-Natal R277.96; Western Cape R274.61 average basket. These pooled comparisons do not reveal within-segment changes over time.

## Competing hypotheses

| Hypothesis | Supporting evidence to test | Evidence that would weaken or reject it | Current assessment |
|---|---|---|---|
| Product availability | Lower same-store basket values on verified stockout days | No difference after matching store, period and product exposure | Descriptive signal; causal test pending |
| Competition | Lower basket values after a nearby competitor opens versus matched control stores | No differential change after opening | Descriptive signal; incomplete competitor dates |
| Customer or trip mix | Greater share of lower-value trips explains chain-wide decline | Basket value falls within stable customer/store cohorts after mix adjustment | Not resolved |
| Pricing and product quantities | Units per basket decline or price/category mix shifts | Stable units and mix-adjusted spend | Not testable from current summaries |
| Store operations or shopping day | Lower baskets on specific days, shifts or high-queue periods | No effect within matched stores and comparable periods | Not testable from current summaries |

**Analytical safeguard:** A difference between groups is not evidence of causation. A fair test needs comparable before/after periods, stable cohorts and control stores.

## Data preparation and quality

The supplied dashboard contains **pre-aggregated 2025 pivot-style summaries**, not the original row-level point-of-sale data. The analysis uses monthly, provincial, format, loyalty, stockout, competitor and store summary views.

| Quality check | Observed issue / treatment |
|---|---|
| Transaction count | 64,330 records reported; source-to-export reconciliation still required |
| Invalid basket values | Zero excluded baskets reported in the supplied consolidated export |
| Missing customer IDs | 35,674 (55.5%); do not assume anonymous shoppers are data errors |
| Missing competitor dates | 43,728 (68.0%); exclude these from eligible before/after comparisons |
| Stockout matches | 606 (0.94%); verify completeness of the stockout feed |
| Store coverage | Case brief describes 42 stores; supplied store summary lists 36 named stores |
| Historical coverage | 2025 only; no 2024 comparator supplied |
| SKU-level quantities and basket bands | Not available in the summary; cannot calculate units per basket or basket-size distributions |
| Shopping day / weekday | Not available from the monthly aggregates |

**Derived fields used in the summaries:** month, loyalty group, stockout-match status and competitor-opening timing. For a transaction-level rebuild, derive weekday/weekend, basket-value bands, units per basket, store-format group and like-for-like store flags. The latter fields are **proposed**, not claimed to have been calculated in the supplied dashboard.

### Recommended source-level validation

1. Reconcile original transaction IDs, row counts and sales totals to the export by month and store.
2. Check duplicates, refunds, negative amounts, VAT treatment and missing/invalid basket values.
3. Join transactions to the **Stores** table using validated store IDs; reconcile all 42 stores.
4. Join stockouts by **store ID and event date**, verifying the event granularity and completeness before interpretation.
5. Add SKU quantities, prices, promotions, product categories, margins, footfall and prior-year transactions.
6. Compare basket changes both **within stable groups** and after adjusting for changes in segment weights.

## Recommendations and pilot design

The following are **illustrative planning estimates**, not approved budgets, supplier quotes or guaranteed outcomes.

| Priority | Intervention | Proposed owner | Indicative cost | Pilot success criterion |
|---|---|---|---:|---|
| 1 | Improve availability and reorder triggers at exposed stores | Retail Operations + Merchandising | R40k–R80k | Stockout rate down 20%; basket uplift versus controls |
| 2 | Test complementary product bundles | Merchandising + Pricing | R60k–R120k | Basket value up 3% versus controls, with positive incremental gross profit |
| 3 | Test targeted loyalty sign-ups and offers | CRM + Store Managers | R25k–R60k | Conversion up 2 percentage points; incremental margin exceeds cost |
| 4 | Build SKU-level price/quantity diagnostics | Pricing + BI | R20k–R45k | Complete pilot SKU joins and calculate units per basket |
| 5 | Reconcile stores, history and source records | BI + Finance | R30k–R65k | All 42 stores accounted for; source totals reconciled |

**Total indicative envelope: R175k–R370k.**

**Evaluation approach:** Establish a four-week baseline, then run a six-to-eight-week controlled pilot. Randomise comparable stores where feasible; otherwise match treatment and control stores on format, province, prior basket value and transaction volume. Use a pre-specified difference-in-differences comparison. Track **incremental average basket value**, transactions, units per basket, gross margin, availability and promotion spend. Scale only if incremental gross profit exceeds total intervention cost and guardrails are met.

## Suggested repository structure



The folders above are a **suggested layout**. Only add files that you are authorised to publish. Do not commit customer-identifiable or commercially confidential point-of-sale records.

## How to explore the project

1. Download the Excel workbook from `dashboards/` and open the **DASHBOARD** tab.
2. Use the dimension/category dropdowns to inspect segment-level **KPI cards**. The charts themselves show fixed labelled source views rather than responding to native PivotTable slicers.
3. Read **EXECUTIVE SUMMARY**, **GLOSSARY & DEFINITIONS**, **ACTION PLAN** and **DATA QUALITY**.
4. Open the PowerPoint in `presentations/` for the 15-slide steering-group narrative and recommended decision.
5. Use the `Pivot_*` sheets to trace the published summary values.

## Tools and methods

- **Microsoft Excel:** summary tables, formulas, charts and dashboard presentation.
- **Microsoft PowerPoint:** executive storytelling and intervention proposal.
- **Business analysis:** KPI definition, descriptive segmentation, hypothesis testing framework, data-quality assessment, control-store pilot design and proposed difference-in-differences evaluation.

Databricks SQL and Power BI can support a future transaction-level implementation, but this repository does **not** claim that the attached summary workbook proves those transformations or tests were executed.

## Limitations

This is a **descriptive case study based on supplied dashboard summaries**. It does not verify the case brief's +6% footfall figure, establish year-on-year basket erosion, identify item-count changes, calculate customer-level repeat frequency or demonstrate that stockouts, loyalty or competition caused the decline. Any such conclusions require the missing source data and controlled analysis.

## Project takeaway

> **FreshMart's problem is not simply how many shoppers enter the stores; it is how much value each completed shopping trip generates.** The 2025 data establish a clear within-year fall in average basket value. The next decision is to test targeted recovery actions, with reliable data and controls, before committing to a chain-wide rollout.

---

**Author:** Nompumelelo Mkolo  
**Portfolio focus:** Business analysis · Retail analytics · Data quality · Executive dashboards · Evidence-based decision-making

