
# Food Retail Sales Analysis: Stores, Products, Discounts and Repeat Customers

An analysis of 1,980 grocery transactions using **MySQL** and **Power BI**, showing where sales come from and what a retail manager could test next.

**At a glance** (1,967 valid transactions, Aug 2023 to Aug 2025)

| Sales | Average transaction | Discount rate | Customers who bought once |
|---|---|---|---|
| $82,053 | $41.71 | 9.68% | 91% |

[Dashboard](#dashboard) · [Findings](#findings-and-recommendations) · [SQL queries](Food%20Retail%20Analysis/Food_Retail_Analysis.sql) · [Power BI file](Food%20Retail%20Analysis/Food_Retail_Analysis%20folder.pbix)

## Business problem

Portfolio scenario: a grocery chain with nine stores wants to know:

- Which stores and products bring in the most sales?
- How much is given away in discounts, and where?
- Do customers come back?

## Dashboard

![Overview: headline figures, monthly sales and sales by store](Food%20Retail%20Analysis/Dashboard_Screenshots/Screenshot%202026-12-14%20122739.png)
![Products and aisles](Food%20Retail%20Analysis/Dashboard_Screenshots/Screenshot%202026-12-14%20122830.png)
![Discounts and top customers](Food%20Retail%20Analysis/Dashboard_Screenshots/Screenshot%202026-12-14%20123627.png)
![Insights and recommendations](Food%20Retail%20Analysis/Dashboard_Screenshots/Screenshot%202026-12-14%20124807.png)

## Findings and recommendations

| Finding | Recommended next step | Measure of success |
|---|---|---|
| FamilyFood Express has the lowest sales ($7,720 against $9,883 at GreenGrocer Plaza). Its average transaction is also the lowest ($36.07 against $45.13). | Test ways to raise basket size there, such as product bundles. | Average transaction value |
| 91% of customers (1,619 of 1,786) bought only once. | Trial a second-visit reward using loyalty points. | Share of repeat customers |
| QuickStop Market has the highest discount rate (10.66%; overall 9.68%). | Review why its discounts are higher and whether they are needed. | Discount rate and sales |
| Tomatoes, Bread and Potatoes earn the most (19.5% of sales combined). | Monitor their stock levels. | Days out of stock |
| Carrots earn the least ($3,365). | Check price, display and availability. | Carrot sales |
| Monthly sales ranged from $2,716 to $4,560 in full months, with no steady growth. | Test a promotion in a slow month. | Sales against the same month a year earlier |

These are ideas to test. The data shows what happened, not why.

## Method

1. **Load:** kept the raw table unchanged.
2. **Clean:** labelled 25 missing store names as `unknown`, and flagged 13 rows where the discount exceeded the sale. Flagged rows are excluded from the results.
3. **Model:** built a star schema (one sales table linked to store, product and aisle tables).
4. **Analyse:** wrote SQL for 14 questions using joins, CTEs and window functions.
5. **Visualise:** added a date table and DAX measures, then built a four-page Power BI dashboard.

## Data and limitations

- 1,980 transactions, 7 Aug 2023 to 5 Aug 2025: 9 named stores, 18 products, 11 aisles, 1,798 customers (1,786 in valid transactions).
- The source file states no currency. Dollars are assumed.
- Aisle labels are unreliable (Pasta appears in all 11), so aisle results should not guide decisions.
- There is no cost data, so profit cannot be measured.
- August 2023 and August 2025 are partial months and are left out of the monthly chart.
- The dataset is synthetic (computer-generated), so the findings demonstrate the analysis method and do not describe a real business.

## How to view

Open the `.pbix` file in Power BI Desktop. To rebuild the data in MySQL 8, run Part 1 of the `.sql` script, import `grocery_chain_data.csv` into `grocery_raw`, then run the rest.
