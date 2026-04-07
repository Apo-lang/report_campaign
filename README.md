# 📊 Retail Media Campaign Analysis — End-to-End SQL Project

## 🧠 Project Overview

This project showcases an end-to-end analysis of a **retail media campaign**, using SQL to measure performance across the full customer journey:

> 🎯 Audience → 👀 Exposure → 🛒 Purchase

The objective is to evaluate how effectively a campaign reaches its target audience and drives real business outcomes.

---

## 🚀 Key Objectives

* Identify **target audiences** using segmentation data
* Measure **actual reach** (who was exposed to ads)
* Analyze **purchase behavior post-exposure**
* Compare performance between:

  * Supported SKUs (advertised products)
  * Non-supported SKUs (rest of the range)
* Lay the groundwork for **conversion rate and uplift analysis**

---

## 🧱 Data Model

The analysis combines multiple datasets:

| Dataset                      | Description                           |
| ---------------------------- | ------------------------------------- |
| `customer_profiles_segments` | Audience segmentation (target groups) |
| `impression_logs_xandr`      | Ad impressions (exposure data)        |
| `crf_retail_transactions`    | Transactional purchase data           |
| `customer_audience`          | Mapping to unified user ID (`ppid`)   |
| `crf_product_reference`      | Product metadata                      |

---

## 🔁 Analytical Framework

### 1. 🎯 Audience Construction

* Filter campaign-specific segments
* Deduplicate users (`ppid`)
* Build the **exposable population**

👉 Output: Total number of users eligible for the campaign

---

### 2. 👀 Reach Analysis

* Join audiences with impression logs
* Identify users with at least one ad exposure

**KPIs:**

* `Exposables`
* `Exposed Users`
* `Reach (%)`

👉 Measures campaign delivery efficiency

---

### 3. 🛒 Conversion Analysis

* Join exposed users with transaction data
* Identify **buyers (shoppers)**

Breakdown:

* By audience segment
* By product type:

  * `Supported SKUs`
  * `Full Range (Gamme)`

👉 Measures behavioral impact of the campaign

---

### 4. 📈 Time-Based Delivery

* Extract daily impression volume
* Analyze campaign pacing over time

👉 Useful for identifying:

* delivery peaks
* underdelivery periods

---

## 📊 Example KPIs

* Reach (%)
* Number of exposed users
* Number of buyers
* Buyers per segment
* Buyers per SKU type

---

## ⚠️ Methodological Considerations

### ✔️ Deduplication Matters

Users may:

* Belong to multiple segments
* Receive multiple impressions

👉 Always use `COUNT(DISTINCT ppid)`

---

### ✔️ Join Strategy Impacts Results

Improper filtering can bias results:

* `LEFT JOIN + WHERE` on impressions ⇒ removes non-exposed users
* Best practice: filter inside the `JOIN`

---

### ✔️ Reach ≠ Frequency

* Current analysis measures **unique users reached**
* Not the number of impressions per user

---

### ✔️ Conversion Rate (Next Step)

This project identifies buyers but does not yet compute a full conversion rate.

👉 Target formula:

```id="p4s8fd"
conversion_rate = buyers_exposed / exposed_users
```

---

## 🔥 Business Insights Enabled

With this framework, you can answer:

* Is the campaign reaching its intended audience?
* What proportion of the audience is actually exposed?
* Are exposed users more likely to purchase?
* Are advertised products driving incremental sales?

---

## 🛠️ Technical Highlights

* Modular SQL using **CTEs for readability**
* Clear separation between:

  * audience
  * exposure
  * transactions
* Scalable logic adaptable to any campaign
* Designed for integration into BI tools (Looker, Power BI)

---

## 📌 Limitations & Next Steps

### Current Limitations

* No exposed vs control comparison
* No frequency analysis
* No attribution window refinement

### Planned Improvements

* Add **control group** for uplift measurement
* Compute **true conversion rate**
* Add **frequency & recency metrics**
* Integrate **media cost → ROI analysis**

---

## 💼 Why This Project Matters

This project demonstrates the ability to:

* Translate business questions into data logic
* Work with complex relational datasets
* Build structured analytical pipelines
* Apply marketing measurement concepts in SQL

---

## 👋 About Me

Data analyst with a strong focus on **marketing & retail media analytics**, passionate about turning raw data into actionable insights.

---

⭐ If you found this project interesting, feel free to connect or reach out!
