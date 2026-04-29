# Olist E-Commerce Sales & Strategy Dashboard

## 📌 Project Overview
This project involves a comprehensive analysis of 100k+ orders from Olist, a major Brazilian e-commerce marketplace. The objective was to transform raw, fragmented relational data into an executive-level performance dashboard to track business growth, regional delivery efficiency, and product category performance.

## 📂 Data Source
The dataset used for this analysis is the **Brazilian E-Commerce Public Dataset by Olist**, which contains information on 100k orders from 2016 to 2018.
* **Link:** [Olist Dataset on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

## 🛠️ Tech Stack
*   **Database:** PostgreSQL (Data Cleaning, Transformation, and Business Logic)
*   **Visualization:** Tableau (Interactive Dashboarding & Geospatial Mapping)
*   **Language:** SQL (Window Functions, CTEs, Joins)

## ⚙️ Project Workflow
Below is the data pipeline followed for this analysis:
<img src="[https://github.com/user-attachments/assets/9d789090-3ddc-4114-8b41-81515709f2ce](https://github.com/user-attachments/assets/9d789090-3ddc-4114-8b41-81515709f2ce)" width="700" alt="Project Workflow">

## 🚀 Data Engineering Workflow
The raw data was processed in several stages to ensure accuracy for the final dashboard:
1.  **Schema Design:** Established a relational structure with primary and foreign keys across 7+ tables.
2.  **Data Cleaning:** Handled null values in delivery timestamps and product specifications.
3.  **Transformation:** Created a `v_master_sales` view to consolidate order values, freight costs, and customer locations.
4.  **Localization:** Integrated a `category_translation` table to convert product categories from Portuguese to English for better accessibility.

## 📊 Key Insights & Analytics
*   **Financials:** The marketplace achieved a total revenue of **$15.63M** with an Average Order Value (AOV) of **$141**.
*   **Growth Trends:** Monthly revenue analysis shows steady growth, peaking in late 2017 to early 2018.
*   **Regional Concentration:** São Paulo (SP) remains the dominant revenue driver, though significant delivery lead-time variations exist across different Brazilian states.
*   **Top Categories:** Health & Beauty, Watches/Gifts, and Bed/Bath/Table are the primary revenue contributors.

## 🖼️ Dashboard Preview
![Dashboard Preview](https://github.com/user-attachments/assets/0ea096cd-067d-4c5e-bf07-330a8007dba2)


## 📁 Repository Structure
*   `olist_full_analysis.sql`: Full SQL script containing table creation, RFM analysis, and master view logic.
*   `Final_Olist_Master_Data.csv`: The cleaned and transformed dataset used for visualization.
*   `Olist_Executive_Dashboard.twbx`: The packaged Tableau workbook for local exploration.

## 🔗 Live Interactive Link
**[View the Interactive Dashboard on Tableau Public](https://public.tableau.com/app/profile/ekta.gupta8683/viz/Olist_Executive_Performance_Dashboard/Dashboard1?publish=yes)**
