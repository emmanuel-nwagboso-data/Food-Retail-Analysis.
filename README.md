# Food Retail Sales Analysis 
**(MySQL and Power BI)**

A grocery chain wants to know which stores, products and customers bring in sales, how much it gives away in discounts, and what to do next. I cleaned the data in MySQL and built a 4-page Power BI dashboard.

## Dashboard preview
![Overview](images/page1_overview.png)
![Products and Aisles](images/page2_products.png)
![Discounts and Customers](images/page3_discounts.png)
![Insights and Recommendations](images/page4_insights.png)

## Dataset
1,980 transactions from 7 Aug 2023 to 5 Aug 2025: 9 stores, 18 products, 11 aisles, 1,798 customers.
Source: (add the link to where you downloaded it, and check its licence)

## Tools
- MySQL 8 and MySQL Workbench
- Power BI Desktop (DAX)

## What I did
1. Loaded the raw data and kept it untouched.
2. Cleaned a copy: labelled 25 missing store names "Unknown" and flagged 13 rows where the discount was bigger than the sale.
3. Built a star layout (sales table plus store, product and aisle tables).
4. Answered 14 business questions in SQL **(joins, CTEs, window functions).**
5. Built a date table, DAX measures and a Power BI dashboard.

## Key findings
- Sales were $82,053 from 1,967 valid purchases (about $42 each).
- The stores perform close together. GreenGrocer Plaza leads ($9,883) and FamilyFood Express is lowest ($7,720).
- Monthly sales moved between $2,716 and $4,560 with no steady growth.
- Tomatoes, Bread and Potatoes lead. Carrots sell the least.
- Discounts equal 9.68% of sales, and about 91% of customers bought only once.

## Recommendations
1. Review QuickStop Market's discounts (highest rate, 10.66%).
2. Keep the three best sellers in stock.
3. Find out why Carrots sell so little.
4. Reward second visits using the loyalty points already recorded.
5. Fix data entry gaps (missing store names, discounts bigger than the sale).

## Limitations
- No currency is stated in the source file.
- Aisles do not match products (for example, Pasta under Produce).
- Aug 2023 and Aug 2025 are partial months and are left out of the monthly chart.
- There is no cost data, so profit cannot be measured.

## Files
- sql/ : all queries, with comments
- powerbi/ : the dashboard (open with Power BI Desktop)
