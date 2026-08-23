# CRM Sales Pipeline | End-to-End Sales Performance Analytics

## Quick Navigation

- [About the Project](#about-the-project)
- [Tech Stack](#-tech-stack)
- [Repository Structure](#repository-structure)
- [What I did?](#what-i-did)
- [Data Validation](#data-validation)
- [SQL Business Analysis](#sql-business-analysis)
- [Power BI Dashboard](#-power-bi-dashboard)
- [Business Questions & Answers](#business-questions--answers)
- [Business Recommendations](#business-recommendations)
- [Getting Started](#-getting-started)
- [Project Workflow](#project-workflow)
- [Project Conclusion](#project-conclusion)

## About the Project

This project presents an end-to-end data analytics workflow for a **B2B CRM sales pipeline**, covering roughly **8,800 sales opportunities** across 85 accounts, 7 products, and 36 sales agents from three regional offices.

The objective was to transform raw transactional CRM data into actionable sales insights by combining **Python (Pandas)**, **PostgreSQL**, and **Power BI**.

The analysis focuses on answering key business questions related to:

- Product and product-series performance
- Sales agent effectiveness
- The relationship between engagement time, deal duration, deal size, and win rate
- Customer segmentation by revenue value

The project follows a complete analytics pipeline:

**Raw Data → Data Validation (Python / Pandas) → PostgreSQL Tables & SQL Analysis → Power BI Dashboard → GitHub → README**

---

# 🛠 Tech Stack

| Category         | Tools            |
|------------------|------------------|
| Programming      | Python           |
| Data Analysis    | Pandas           |
| Notebook         | Jupyter Notebook |
| Database         | PostgreSQL       |
| Visualization    | Power BI         |
| Version Control  | Git & GitHub     |

---

# Repository Structure

```text
project_2/
├── data/
│   ├── accounts.csv
│   ├── products.csv
│   ├── sales_teams.csv
│   ├── sales_pipeline.csv
│   ├── cleaned_sales_pipeline.csv
│   └── data_dictionary.csv
│
├── notebooks/
│   └── 01_data_understanding.ipynb
│
├── SQL/
│   └── 02_CRM_sales_analysis.sql
│
├── PowerBI/
│   └── 03_PowerBI_dashboard.pbix
│
├── images/
│   ├── product_performance.png
│   ├── sales_team_performance.png
│   ├── win_rate_levels.png
│   └── customer_segmentation.png
│
└── README.md
```

---

# What I did?

### 01_data_understanding.ipynb

Data validation in Python (Pandas) across the four source tables (`accounts`, `products`, `sales_teams`, `sales_pipeline`):

- Data type review and correction
- Missing value analysis
- Duplicate row checks
- Negative value checks
- Deal-stage value consistency
- Primary key / foreign key validation
- Date logic validation (engage date before close date)
- Export of the cleaned table (`cleaned_sales_pipeline.csv`) for loading into PostgreSQL

---

### 02_CRM_sales_analysis.sql

Business-oriented SQL analysis performed in PostgreSQL, including:

- Product and product-series revenue and win-rate ranking
- Sales agent performance ranking (win rate, revenue, average deal value)
- Engagement / deal-duration vs. win-rate analysis
- Deal-size vs. win-rate analysis
- Customer (account) segmentation by revenue with CTEs

---

### 03_PowerBI_dashboard_final

Interactive dashboard consisting of **4 analytical pages** with slicers and KPI cards.

---

# Data Validation

Before starting the SQL analysis, the raw CSV data was validated in Python.

### Validation Checklist

1. Data types were reviewed; `engage_date` and `close_date` were converted from `object` to `datetime`.

2. Missing values were investigated: they occur only in `Engaging` and `Prospecting` deal stages (open opportunities without a close date/value yet), while `Won` and `Lost` opportunities contain no missing account values. `subsidiary_of` in `accounts` has expected missing values for non-subsidiary companies.

3. No duplicate rows were detected, and `opportunity_id` is unique.

4. No negative values were found in `revenue`, `employees`, `sales_price`, or `close_value`.

5. `deal_stage` values were checked and contain only the expected categories (`Prospecting`, `Engaging`, `Won`, `Lost`).

6. Foreign key relationships were validated. One inconsistency was found and corrected: the product name `GTXPro` was standardized to `GTX Pro` so it matches the `products` table.

7. Date logic was checked — no opportunity has a close date earlier than its engage date.

--

### Conclusion

Overall: the dataset passed the data validation checks and is ready for SQL-based business analysis, with the caveat that missing `account` values (open, unassigned opportunities) should be excluded from account-level analysis.

---

# SQL Business Analysis

SQL was used in PostgreSQL to answer business questions through aggregation, `FILTER` clauses, joins, `CASE` bucketing, and CTEs.

Main analytical tasks:

- Product and series revenue / win-rate ranking
- Sales agent performance ranking
- Engagement and deal-duration analysis
- Deal-size analysis
- Customer segmentation with CTEs

---

## Key Findings

**Products & series.** GTX Pro ($3.51M, 49.3% win rate), GTX Plus Pro ($2.63M, 49.5%), and MG Advanced ($2.22M, 46.3%) lead by revenue. GTX as a series drives **~73% of total revenue**, while MG Special (~$44K) and GTK 500 (37.5% win rate) trail far behind — a real product-concentration risk if GTX demand ever softens.

**Sales agents.** Reed Clapper (65.4%), Garret Kinder (61.0%), and Donn Cantrell (57.5%) post the top win rates but comparatively modest revenue and deal size. Darcel Schlecht leads on both revenue ($1.15M) and average deal value ($3,304), the best balance of volume and deal quality on the team. If every agent matched that output, total team revenue would grow roughly **3x**.

**Engagement, duration & deal size.** A 31–60 day engagement-to-close window converts best (66.3%), ahead of 0–30 days (57.5%); deals that never move into "Engaging" close at 0%. The 44.8% win rate on "60+ days" is partly pulled down by still-open deals with no close date yet, not purely by slow cycles. Deals under $1K make up **~49% of all opportunities** but convert at only 42.9% vs. a 48.2% blended average — this bracket also holds nearly all lost deals, making it the main drag on the overall win rate.

**Customer segmentation.** Average-value accounts (48 customers) generate **~65% of revenue** ($6.5M) at a 58.3% win rate. A small group of 3 high-value accounts converts best (60.4%), while 34 low-value accounts trail on both revenue ($2.7M) and win rate (55.0%).

---

#  Power BI Dashboard

The dashboard contains **4 analytical pages**.

---

## 1️⃣ Product Performance

Business Question

> Which products and product series generate the most revenue and the best win rate?

KPIs

- Revenue
- Deal Value
- Won Deals
- Win Rate

Visualizations

- Revenue by product
- Win rate by product

<img src="images/product_performance.png" width="900">

---

## 2️⃣ Sales Team Performance

Business Question

> Which sales agents are the most effective?

KPIs

- Revenue
- Deal Value
- Won Deals
- Win Rate

Visualizations

- Revenue by sales agent
- Win rate vs. revenue by agent (bubble chart)

<img src="images/sales_team_performance.png" width="900">

---

## 3️⃣ Win Rate Levels

Business Question

> How do deal duration and deal size relate to win rate?

KPIs

- Revenue
- Opportunity Count
- Won Deals
- Win Rate

Visualizations

- Revenue by deal size
- Win rate by deal duration

<img src="images/win_rate_levels.png" width="900">

---

## 4️⃣ Customer Segmentation

Business Question

> Which customer segments generate the highest business value?

KPIs

- High/Low Value Revenue
- Customers
- Win Rate

Visualizations

- Revenue share by customer segment
- Win rate by customer segment

<img src="images/customer_segmentation.png" width="900">

---

#  Business Questions & Answers

## 1. Which products drive the business?

**Answer**

The GTX series dominates the portfolio, generating about 78% of total revenue and posting the highest win rates. GTX Pro is the single best-performing product by revenue.

---

## 2. Is the business dependent on one product series?

**Answer**

Yes. With GTX responsible for the large majority of revenue and GTK trailing well behind on win rate, the product mix carries a concentration risk similar to relying on a single flagship product.

---

## 3. Which sales agents are most effective?

**Answer**

Reed Clapper, Garret Kinder, and Donn Cantrell have the highest win rates, but Darcel Schlecht is the most effective overall, combining the highest revenue with a strong average deal value — a more balanced profile than the pure win-rate leaders.

---

## 4. Does engagement and deal duration affect win rate?

**Answer**

Yes. Deals with a defined engagement period convert far better than those without one (which never close), and a 31–60 day window from engagement to close is the sweet spot. Deals that drag on past 60 days convert noticeably worse.

---

## 5. Does deal size affect win rate?

**Answer**

Yes. Very small deals (under $1K) underperform, while mid-sized deals ($1K–$30K) convert almost every time, suggesting the sales process is best tuned for mid-market deal sizes.

---

## 6. Which customer segment generates the highest value?

**Answer**

Average-value accounts contribute the majority of total revenue simply due to their number and deal volume, even though the small group of high-value accounts converts at a higher win rate.

---

#  Business Recommendations

### 1. Redirect High-Win-Rate Agents Toward Larger Deals

- Route more large/enterprise opportunities to Reed Clapper, Garret Kinder, and Donn Cantrell — their high win rate suggests they can convert bigger deals at a similar rate
- Track average deal value (not just win rate) for this group over 1–2 quarters
- Use Darcel Schlecht's win-rate + deal-value mix as the benchmark to move toward

---

### 2. Coach the Broader Team on Closing Larger Deals

- Pair high-win-rate/lower-revenue agents with top revenue producers for shadowing
- Add average deal value and total revenue to agent scorecards, alongside win rate

---

### 3. Reduce Product Concentration Risk

- Investigate why GTK 500 and MG Special underperform (pricing, positioning, rep habits)
- Bundle/cross-sell them alongside top-selling GTX products
- Track GTX's revenue share quarterly to catch a growing dependency early

---

### 4. Standardize the Optimal Engagement Window

- Move every opportunity into "Engaging" promptly — deals with no engagement never close
- Target a 31–60 day sales cycle, the best-converting duration bucket
- Flag deals passing 60 days for a manager check-in before they stall further

---

### 5. Improve Conversion on Small Deals

- Review the sales process for sub-$1K deals — they're ~49% of opportunities but convert well below average
- Bundle small deals into higher-value packages to shift them into a better-converting range
- Consider a lighter-touch process here to free up agent time for bigger opportunities

---

### 6. Grow the High-Value Customer Base

- Build an ideal customer profile from the 3 existing high-value accounts (industry, size, engagement pattern)
- Target average-value accounts for upgrade via account-based marketing
- Pursue both in parallel: growing the high-value tier and lifting win rate in the larger average-value segment

---

# 🚀 Getting Started

## Clone repository

```bash
git clone https://github.com/mekyto/CRM-Sales-Pipeline-Analysis.git
```

## Run Jupyter Notebook

```bash
jupyter notebook
```

Execute:

- 01_data_understanding.ipynb

---

## PostgreSQL

Import the provided dataset (`cleaned_sales_pipeline.csv`, `accounts.csv`, `products.csv`, `sales_teams.csv`).

Run SQL scripts from the `SQL/` folder to reproduce all analytical tables and metrics.

---

## Power BI

Open

```
03_PowerBI_dashboard.pbix
```

Refresh the data connection if required.

---

#  Project Workflow

```
Raw Data
      │
      ▼
Data Validation (Python / Pandas)
      │
      ▼
PostgreSQL Tables & SQL Business Analysis
      │
      ▼
Power BI Dashboard
      │
      ▼
GitHub
      │
      ▼
README / Business Insights
```

# Project Conclusion

This project demonstrates a complete end-to-end sales analytics workflow, starting from raw CRM CSV exports and ending with an interactive dashboard and actionable business recommendations.

The analysis identified several critical business opportunities:

- The GTX product series carries the business, generating about 78% of total revenue — a concentration risk worth monitoring.
- Sales effectiveness isn't just about win rate: the top revenue performer (Darcel Schlecht) balances deal volume and deal value, a model other agents could learn from.
- Deals with a 31–60 day engagement-to-close window convert best, while unengaged opportunities never close — a clear process signal for the sales team.
- Mid-sized deals ($1K–$30K) convert almost every time, while sub-$1K deals underperform and may benefit from bundling.
- A small group of high-value accounts converts best, pointing to an ideal customer profile worth targeting more aggressively.

The project combines Python (Pandas), PostgreSQL, and Power BI to transform raw CRM data into business insights and support data-driven decision-making.
