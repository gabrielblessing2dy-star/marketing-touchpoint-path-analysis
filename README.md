# Marketing Attribution Modeling & Customer Journey Analysis

> Built multiple marketing attribution models in **Google BigQuery SQL** to compare how different attribution methods distribute revenue across customer journeys and demonstrate how attribution methodology influences marketing decisions.

---

## Project Overview

Marketing teams often evaluate channel performance using **Last-Touch Attribution**, where the final interaction before a purchase receives all of the conversion credit. While simple to implement, this approach often overlooks the channels that first introduced and nurtured customers throughout their buying journey.

This project builds multiple attribution models from scratch using **Google BigQuery SQL** to compare how revenue is distributed under different attribution methodologies. In addition to attribution modeling, the project reconstructs customer journeys to identify common conversion paths and understand how marketing channels work together before a purchase.

The goal is to provide a more complete view of marketing performance and demonstrate why relying on a single attribution model can lead to biased budget allocation decisions.

---

## Skills Demonstrated

- SQL
- Google BigQuery
- Marketing Attribution
- Customer Journey Analysis
- Path Analysis
- Data Modeling
- Window Functions
- Common Table Expressions (CTEs)
- Data Validation
- Marketing Analytics
- Business Intelligence

---

## Business Problem

Marketing budgets are often allocated using a single attribution model.

For example, consider the following customer journey:

```text
Paid Social → Organic Search → Email → Purchase
```

Under a **Last-Touch Attribution** model, **Email** receives 100% of the conversion credit.

However, Paid Social introduced the customer, while Organic Search continued the engagement that ultimately led to the purchase. Ignoring those earlier interactions can cause businesses to overinvest in channels that close conversions while underinvesting in channels that generate awareness and consideration.

This example is **illustrative**, not a finding from the dataset used in this project. The objective is to demonstrate how different attribution models assign credit differently using real customer journey data.

---

## Dataset Selection

The project was initially developed using Google's **GA4 BigQuery sample dataset** (`ga4_obfuscated_sample_ecommerce`).

During exploratory analysis, I found that many traffic source values had been anonymized because of privacy thresholding, returning values such as:

- `(data deleted)`
- `<Other>`

Because attribution modeling depends on accurately identifying customer acquisition channels, these anonymized values significantly reduced the reliability of channel-level analysis.

To produce meaningful attribution results, I switched to Google's **Universal Analytics sample dataset** (`bigquery-public-data.google_analytics_sample`), which contains complete traffic source information for the same Google Merchandise Store.

Although Universal Analytics uses a different export schema, the project still required many of the same SQL techniques commonly used with Google Analytics exports, including:

- Working with nested and repeated fields
- Session-level aggregation
- Window functions
- Multi-stage SQL transformations

This decision was made to improve **data quality**, not to simplify the implementation. The attribution methodology developed in this project can be applied to production GA4 exports where complete channel data is available.

---

## Attribution Models

The project implements four attribution models entirely in SQL.

| Attribution Model | Description |
|-------------------|-------------|
| **First-Touch** | Assigns 100% of conversion credit to the customer's first interaction. |
| **Last-Touch** | Assigns 100% of conversion credit to the final interaction before purchase. |
| **Linear** | Distributes conversion credit equally across every touchpoint in the customer journey. |
| **Position-Based (U-Shaped)** | Gives the greatest credit to the first and last interactions while sharing the remaining credit across middle touchpoints. |

---

## Technical Approach

The project was built entirely in **Google BigQuery SQL**.

The workflow included:

- Extracting and preparing session-level analytics data.
- Reconstructing complete customer journeys.
- Ordering touchpoints chronologically.
- Building multiple attribution models using SQL window functions.
- Comparing revenue allocation across attribution methods.
- Performing customer path analysis to identify common conversion journeys.

---

## Key Insights

### Direct Traffic Is Not Always the True Acquisition Channel

Although **Direct** generated the highest number of standalone conversions (**1,430 conversions worth ₦260,086.13**), customer journey analysis shows that many of these users first discovered the website through **Organic Search** before returning directly.

For example, **Organic Search → Direct** was the **4th most common conversion path**, generating **75 conversions worth ₦11,914.85**.

This explains why Direct receives less credit under the **First-Touch** model (**₦284,889.30**) than under the **Linear** model (**₦300,949.65**). First-Touch correctly attributes part of the revenue to the channel that originally acquired the customer.

---

### Organic Search Drives Customer Acquisition

Organic Search receives its highest revenue allocation under **First-Touch Attribution** (**₦66,175.59**) and its lowest under the **Linear** model (**₦47,338.25**), a difference of approximately **40%**.

Combined with the customer journey analysis, this indicates that Organic Search primarily introduces new customers into the funnel rather than closing conversions.

Evaluating SEO performance using only Last-Touch Attribution would underestimate its contribution to customer acquisition.

---

### Paid Search Primarily Re-engages Existing Customers

Paid Search receives its lowest revenue allocation under **First-Touch Attribution** (**₦3,119.87**) and its highest under **Last-Touch Attribution** (**₦5,449.40**), an increase of approximately **75%**.

Customer journey analysis shows that Paid Search rarely appears as a standalone conversion path. Instead, it frequently appears in the middle or final stages of longer journeys, suggesting it plays a stronger role in re-engaging customers than introducing new ones.

---

### "Other / Unassigned" Requires Better Classification

The **Other / Unassigned** channel shows the largest variation across attribution models, ranging from **₦4,760.48** under First-Touch to **₦13,721.07** under Last-Touch.

This suggests the category combines multiple traffic sources with different customer behaviors. Breaking these sources into clearly defined channels would improve attribution accuracy and reporting.

---

### Attribution Models Redistribute Revenue Differently

Across all four attribution models, total attributed revenue remained exactly **₦372,584.45**.

This confirms the SQL pipeline correctly redistributes the same revenue pool across marketing channels without introducing duplicate or missing revenue, validating the accuracy of the attribution models.

---

## Recommendations

### Evaluate Paid Search Beyond Last-Touch

Avoid measuring Paid Search performance using Last-Touch Attribution alone.

Compare First-Touch, Linear, and Position-Based models alongside Last-Touch to better understand whether Paid Search is generating new demand or primarily helping existing prospects convert.

---

### Measure SEO Using Acquisition-Focused Attribution

Evaluate Organic Search using **First-Touch** or **Position-Based Attribution** rather than relying solely on Last-Touch reporting.

These models better capture SEO's contribution to customer acquisition and reduce the risk of underinvesting in top-of-funnel marketing.

---

### Improve Traffic Source Classification

Review and classify traffic currently grouped under **Other / Unassigned** into meaningful marketing channels before making budget decisions.

A more granular classification will improve attribution accuracy and provide clearer insights into channel performance.

---

### Use Multi-Touch Attribution for Executive Reporting

Rather than relying exclusively on Last-Touch Attribution, adopt a **Position-Based (U-Shaped)** or blended attribution model for performance reporting.

These approaches provide a more balanced view by recognizing both the channels that acquire customers and those that help close conversions, leading to more informed marketing investment decisions.

---

## Business Value

This project demonstrates how attribution methodology directly influences the way marketing performance is measured.

By comparing multiple attribution models and reconstructing complete customer journeys, the analysis helps marketing teams:

- Understand which channels generate awareness.
- Identify channels that assist conversions.
- Distinguish acquisition channels from conversion channels.
- Make more informed marketing budget allocation decisions.
- Improve attribution reporting using a multi-touch approach.

---

## Repository Structure

```text
├── sql/
│   ├── attribution_models.sql
│   ├── customer_path_analysis.sql
│   └── validation_queries.sql
│
├── images/
│
└── README.md
```
