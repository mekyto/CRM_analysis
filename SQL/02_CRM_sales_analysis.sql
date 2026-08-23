--Correcting name product GTXPro -> GTX Pro
UPDATE cleaned_sales_pipeline
SET product = 'GTX Pro'
WHERE product = 'GTXPro';

--1.Which products and product series generate the highest revenue and Win Rate?

SELECT
    product,
    COUNT (opportunity_id) AS opportunity_count,
    COUNT (*) FILTER (WHERE deal_stage='Won' ) AS won_deals,
    ROUND ( COUNT (*) FILTER (WHERE deal_stage='Won' )*100.0
    / COUNT(*) , 2) AS win_rate,
    SUM (close_value :: numeric) FILTER (WHERE deal_stage='Won' ) AS revenue
FROM cleaned_sales_pipeline
GROUP BY  product
ORDER BY SUM (close_value :: numeric) FILTER (WHERE deal_stage='Won' ) DESC;


--The average deal value
SELECT
    ROUND ( AVG(close_value :: numeric ) FILTER ( WHERE deal_stage ='Won'),2) AS Avg_deal_value
FROM cleaned_sales_pipeline;

--The most revenue series
SELECT
    p.series ,
    SUM (close_value :: numeric) FILTER (WHERE deal_stage='Won' ) AS revenue,
    ROUND ( COUNT (*) FILTER (WHERE deal_stage='Won' )*100.0
    / COUNT(*) , 2) AS win_rate,
    ROUND ( AVG(close_value :: numeric)  FILTER (WHERE deal_stage = 'Won') , 2)  AS avg_close_value
FROM cleaned_sales_pipeline c
LEFT JOIN products p ON c.product=p.product
GROUP BY series
ORDER BY revenue DESC;

--The Overall Win rate
SELECT
    ROUND((COUNT(*) FILTER (WHERE deal_stage='Won')*100)/ COUNT(*), 2) AS avg_won_rate
FROM cleaned_sales_pipeline;

--RESULT
-- TOP BY REVENUE & WIN RATE:
-- GTX Pro $3.51M (49.26%), GTX Plus Pro $2.63M (49.48%), MG Advanced $2.22M (46.32%)

-- BY SERIES:
-- GTX $7.34M (48.73%), MG $2.26M (47.24%), GTK $0.40M (37.50%)

-- GTX drives 76% of revenue, GTK underperforms by 12.5pp - needs investigation



--2.Which sales agents are the most effective based on Win Rate, Revenue, and Average Deal Value?

SELECT
    sales_agent,
    COUNT (opportunity_id) AS opportunity_count,
    COUNT (*) FILTER (WHERE deal_stage='Won' ) AS won_deals,
    ROUND ( COUNT (*) FILTER (WHERE deal_stage='Won' )*100.0
    / COUNT(*) , 2) AS win_rate,
    SUM (close_value :: numeric) FILTER (WHERE deal_stage='Won' ) AS revenue,
    ROUND(AVG(close_value::numeric)FILTER ( WHERE deal_stage ='Won'),2) AS avg_deal_value
FROM cleaned_sales_pipeline
GROUP BY  sales_agent
ORDER BY SUM (close_value :: numeric) FILTER (WHERE deal_stage='Won' ) DESC;

--RESULT
-- TOP AGENTS BY WIN RATE:
-- Reed Clapper 65.4%, Garret Kinder 60.98%, Donn Cantrell 57.45%

-- TOP BY REVENUE:
-- Darcel Schlecht $1.15M, Vicki Laflamme $0.48M, Kary Hendrixson $0.45M

-- TOP BY AVG DEAL VALUE:
-- Elease Gluck $3,614.94, Darcel Schlecht $3,304.34, Donn Cantrell $2,821.90

-- Most effective: Darcel Schlecht (balanced revenue + deal quality)


--3.How do customer engagement, deal duration, and deal size relate to Win Rate?

--Engagement+Deal duration->Win Rate relation

SELECT
    CASE WHEN engage_date IS NULL THEN 'No Engagement'
ELSE 'Engaged'
END AS Engagement,

CASE
    WHEN EXTRACT ( DAY FROM (close_date :: timestamp)-(engage_date :: timestamp)) <=30 THEN '0-30 days'
    WHEN EXTRACT ( DAY FROM (close_date:: timestamp)-(engage_date :: timestamp)) <=60 THEN '31-60 days'
    ELSE '60+ days'
END AS duration_deal,

COUNT (opportunity_id) AS opportunities,
ROUND ( COUNT (*) FILTER (WHERE deal_stage='Won' )*100.0
            / COUNT(*) , 2) AS win_rate

FROM cleaned_sales_pipeline
GROUP BY Engagement,duration_deal
ORDER BY win_rate DESC;

--Deal size->Win rate relation
SELECT
    CASE
        WHEN close_value::numeric IS NULL THEN 'Unknown'
        WHEN close_value::numeric <= 1000 THEN '0-1K'
        WHEN close_value::numeric <= 5000 THEN '1K-5K'
        WHEN close_value::numeric <= 10000 THEN '5K-10K'
        WHEN close_value::numeric <= 30000 THEN '10K-30K'
        ELSE '30K+'
    END AS deal_size,
    COUNT(opportunity_id) AS opportunity_count,
    COUNT(*) FILTER (WHERE deal_stage='Won') AS won_count,
    ROUND(COUNT(*) FILTER (WHERE deal_stage='Won')*100.0 / COUNT(*), 2) AS win_rate,
    SUM(close_value::numeric) FILTER (WHERE deal_stage='Won') AS revenue
FROM cleaned_sales_pipeline
GROUP BY deal_size
ORDER BY deal_size;


--30k+ has only 1 opportunity.

--RESULT
-- ENGAGEMENT & DURATION:
-- 31-60 days: 66.26% (optimal)
-- 0-30 days: 57.45%
-- 60+ days: 44.75%
-- No engagement: 0%

-- DEAL SIZE:
-- 1K-30K: 100% win rate
-- 0-1K: 42.9%
-- 30K+: 100% (1 deal)

--4.What distinct segments exist within the sales opportunities?

WITH customer_metrics AS(
    SELECT
        account,
        COUNT(opportunity_id) AS opportunity_count,
        COUNT(*) FILTER ( WHERE deal_stage ='Won') AS deal_won,
        ROUND ( COUNT(*) FILTER ( WHERE deal_stage ='Won') *100.0
    /COUNT(*) , 2) AS win_rate,
        SUM(close_value::numeric) FILTER( WHERE deal_stage ='Won') AS revenue,
        ROUND( AVG(close_value::numeric) FILTER ( WHERE deal_stage ='Won'),2)
    AS avg_deal_value,
        COUNT(*) FILTER ( WHERE engage_date IS NOT NULL) AS engaged_opportunities
    FROM cleaned_sales_pipeline
    WHERE account IS NOT NULL
    GROUP BY account
    ),
    customer_segmentation AS(
        SELECT
            *,
            CASE
                WHEN revenue<=100000  THEN 'Low value customer'
                WHEN revenue<=200000  THEN 'Average value customer'
                WHEN revenue<=400000  THEN 'High value customer'
            ELSE 'Very High value customer'
        END AS customer_segment
        FROM customer_metrics
    )

SELECT
    customer_segment,
    COUNT(*) AS customers,
    ROUND(AVG(win_rate), 2) AS avg_win_rate,
    SUM(revenue) AS total_revenue,
    ROUND(AVG(avg_deal_value), 2) AS avg_deal_value,
    ROUND(AVG(opportunity_count), 2) AS avg_opportunities,
    SUM(engaged_opportunities) AS engaged_opportunities
FROM customer_segmentation
GROUP BY customer_segment
ORDER BY total_revenue DESC

--Result
-- SALES OPPORTUNITY SEGMENTS:

-- Average Value Customer (48 customers):
-- Win Rate 58.25%, Revenue $6.5M, Avg Deal $2,503, Opps 95.54 each

-- Low Value Customer (34 customers):
-- Win Rate 54.98%, Revenue $2.7M, Avg Deal $2,214, Opps 66.03 each

-- High Value Customer (3 customers):
-- Win Rate 60.37%, Revenue $0.8M, Avg Deal $2,476, Opps 181.33 each

-- Key: Average segment drives 65% of revenue













