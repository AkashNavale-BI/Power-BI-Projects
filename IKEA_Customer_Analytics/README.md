# Customer Churn and RFM Segmentation: IKEA Gifting

Which customers bring in the revenue, and which have stopped buying? An end to end project in SQL Server, Python and Power BI.

**Tools:** SQL Server (SSMS), Python (pandas, Jupyter), Excel, Power BI (Power Query, DAX)

> IKEA Gifting is a made up brand created for this project. It is not affiliated with IKEA. The transaction data is public and anonymised.

<img width="2809" height="1794" alt="home" src="https://github.com/user-attachments/assets/c8eb3d94-997b-41af-9e9b-1743d6b10fc9" />


## The business problem

IKEA Gifting is a UK based online retailer of gift ware and home decor, and many of its customers are wholesalers. Leadership had no clear view of which customers drive revenue or which are drifting away, so retention and marketing were reactive.

The analysis answers five questions:

1. Who are the most valuable customers, and how much revenue do they contribute?
2. Which customers have gone quiet and are at risk of churning?
3. How do customer value and retention change by month and year?
4. How do value and churn differ across markets?
5. What should the business do for each segment?

## Key findings

- 5,881 customers generated $17.37M between December 2009 and December 2011.
- **Champions are 22% of customers but 68% of revenue.**
- **50.86% of customers have churned** (no order in the last 90 days).
- At Risk holds 821 customers and $1.59M of past revenue. It is the first group to win back.
- Revenue was flat year on year ($8.4M in 2010, $8.3M in 2011 up to 9 December) and peaks in November.
- The UK has 91% of customers and 83% of revenue. Churn is similar inside the UK (51%) and outside it (48%).
- EIRE has the highest average customer value, but from only 5 customers.

| Segment | Customers | Share of customers | Share of revenue | Average value | Suggested action |
| --- | ---: | ---: | ---: | ---: | --- |
| Champions | 1,291 | 22.0% | 68.1% | $9,169 | Reward loyalty and give early access |
| Loyal | 1,416 | 24.1% | 15.5% | $1,908 | Cross sell related ranges |
| At Risk | 821 | 14.0% | 9.1% | $1,932 | Run a win back campaign first |
| Lost | 1,524 | 25.9% | 3.8% | $429 | Use low cost email only |
| New | 442 | 7.5% | 2.3% | $887 | Encourage a second order |
| Needs Attention | 387 | 6.6% | 1.2% | $529 | Send a timely reminder with an offer |

## Data

[Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii) from the UCI Machine Learning Repository, donated by Daqing Chen. It covers 1 December 2009 to 9 December 2011, has 1,067,371 rows across two yearly sheets and is licensed under CC BY 4.0. Source prices are in pounds sterling. They are shown with a $ sign in this project without currency conversion.

The data files are not included in this repository. Download them from UCI.

## How it works

UCI data → SQL Server (clean) → Python (RFM) → Excel → Power BI (report)

### 1. SQL Server: combine and clean

Script: `01_sql/sqlcombining.sql`

- Combined both yearly tables with `UNION ALL`
- Converted dates stored as text in two formats with `TRY_CONVERT`, and prices to decimal
- Checked missing customer IDs, zero or negative quantities, missing descriptions and duplicates
- Removed exact duplicates with `ROW_NUMBER()`: 1,067,371 rows down to 1,033,036

### 2. Python: RFM scores and segments

Notebook: `02_python/IKEA_RFM_Segmentation.ipynb`

- Kept rows with a customer ID and a positive quantity (779,495 rows, 5,881 customers)
- Calculated Recency, Frequency and Monetary for each customer as of 10 December 2011
- Scored each from 1 to 5 using quintiles
- Assigned six segments and flagged churn (no order in 90 days)
- Exported the result to Excel for Power BI

Segment rules, applied in this order:

| Segment | Rule |
| --- | --- |
| Champions | R ≥ 4, F ≥ 4 and M ≥ 4 |
| Loyal | R ≥ 3 and F ≥ 3 |
| At Risk | R ≤ 2 and F ≥ 3 |
| New | R ≥ 4 and F ≤ 2 |
| Needs Attention | R = 3 and F ≤ 2 |
| Lost | Everyone else |

### 3. Power BI: model and report

Project: `03_powerbi/IKEA Customer Analytics.pbip`

- Star schema with a `Sales` fact table and `Customers` and `Date` dimensions
- Power Query rebuilds Frequency, F score and Segment from distinct invoice numbers
- DAX measures for customers, revenue, churn %, average customer value and average RFM scores
- Three pages with bookmark toggles and synced slicers

## Dashboard

| Page | What it shows |
| --- | --- |
| Home | Navigation to the two report pages and a short glossary |
| Business Overview | Customers, revenue, churn and average value, with segment, retention and time trends in a Revenue or Customer view |
| RFM Analysis | RFM scores, average value and churn trends in a Segment or Country view |

<img width="2809" height="1794" alt="business-overview" src="https://github.com/user-attachments/assets/2eafbefe-01db-4cb0-8fcc-5a28bdb59395" />

<img width="2809" height="1794" alt="rfm-analysis" src="https://github.com/user-attachments/assets/eec40cfa-3472-4e87-bf3c-dcc3ac16f774" />


## Code highlights

Removing duplicates in SQL:

```sql
WITH Deduped AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY Invoice, StockCode, Description, Quantity,
                         InvoiceDate, Price, Customer_ID, Country
            ORDER BY (SELECT NULL)
        ) AS RowNum
    FROM RetailCombined
)
SELECT Invoice, StockCode, Description, Quantity, InvoiceDate,
       Price, Customer_ID, Country, SourceSheet
INTO RetailCleaned
FROM Deduped
WHERE RowNum = 1;
```

Scoring customers in pandas:

```python
# Read Invoice as text so one invoice is never counted twice
df = pd.read_csv("RetailCleaned.csv", header=None, dtype={0: str})

rfm['R_Score'] = pd.qcut(rfm['Recency'], 5, labels=[5,4,3,2,1]).astype(int)
rfm['F_Score'] = pd.qcut(rfm['Frequency'].rank(method='first'), 5, labels=[1,2,3,4,5]).astype(int)
rfm['M_Score'] = pd.qcut(rfm['Monetary'], 5, labels=[1,2,3,4,5]).astype(int)
```

## Repository structure

IKEA_Customer_Analytics/
├── README.md
├── online_retail_II page 1.zip
├── online_retail_II page 2.zip
├── sqlcombining.sql
├── IKEA RFM Segmentation.ipynb
├── IKEA Gifting BRD.docx
├── IKEA Customer Analytics.pbix
└── IKEA Customer Analytics.pdf

## Run it yourself

To only view the report, open `IKEA Customer Analytics.pdf`, or open `IKEA Customer Analytics.pbix` in Power BI Desktop. To rebuild it from the raw data:

1. Unzip `online_retail_II page 1.zip` and `online_retail_II page 2.zip`.
2. In SQL Server (SSMS), import the two CSV files as tables named `Year 2009-2010` and `Year 2010-2011`.
3. Run `sqlcombining.sql`. Save the result of the last query (`SELECT * FROM RetailCleaned`) as `RetailCleaned.csv` without a header row.
4. Put `RetailCleaned.csv` in the same folder as `IKEA RFM Segmentation.ipynb` and run all cells. This creates `EcommerceDashboardData.xlsx`.
5. Open the `.pbix` file, go to **Transform data > Edit parameters**, set `DataFile` to the full path of your Excel file, then apply the changes and select **Refresh**.

## Limitations

- Churn uses a fixed 90 day window, not a predictive model.
- Revenue counts sales only. Returns and cancellations are not netted off.
- About 23% of cleaned rows have no customer ID and are left out.
- Wholesale and individual buyers are not separated.

## Author

Akash Navale, Data Analyst · [GitHub](https://github.com/AkashNavale-BI)
