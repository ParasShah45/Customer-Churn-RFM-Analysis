# DAX Measures

Power BI measures used in the Customer Churn & RFM Segmentation Dashboard.
Table used: `customer_rfm_scores` (imported from MySQL).

---

## KPI Card: Revenue at Risk

Single number a stakeholder sees in 2 seconds — headline of the whole project.

```DAX
Revenue At Risk = 
CALCULATE(
    SUM(customer_rfm_scores[monetary]),
    customer_rfm_scores[segment] IN {"At-Risk", "Lost"}
)
```

```DAX
Total Revenue = SUM(customer_rfm_scores[monetary])
```

% of total revenue sitting in At-Risk/Lost — more impactful than raw $.

```DAX
Revenue At Risk % = 
DIVIDE([Revenue At Risk], [Total Revenue], 0)
```

---

## KPI Card: Customers at Risk

```DAX
Customers At Risk = 
CALCULATE(
    COUNTROWS(customer_rfm_scores),
    customer_rfm_scores[segment] IN {"At-Risk", "Lost"}
)
```

```DAX
Total Customers = COUNTROWS(customer_rfm_scores)
```

```DAX
Customers At Risk % = 
DIVIDE([Customers At Risk], [Total Customers], 0)
```

---

## Segment Breakdown Visual (donut/bar)

Drag `segment` + this measure into chart, no extra DAX needed.
Visual: `segment` (axis) x Revenue (value) x Customer Count (value).

```DAX
Customer Count = COUNTROWS(customer_rfm_scores)
```

---

## Heatmap: r_score (rows) x f_score (columns) x value (color)

Use Matrix visual: Rows = `r_score`, Columns = `f_score`, Values = measures below.
Color saturation = churn risk concentration.

```DAX
Heatmap Customer Count = COUNTROWS(customer_rfm_scores)
```

```DAX
Heatmap Revenue = SUM(customer_rfm_scores[monetary])
```
