# Did more buyers drive marketplace growth?

A sales team sees gross merchandise value (GMV) rise by a third. Before increasing the acquisition budget, I would ask whether more people bought something or the same number of orders simply got larger.

## Try it in Supabase

Copy [report.sql](report.sql) into the Supabase SQL Editor and run it as one statement. It uses synthetic orders, creates no tables and needs no application data. To test locally with Node.js 22+, run `npm ci` and `node check.mjs`. The test uses PGlite, an embedded PostgreSQL build, inside a read-only transaction.

| March 2026 | GMV | Orders | Buyers | Average order | Fees | Prior-day retention |
|---|---:|---:|---:|---:|---:|---:|
| 1 | $300 | 3 | 3 | $100.00 | $15 | — |
| 2 | $400 | 3 | 2 | $133.33 | $20 | 33.33% |
| 3 | $0 | 0 | 0 | — | $0 | 0% |

**Larger orders explain the increase.** On March 2, one returning buyer placed two orders worth $300 together. That buyer accounted for 75% of GMV. I would check whether this concentration persists over a month before using the spike to forecast demand.

Only paid orders count. Fees assume a flat 5% take rate. Retention counts distinct buyers who bought again the next day, divided by the prior day’s distinct buyers. Missing baselines and undefined averages stay null. The final day tests an empty trading day.

## Using the result with an AI assistant

Give an assistant only the aggregate rows above and the prompt below. This is a manual handoff, with no model or database credentials required.

> Compare March 1 and 2. Quantify changes in GMV, order count, buyers and average order value. Explain which figures are insufficient to estimate buyer concentration. Suggest one follow-up query.

Check its answer against the table. The precise 75% concentration requires buyer-level totals and cannot be inferred from the daily aggregates alone. In a live deployment I would expose an approved aggregate view to the assistant and keep buyer records private.
