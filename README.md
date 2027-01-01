# Purchase-to-Pay Process Mining (BPI Challenge 2019)

Process mining analysis of a real purchase-to-pay event log: how long cases take, where they wait, and where work is repeated.

**Tools:** Python (pandas, PM4Py), SQL (SQLite), Power BI (in progress), Git

## Business question
Where do purchase orders lose time between order creation and payment, and which order types suffer most from rework?

## Data
- Source: BPI Challenge 2019 event log (TU Eindhoven) on 4TU.ResearchData: https://data.4tu.nl/articles/dataset/BPI_Challenge_2019/12715853/1
- Raw log: 1,595,923 events, 251,734 cases, 42 activities
- The file is 728 MB, so it is not stored in this repository. Download it and place it in a folder named data.

## Data cleaning
- Removed 264 cases containing timestamps before 2018 (invalid dates such as 1948)
- Removed 132,446 exact duplicate rows (mostly repeated "Record Service Entry Sheet" and "Record Goods Receipt" rows in the same minute; the log has no event ID, so a true repeat cannot be told apart from a copy)
- Clean log: 1,455,479 events, 251,470 cases, from 2018-01-01 to 2020-04-09

## Key findings
| Finding | Result |
|---|---|
| Typical case duration | median 64 days, average 69.5 days |
| Slowest cases | 99% finish within 217 days, the longest took 804 days |
| Process variety | 11,258 different paths; the top 10 cover 59.6% of cases |
| Biggest waiting time | Record Invoice Receipt to Clear Invoice: 134,503 times, average 43.8 days |
| Second biggest | Record Goods Receipt to Record Invoice Receipt: 111,970 times, average 21.6 days |
| Rework | 21,572 cases (8.6%) repeat an activity; these take 94.0 days vs 67.2 days without rework |
| Order types | "3-way match, invoice after GR" has a 31.9% rework rate vs 6.7% for "invoice before GR" |

Notes: part of the invoice-to-payment wait may reflect payment terms rather than delay. Rework does not prove that it causes the delay, since longer cases have more chances to repeat a step.

## Project structure
- notebooks: load, cleaning, analysis, process map, SQL
- sql/analysis_queries.sql: 5 queries (CTE, window function, joins)
- images/process_map_top10.png: process map of the 10 most common paths
- dashboard: summary tables (CSV) and the Power BI file (in progress)

## How to run
1. Install the libraries with: pip install -r requirements.txt
2. Download the dataset into a data folder
3. Run the notebooks in order

## Process map
The 10 most common paths, covering 59.6% of all cases. Boxes are activities, arrows show how many cases move from one step to the next.

![Process map of the 10 most common paths](images/process_map_top10.png)

## Recommendations
1. Split the invoice-to-clearing wait (median about 36 days) into agreed payment terms and real delays, and review the cases that wait far longer than the median.
2. Check why "Remove Payment Block" to "Clear Invoice" takes 36.3 days on average (49,399 times). Payment blocks may add delay; this needs to be confirmed.
3. Look at the causes of rework for "3-way match, invoice after GR" items (31.9% rework), for example quantity and price changes.
4. Review the cases where an invoice appears before the purchase order: 3,217 cases start with an invoice and 3,097 transitions go from "Vendor creates invoice" to "Create Purchase Order Item". These may be process deviations.

## Limitations
- The data has no payment terms, so delay and agreed waiting time cannot be separated.
- Rework does not prove that it causes delay, because longer cases have more chances to repeat a step.
- The 2-way match category has the highest rework rate (42.7%) but only 1,029 cases, so it should be read with care.
- Consignment cases look fast (24.1 days on average), partly because many end at goods receipt without an invoice.
- Exact duplicate rows were removed. The log has no event ID, so some may have been real repeated events.
