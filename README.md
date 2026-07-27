# Multi-Touch Marketing Attribution & Customer Journey Analysis

> Built multiple marketing attribution models in **Google BigQuery SQL** to compare how different attribution methods distribute revenue across customer journeys and demonstrate how attribution methodology influences marketing investment decisions.

---

## Project Overview

Marketing teams often rely on **Last-Touch Attribution** to evaluate channel performance. While simple to implement, this approach assigns all conversion credit to the final interaction before purchase, often overlooking the channels that introduced and influenced customers throughout their buying journey.

This project builds multiple attribution models from scratch using **Google BigQuery SQL** to compare how revenue is distributed under different attribution methodologies. In addition to attribution modeling, the project reconstructs customer journeys to identify common conversion paths and understand how marketing channels work together before a purchase.

The goal is to provide a more complete view of marketing performance and demonstrate why relying on a single attribution model can lead to biased marketing decisions.

---

## Tech Stack

- SQL
- Google BigQuery
- Universal Analytics Sample Dataset
- Marketing Attribution
- Customer Journey Analysis

---

## Skills Demonstrated

- SQL
- Google BigQuery
- Marketing Attribution
- Customer Journey Analysis
- Multi-Touch Attribution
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

This decision was made to improve **data quality**, not to simplify the implementation. The attribution methodology developed in this project can be applied directly to production GA4 exports where complete channel data is available.

---

## Attribution Models

The project implements four attribution models entirely in SQL.

| Attribution Model | Description |
|-------------------|-------------|
| **First-Touch** | Assigns 100% of conversion credit to the customer's first interaction. |
| **Last-Touch** | Assigns 100% of conversion credit to the final interaction before purchase. |
| **Linear** | Distributes conversion credit equally across every touchpoint in the customer journey. |
| **Position-Based (U-Shaped)** | Gives the greatest credit to the first and last interactions while distributing the remaining credit across middle touchpoints. |

---

## Technical Approach

The project was built entirely in **Google BigQuery SQL**.

The workflow included:

- Extracting and preparing session-level analytics data.
- Reconstructing complete customer journeys.
- Ordering touchpoints chronologically.
- Building First-Touch, Last-Touch, Linear, and Position-Based attribution models.
- Comparing revenue allocation across attribution methods.
- Performing customer path analysis to identify common conversion journeys.
- Validating attribution totals to ensure revenue consistency across all models.

---

## Key Insights

### Direct Traffic Is Not Always the True Acquisition Channel

Although **Direct** generated the highest number of standalone conversions (**1,430 conversions worth $260,086.13**), customer journey analysis shows that many of these users first discovered the website through another channel before returning directly.

For example, **Organic Search → Direct** was the **4th most common conversion path**, generating **75 conversions worth $11,914.85**. A similar pattern appears with **Referral → Direct** (10 conversions worth $2,020.56), reinforcing that Direct often represents returning visitors rather than first-time customer acquisition.

This explains why Direct receives less revenue under **First-Touch Attribution** (**$284,889.30**) than under the **Linear** model (**$300,949.65**), where credit is shared across every interaction.

---

### Organic Search Drives Customer Acquisition

Organic Search receives its highest revenue allocation under **First-Touch Attribution** (**$66,175.59**) and its lowest under the **Linear** model (**$47,338.25**), a difference of approximately **40%**.

Customer journey analysis also shows Organic Search repeatedly appearing as the first interaction in multi-touch conversion paths, including:

- `Organic Search → Direct`
- `Organic Search → Direct → Organic Search`

These findings suggest Organic Search primarily introduces customers into the conversion funnel rather than closing sales.

---

### Paid Search Primarily Re-engages Existing Customers

Paid Search receives its lowest revenue allocation under **First-Touch Attribution** (**$3,119.87**) and its highest under **Last-Touch Attribution** (**$5,449.40**), an increase of approximately **75%**.

Path analysis shows Paid Search rarely converts customers on its own. Instead, it frequently appears in the middle or final stages of longer customer journeys.

Examples include:

- `Direct → Paid Search`
- `Paid Search → Referral → Paid Search`
- `Paid Search → Organic Search → Paid Search`

This pattern suggests Paid Search is more effective at re-engaging existing prospects than acquiring new customers.

---

### "Other / Unassigned" Requires Better Classification

The **Other / Unassigned** category shows the largest variation across attribution models, ranging from **$4,760.48** under First-Touch Attribution to **$13,721.07** under Last-Touch Attribution.

This suggests the category combines multiple traffic sources with different customer behaviors. Breaking these traffic sources into meaningful marketing channels would improve attribution accuracy and reporting.

---

### Attribution Models Redistribute Revenue, Not Total Revenue

Across all four attribution models, total attributed revenue remained exactly **$372,584.45**.

This confirms that the SQL pipeline correctly redistributes the same revenue pool across marketing channels without introducing duplicate or missing revenue, validating the integrity of the attribution logic.

---

## Recommendations

### Evaluate Paid Search Beyond Last-Touch

Avoid evaluating Paid Search using Last-Touch Attribution alone.

Compare First-Touch, Linear, and Position-Based attribution models alongside Last-Touch to understand whether Paid Search is generating new customers or primarily helping existing prospects convert.

---

### Measure SEO Using Acquisition-Focused Attribution

Evaluate Organic Search using **First-Touch** or **Position-Based Attribution** instead of relying solely on Last-Touch reporting.

These models better capture SEO's contribution to customer acquisition and reduce the risk of underinvesting in top-of-funnel marketing activities.

---

### Improve Traffic Source Classification

Review and classify traffic currently grouped under **Other / Unassigned** into meaningful marketing channels before making budget decisions.

A more granular channel classification will improve attribution accuracy and produce more reliable marketing insights.

---

### Adopt Multi-Touch Attribution for Reporting

Rather than relying exclusively on Last-Touch Attribution, adopt a **Position-Based (U-Shaped)** or blended attribution model as the primary reporting framework.

Recognizing both acquisition and conversion channels provides a more balanced understanding of marketing performance and supports better budget allocation decisions.

---

## Business Value

This project demonstrates how attribution methodology directly influences the way marketing performance is measured.

By comparing multiple attribution models and reconstructing complete customer journeys, the analysis enables marketing teams to:

- Identify channels that drive customer acquisition.
- Distinguish acquisition channels from conversion channels.
- Understand how different attribution models influence reported channel performance.
- Make more informed marketing budget allocation decisions.
- Move beyond single-touch reporting to a more balanced view of marketing effectiveness.

---

---
## Sample Outputs

The SQL scripts generate the attribution tables used throughout the analysis.

### First-Touch Attribution
![First-Touch Attribution](./images/first_touch.png)

### Last-Touch Attribution
![Last-Touch Attribution](./images/last_touch.png)

### Linear Attribution
![Linear Attribution](./images/linear.png)

### Position-Based Attribution
![Position-Based Attribution](./images/position_based.png)

### Customer Journey Analysis
![Customer Journey Analysis](./images/path_analysis.png)
---

## Project Resources

| Resource | Description |
|----------|-------------|
| [`sql/`](./sql) | SQL scripts used to build the attribution models and customer journey analysis. |
| `README.md` | Project documentation, methodology, business insights, and recommendations. |
