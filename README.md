# Bellabeat Analytics | End-to-End Wellness Analytics

Independent portfolio case study by Arunaday Gupta, using historical Fitbit tracking data as a proxy for consumer wellness behavior. Not commissioned by Bellabeat and not based on verified Bellabeat customers.

## Overview

This project connects Excel Power Query, PostgreSQL, Python and Power BI to investigate activity, sleep, tracking engagement and potential marketing strategies.

**Pipeline:** Fitbit CSVs → Excel / Power Query → PostgreSQL staging → dimensional model → analytical views → Python EDA, statistical tests and K-means → Power BI → business recommendations.

## Key findings

| Metric | Result |
|---|---:|
| Participants | 35 |
| Daily activity records | 1,373 |
| Average daily steps | 7,377.38 |
| Recorded days reaching 10,000 steps | 31.32% |
| Average recorded sleep | 7.05 hours |
| Sleep tracking adoption | 71.43% |
| Weight tracking adoption | 37.14% |

Exploratory K-means identified 17 low-activity users, 14 engaged wellness trackers and 4 highly active achievers. Three clusters were selected with a silhouette score of approximately 0.44, balancing separation and minimum cluster size. None of the four reported statistical tests reached the 5% significance threshold. These results are exploratory, not causal or evidence of equivalence.

## Dashboard gallery

### Executive Overview

![01_Executive_Overview](08_Dashboard_Images/01_Executive_Overview.png)

### Physical Activity

![02_Physical_Activity](08_Dashboard_Images/02_Physical_Activity.png)

### Sleep and Wellness

![03_Sleep_and_Wellness](08_Dashboard_Images/03_Sleep_and_Wellness.png)

### Customer Segmentation

![04_Customer_Segmentation](08_Dashboard_Images/04_Customer_Segmentation.png)

### Statistical Insights

![05_Statistical_Insights](08_Dashboard_Images/05_Statistical_Insights.png)

### Marketing Strategy

![06_Marketing_Strategy](08_Dashboard_Images/06_Marketing_Strategy.png)

## Repository guide

- `01_Raw_Data` and `02_Cleaned_Data`: local data placement instructions.
- `03_Excel`: workbook availability and methodology.
- `04_SQL`: 16 PostgreSQL scripts for ingestion, validation, dimensional modeling and analytics.
- `05_Python`: analysis notebook, dependency snapshot and selected analytical outputs.
- `06_PowerBI`: aggregate analytical exports; dashboard screenshots are in the gallery.
- `07_Reports`: business case study, executive summary and technical documentation.

## Reproduction

1. Obtain authorized raw data and prepare the nine cleaned CSVs as described in the technical report. The original workbook and participant-level exports are retained locally pending redistribution permission.
2. Install PostgreSQL and follow [the SQL guide](04_SQL/README_SQL.md) from the repository root.
3. In `05_Python`, create a Python 3.13 virtual environment (`python -m venv .venv`), activate it, and install `pip install -r requirements.txt`. The requirements snapshot was exported on Windows; other operating systems may need adjustments.
4. Copy `.env.example` to `.env`, set local database credentials, and run `Bellabeat_EDA.ipynb` from `05_Python` using the virtual environment kernel. Notebook outputs were cleared for publication; selected aggregate results and charts are retained separately.
5. For the original interactive Power BI report, use the locally retained PBIX, update PostgreSQL and CSV source paths, and refresh. This public package includes screenshots rather than the cached participant-level model.

## Reports

- [Business case study](07_Reports/Bellabeat_Business_Case_Study.pdf)
- [Executive summary](07_Reports/Bellabeat_Executive_Summary.pdf)
- [Technical documentation](07_Reports/Bellabeat_Technical_Documentation.pdf)

## Limitations and availability

Small historical convenience sample, incomplete tracking coverage, unequal observation counts and exploratory clustering limit generalization. SQL rolling averages weight dates equally; Power BI rolling averages weight activity records equally. Proposed marketing campaigns require prospective evaluation. The public package does not include participant-level datasets, cached workbooks or the PBIX pending confirmation of redistribution permissions. Full end-to-end execution has not been independently rerun during packaging.
