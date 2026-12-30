# 🎓 Enrollment Funnel KPI Dashboard (Power BI)

A Power BI reporting model for an international study-abroad platform. It tracks every student from first enquiry to enrolment across 5 markets, so program and operations teams can see where students drop out, which lead sources are worth paying for and where offers are too slow.

**Tools:** Power BI · DAX · Power Query (M) · star-schema data modelling · KPI design
**Data:** 1,429 leads · 23 programs · 5 markets (UK, Canada, Australia, Germany, Ireland) · Jan–Sep 2025 intake cycle

> The dataset is synthetic and was generated for this project. Its stages, lead sources and timelines follow how a real admissions funnel works.

![Preview of the executive overview page: KPI cards, funnel by stage and conversion by lead source](dashboard-preview.svg)

---

### 📌 Business problem

The admissions team reported "lots of leads but too few enrolments" and wanted one place to answer:
- At which stage do we lose the most students?
- Which markets and lead sources convert, and which only look busy?
- Are we making offers fast enough?

---

### 🧩 KPI definitions (agreed with stakeholders before building)

| KPI | Definition | Why it matters |
|---|---|---|
| Lead → Application % | Leads that submitted an application | Quality of marketing leads |
| Application → Offer % | Applications that received an offer | Fit between students and programs |
| Lead → Enrolment % | Leads that enrolled | The single number leadership reviews |
| Avg days to offer | Days from application to offer | Speed of the operations team |
| Offer SLA breach % | Offers made after the 21-day target | Where students are lost to faster competitors |
| Tuition per lead | Enrolled tuition ÷ leads | Value of each lead source |

All measures are in [`dax_measures.dax`](dax_measures.dax). Data shaping and quality checks are in [`power_query.m`](power_query.m).

---

### 🗂 Data model (star schema)

```mermaid
erDiagram
    DIM_PROGRAM ||--o{ FACT_APPLICATIONS : "program_id"
    DIM_MARKET  ||--o{ FACT_APPLICATIONS : "market_id"
    DIM_DATE    ||--o{ FACT_APPLICATIONS : "lead_date"
    FACT_APPLICATIONS { string application_id
                        string lead_source
                        string stage_reached
                        int days_to_offer }
    DIM_PROGRAM { string program_id
                  string field
                  string level
                  int tuition_usd }
    DIM_MARKET { string market_id
                 string market_name }
    DIM_DATE { date Date
               string Month }
```

---

### 🖥 Dashboard pages

| Page | Visuals |
|---|---|
| **1. Executive overview** | KPI cards (Leads, Enrolments, Lead → Enrolment %, Enrolled tuition), funnel chart by stage, monthly leads trend with MoM % |
| **2. Market & program** | Matrix of market × field with conditional colours, market ranking by conversion, tuition per lead |
| **3. Lead source ROI** | Conversion by source, stacked funnel by source, slicers for market and program level |
| **4. Operations speed** | Avg days to offer by market, SLA breach % gauge, offers over SLA table for follow-up |

---

### 📊 Results

**Overall funnel**

| Stage | Students | Step conversion |
|---|---|---|
| Lead | 1,429 | — |
| Applied | 614 | 43.0% |
| Offer | 376 | 61.2% |
| Deposit paid | 233 | 62.0% |
| Enrolled | 187 | 80.3% |

Lead → enrolment: **13.1%** · Avg days to offer: **23.0** · Offers over 21-day SLA: **58.5%**

**By market**

| Market | Leads | Enrolled | Lead → Enrolment | Avg days to offer | SLA breach |
|---|---|---|---|---|---|
| Ireland | 186 | 34 | 18.3% | 21.1 | 46.7% |
| Canada | 357 | 57 | 16.0% | 20.6 | 44.2% |
| Germany | 156 | 24 | 15.4% | 30.1 | 100% |
| UK | 406 | 43 | 10.6% | 21.4 | 47.9% |
| Australia | 324 | 29 | 9.0% | 26.1 | 79.7% |

**By lead source**

| Source | Leads | Enrolled | Lead → Enrolment |
|---|---|---|---|
| Counsellor referral | 281 | 63 | 22.4% |
| Partner agent | 295 | 44 | 14.9% |
| Organic search | 272 | 33 | 12.1% |
| Education fair | 268 | 24 | 9.0% |
| Social ads | 313 | 23 | 7.3% |

---

### 💡 Insights & recommendations

1. **The biggest leak is the first step.** 57% of leads never apply. *Recommendation:* a 48-hour counsellor call for every new lead, because counsellor-referred leads convert three times better than social ads (22.4% vs 7.3%).
2. **Social ads bring the most leads but the fewest enrolments.** *Recommendation:* move part of the social budget to the referral and partner-agent programs.
3. **The UK and Australia are busy but weak.** They bring 51% of leads and only 39% of enrolments. Australia is also slow, with 79.7% of offers over SLA.
4. **Germany misses the offer SLA every time** (30 days on average). *Recommendation:* map the German offer process and remove manual document checks; the target is under 21 days.
5. **Once a deposit is paid, 80% enrol,** so the deposit is the right milestone to forecast intake from.

---

### ▶️ How to use

1. Download the CSVs from [`data/`](data).
2. In Power BI Desktop: **Get Data → Text/CSV**, or paste [`power_query.m`](power_query.m) into the Advanced Editor and set `FolderPath`.
3. Create relationships as in the data model above (single direction, dimension → fact).
4. Create the measures from [`dax_measures.dax`](dax_measures.dax) and build the four pages.

---

### 🧭 Approach

1. **Stakeholder discovery.** Interviewed admissions, marketing and operations leads to list the decisions the dashboard must support.
2. **KPI definitions first.** Agreed one definition per KPI (above) before building, so every team reads the same numbers.
3. **Data model.** Shaped the raw extract in Power Query, added a stage number so DAX can count everyone who reached a stage, and built a star schema with one fact and three dimensions.
4. **Measures.** Wrote DAX for volume, conversion, speed, value, trend and ranking, with conditional colours for quick reading.
5. **Validation.** Reconciled stage counts and conversion rates against the source CSV before sharing.

### 📁 Repository structure

| Path | Contents |
|---|---|
| `data/fact_applications.csv` | 1,429 leads with source, stage reached, key dates and days to offer |
| `data/dim_program.csv` | 23 programs with field, level, market and tuition |
| `data/dim_market.csv` | 5 markets with currency |
| `dax_measures.dax` | All 19 DAX measures, grouped by purpose |
| `power_query.m` | Load, typing, stage number, data quality filter and a date table |

### 🧠 Power BI techniques used

| Technique | Where |
|---|---|
| Star schema, single-direction relationships | Fact to program, market and date |
| `CALCULATE` with filter conditions | Stage counts and SLA breaches |
| `DIVIDE` for safe ratios | All conversion rates |
| `SUMX` with `RELATED` | Enrolled tuition |
| Time intelligence: `DATEADD`, `TOTALYTD` | Month-over-month leads, enrolments to date |
| `RANKX` and `SWITCH(TRUE())` | Market ranking and conditional colours |
| Power Query data quality rules | Offers dated before applications are excluded |

### ⚠️ Assumptions and limitations

- The dataset is synthetic; stage rates and timelines are modelled on a typical admissions funnel.
- The 21-day offer SLA is an assumed operations target.
- Tuition is a list price in USD; scholarships and currency movements are not modelled.

### 🔜 Next steps

- Add a cohort view by intake to forecast enrolments from paid deposits.
- Track cost per lead by source to turn conversion into true ROI.
- Schedule refresh from the CRM and set alerts when SLA breaches exceed 50%.

---

👤 **Premveer Yadav** · Business Analyst · [LinkedIn](https://www.linkedin.com/in/premveeryadavofficial/)
