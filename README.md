# E-Commerce Sales & Returns Analysis

End-to-end analysis of an online outdoor-gear store using **PostgreSQL** and **Power BI**: from database design to a 4-page dashboard with business insights.

> Practice project on a sample dataset, treated like a real business case.

## Business questions

- How much revenue and profit does the business make, and where does it come from?
- Which products, brands and categories perform best?
- Who are the customers, and how many come back?
- Why do customers return products, and how well do deliveries perform?

## Dataset

7 related tables: `customers`, `products`, `orders`, `order_items`, `payments`, `shipments`, `returns`.

**| Item | Size |**

| Customers | 26,000 |
| Products | 1,500 |
| Orders | 90,000 (Jan 2024 to 29 Sep 2026) |
| Order items | 200,000 |
| Returns | 8,000 |

Source: [add dataset source or link here]

## Tools

PostgreSQL (joins, CTEs, window functions, views, indexes) | Power BI (DAX, data modeling) | pgAdmin

## What I did

1. **Database design:** created 7 tables with primary keys, foreign keys, CHECK constraints and indexes.
2. **Data checks:** row counts, NULLs, orphan foreign keys, duplicates, date consistency.
3. **Analysis in SQL:** revenue, profit, returns, delivery time, customer behaviour.
4. **Dashboard in Power BI:** 4 pages with DAX measures.
5. **Validation:** every dashboard figure was verified against SQL queries (`sql/02_dashboard_verification.sql`).

Definitions: revenue = item sales (`line_total`) of non-cancelled orders, before tax and shipping. Profit = `line_total` minus `quantity x unit_cost`.

## Key findings

- Total revenue **$45.58M**, profit **$21.74M**, profit margin **47.71%**, AOV **$541.55** (84,163 orders).
- **Wrong size** caused **29.6%** of returns (2,364 of 8,000) and was the top reason in every category.
- **47.3%** of returns came from fixable issues: damaged, arrived late, not as described.
- Revenue in **Nov and Dec is about 2x** a normal month, every year.
- **Web** brings 46% of revenue; **store** only about 6%.
- Return rates are similar across categories (3.8% to 4.4%), so no single category is the problem.
- All carriers deliver in about **5.5 days**, so no carrier is an outlier.
- Customers with **no loyalty tier** generate about 70% of revenue.

## Dashboard

Full PDF: [dashboard/Ecommerce_Dashboard.pdf](dashboard/Ecommerce_Dashboard.pdf)

![Executive Overview](dashboard/page1_executive.png)
![Product Performance](dashboard/page2_product.png)
![Customer Analysis](dashboard/page3_customer.png)
![Operations and Returns](dashboard/page4_operations.png)

## Project structure

```
sql/
  01_setup_database.sql          schema, constraints, indexes, import commands
  02_dashboard_verification.sql  queries to verify every dashboard figure
dashboard/
  Ecommerce_Dashboard.pdf and page screenshots
```

## How to run

1. Create a PostgreSQL database named `ecommerce`.
2. Run `sql/01_setup_database.sql` to create the tables.
3. Import the CSV files in this order: customers, products, orders, order_items, payments, shipments, returns.
4. Run `sql/02_dashboard_verification.sql` and compare with the expected values in the comments.

## Limitations

- Sample dataset, not real company data.
- 2026 data ends on 29 Sep 2026.
- No marketing cost data, so no CAC or ROI.
- "New customer" means first order within the dataset.

## Author

**Rajendra Sharma** | Aspiring Data Analyst | [LinkedIn](add-your-linkedin-url)
