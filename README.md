# Customer Churn Analysis and Risk Scoring

An end-to-end data analyst project: cleaning raw customer data in SQL, finding why customers leave, building a risk score, and presenting everything in a Power BI dashboard.

> **Note:** the dataset (10,000 simulated telecom customers) was generated for practice, so the results show the method, not real business findings.

**Tools:** MySQL, Power BI, DAX, Power Query, Pandas

---

## Business problem

About **28.5%** of customers (2,845 of 10,000) left the company. The retention team wanted to know:

1. Why are customers leaving?
2. Which customers should be called first?

## Data

Four source tables, joined on `customerID`:

| Table | What it holds |
|---|---|
| `customers` | Gender, region, service type, tenure, contract, internet service, plan changes, **churn** |
| `billing` | Payment method, monthly and total charges, late payments, billing disputes |
| `usage_network` | Usage change over 3 months, service outages |
| `support` | Support tickets, satisfaction rating (1 to 5), days since last contact |

## What I did

**1. Data cleaning (SQL).** The raw tables were never edited. Each was copied into a `_clean` table.
- Removed 60 duplicate rows (10,060 rows became 10,000 unique customers).
- Fixed inconsistent text: `MALE`/`FEMALE`, lowercase `Region`, lowercase `PaymentMethod`.
- Filled 45 blank `MonthlyCharges` and 40 blank `TotalCharges` using total ÷ tenure and monthly × tenure.
- Kept 60 blank support ratings as unknown (`NULL`) instead of inventing scores.
- Set correct data types, then joined all tables into one customer-level table (`customer_360`).

**2. Analysis (SQL).** Churn rate by each factor, using `GROUP BY`, `CASE WHEN` and joins.

**3. Risk score.** Each customer gets points for 8 warning signs, giving a score from 0 to 12:

| Warning sign | Points |
|---|---|
| Support rating 1 or 2 | 2 |
| 2 or more billing disputes | 2 |
| 3 or more service outages | 2 |
| 3 or more support tickets | 2 |
| Usage down 10% or more | 1 |
| Month-to-month contract | 1 |
| 2 or more late payments | 1 |
| Tenure of 12 months or less | 1 |

Tiers: **Low** (0 to 2), **Medium** (3 to 5), **High** (6 or more). The points are a judgement call based on how far each group's churn was above the 28.5% average.

**4. Priority call list.** High-risk customers in the top 25% by customer value (monthly charges × tenure, cut-off 2,165.40) who are **still with the company**.

**5. Dashboard (Power BI).** Three pages: Overview, Churn Drivers, Customer Priority. DAX measures: Total Customers, Churned Customers, Churn Rate, High Risk Customers, Monthly Revenue at Risk.

**6. Validation.** Key numbers (row counts, churn rate, churn by contract, 3+ outages) were cross-checked between SQL, Power BI and Pandas, and matched.

## Key findings

| Finding | Numbers |
|---|---|
| Contract type is linked to churn | Month-to-month **39.1%**, one-year **20.4%**, two-year **10.2%** |
| Support rating shows the widest gap | Rating 1: **64.0%**, rating 5: **12.9%** |
| Billing disputes | 2 or more disputes: **53.1%**, none: **23.8%** |
| Service outages | 3 or more outages: **48.0%**, none: **17.7%** |
| Support tickets | 3 or more tickets: **46.8%**, none: **15.7%** |
| Falling usage | Usage down over 10%: **41.4%**, up over 10%: **18.1%** |
| New customers leave more | First year: **34.8%**, after 5 years: **17.6%** |
| Region has no real effect | All regions between **27.0%** and **29.6%** |
| The risk score separates leavers from stayers | Low **16.7%**, Medium **39.6%**, High **65.2%** |
| Who to call first | The High tier is 10.8% of customers but 24.8% of churners. **105** high-risk, high-value customers are still with the company, paying **7,670.89** a month. |

## Dashboard

<!-- Add your screenshots to an /images folder and keep these lines -->
![Overview](images/overview.png)
![Churn drivers](images/churn_drivers.png)
![Customer priority](images/customer_priority.png)

## Limitations

- The data was generated for practice, so findings are illustrative.
- The score is a simple rule of thumb, not a statistical model. About 35.5% of churners still sit in the Low tier. A model such as logistic regression could improve this.
- The drivers are **linked to** churn, not proven causes, and they overlap (for example, customers with many outages also raise more tickets).
- Groups with very few customers (for example, 5+ billing disputes) give unreliable percentages and should not be quoted.

## Repository contents

- `sql/` : SQL scripts for loading, cleaning, joining, analysis and the risk score
- `data/` : the four source CSV files
- `dashboard/` : the Power BI file (`.pbix`)
- `images/` : dashboard screenshots
