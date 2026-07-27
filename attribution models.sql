-- 1. First-Touch Attribution Model (converting users only)
WITH converting_users AS (
  SELECT
    fullVisitorId,
    visitStartTime AS conversion_time,
    SUM(totals.totalTransactionRevenue / 1000000) AS actual_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE totals.transactions >= 1
    AND _TABLE_SUFFIX BETWEEN '20170101' AND '20170331'
  GROUP BY 1, 2
),

valid_touchpoints AS (
  SELECT
    t.fullVisitorId,
    c.conversion_time,
    c.actual_revenue,

    CASE 
      WHEN t.trafficSource.source = '(direct)' AND t.trafficSource.medium IN ('(not set)', '(none)') THEN 'Direct'
      WHEN t.trafficSource.medium = 'organic' THEN 'Organic Search'
      WHEN t.trafficSource.medium LIKE '%cpc%' THEN 'Paid Search'
      WHEN t.trafficSource.medium = 'referral' THEN 'Referral'
      ELSE 'Other / Unassigned' 
    END AS channel_group,

    ROW_NUMBER() OVER(PARTITION BY t.fullVisitorId, c.conversion_time ORDER BY t.visitStartTime ASC) AS touch_sequence

  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*` t
  INNER JOIN converting_users c
    ON t.fullVisitorId = c.fullVisitorId
    AND t.visitStartTime <= c.conversion_time 
  WHERE t._TABLE_SUFFIX BETWEEN '20161001' AND '20170331'
)

SELECT
  channel_group,
  COUNT(DISTINCT fullVisitorId) AS total_converting_users,
  ROUND(SUM(actual_revenue), 2) AS first_touch_revenue
FROM valid_touchpoints
WHERE touch_sequence = 1
GROUP BY channel_group
ORDER BY first_touch_revenue DESC;

-- 2. Last-Click Attribution Model
SELECT 
  CASE 
    WHEN trafficSource.source = '(direct)' AND trafficSource.medium IN ('(not set)', '(none)') THEN 'Direct'
    WHEN trafficSource.medium = 'organic' THEN 'Organic Search'
    WHEN trafficSource.medium LIKE '%cpc%' THEN 'Paid Search'
    WHEN trafficSource.medium = 'referral' THEN 'Referral'
    ELSE 'Other / Unassigned' 
  END AS channel_group,
  COUNT(DISTINCT fullVisitorId) AS total_converting_users,
  ROUND(SUM(totals.totalTransactionRevenue / 1000000), 2) AS last_click_revenue
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE totals.transactions >= 1 
  AND _TABLE_SUFFIX BETWEEN '20170101' AND '20170331' 
GROUP BY channel_group
ORDER BY last_click_revenue DESC;

---3. linear attribution model
WITH converting_users AS (
  SELECT
    fullVisitorId,
    visitStartTime AS conversion_time,
    SUM(totals.totalTransactionRevenue / 1000000) AS actual_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE totals.transactions >= 1
    AND _TABLE_SUFFIX BETWEEN '20170101' AND '20170331'
  GROUP BY 1, 2
),

valid_interactions AS (
  SELECT
    t.fullVisitorId,
    c.conversion_time,
    c.actual_revenue,

    CASE 
      WHEN t.trafficSource.source = '(direct)' AND t.trafficSource.medium IN ('(not set)', '(none)') THEN 'Direct'
      WHEN t.trafficSource.medium = 'organic' THEN 'Organic Search'
      WHEN t.trafficSource.medium LIKE '%cpc%' THEN 'Paid Search'
      WHEN t.trafficSource.medium = 'referral' THEN 'Referral'
      ELSE 'Other / Unassigned' 
    END AS channel_group,

    COUNT(t.visitStartTime) OVER(PARTITION BY t.fullVisitorId, c.conversion_time) AS total_touches

  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*` t
  INNER JOIN converting_users c
    ON t.fullVisitorId = c.fullVisitorId
    AND t.visitStartTime <= c.conversion_time 
  WHERE t._TABLE_SUFFIX BETWEEN '20161001' AND '20170331'
)

SELECT
  channel_group,
  COUNT(DISTINCT fullVisitorId) AS total_converting_users,
  ROUND(SUM(actual_revenue / total_touches), 2) AS linear_distributed_revenue
FROM valid_interactions
GROUP BY 1
ORDER BY 3 DESC;

---- 4. position (U Shaped model)
 WITH converting_users AS (
  SELECT
    fullVisitorId,
    visitStartTime AS conversion_time,
    SUM(totals.totalTransactionRevenue / 1000000) AS actual_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE totals.transactions >= 1
    AND _TABLE_SUFFIX BETWEEN '20170101' AND '20170331'
  GROUP BY 1, 2
),

valid_touchpoints AS (
  SELECT
    t.fullVisitorId,
    c.conversion_time,
    c.actual_revenue,

    CASE 
      WHEN t.trafficSource.source = '(direct)' AND t.trafficSource.medium IN ('(not set)', '(none)') THEN 'Direct'
      WHEN t.trafficSource.medium = 'organic' THEN 'Organic Search'
      WHEN t.trafficSource.medium LIKE '%cpc%' THEN 'Paid Search'
      WHEN t.trafficSource.medium = 'referral' THEN 'Referral'
      ELSE 'Other / Unassigned' 
    END AS channel_group,

    COUNT(t.visitStartTime) OVER(PARTITION BY t.fullVisitorId, c.conversion_time) AS total_touches,
    ROW_NUMBER() OVER(PARTITION BY t.fullVisitorId, c.conversion_time ORDER BY t.visitStartTime ASC) AS touch_sequence

  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*` t
  INNER JOIN converting_users c
    ON t.fullVisitorId = c.fullVisitorId
    AND t.visitStartTime <= c.conversion_time 
  WHERE t._TABLE_SUFFIX BETWEEN '20161001' AND '20170331'
),

weighted_touches AS (
  SELECT
    *,
    CASE 
      WHEN total_touches = 1 THEN 1.0
      WHEN total_touches = 2 THEN 0.5
      WHEN touch_sequence = 1 THEN 0.4
      WHEN touch_sequence = total_touches THEN 0.4
      ELSE 0.2 / (total_touches - 2)
    END AS credit_weight
  FROM valid_touchpoints
)

SELECT
  channel_group,
  ROUND(SUM(actual_revenue * credit_weight), 2) AS position_based_revenue
FROM weighted_touches
GROUP BY 1
ORDER BY 2 DESC;


--- 5.channel path analysis

WITH converting_users AS (
  SELECT
    fullVisitorId,
    visitStartTime AS conversion_time,
    SUM(totals.totalTransactionRevenue / 1000000) AS actual_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE totals.transactions >= 1
    AND _TABLE_SUFFIX BETWEEN '20170101' AND '20170331'
  GROUP BY 1, 2
),

valid_touchpoints AS (
  SELECT
    t.fullVisitorId,
    c.conversion_time,
    c.actual_revenue,

    CASE 
      WHEN t.trafficSource.source = '(direct)' AND t.trafficSource.medium IN ('(not set)', '(none)') THEN 'Direct'
      WHEN t.trafficSource.medium = 'organic' THEN 'Organic Search'
      WHEN t.trafficSource.medium LIKE '%cpc%' THEN 'Paid Search'
      WHEN t.trafficSource.medium IN ('social', 'social-network', 'social-media') THEN 'Organic Social'
      WHEN t.trafficSource.medium = 'referral' THEN 'Referral'
      ELSE 'Other / Unassigned' 
    END AS channel_group,

    ROW_NUMBER() OVER(PARTITION BY t.fullVisitorId, c.conversion_time ORDER BY t.visitStartTime ASC) AS touch_sequence

  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*` t
  INNER JOIN converting_users c
    ON t.fullVisitorId = c.fullVisitorId
    AND t.visitStartTime <= c.conversion_time 
  WHERE t._TABLE_SUFFIX BETWEEN '20161001' AND '20170331'
),

collapsed_touchpoints AS (
  SELECT 
    *,
    LAG(channel_group) OVER(PARTITION BY fullVisitorId, conversion_time ORDER BY touch_sequence) AS previous_channel
  FROM valid_touchpoints
),

user_paths AS (
  SELECT
    fullVisitorId,
    conversion_time,
    MAX(actual_revenue) AS actual_revenue,
    COUNT(touch_sequence) AS path_length,
    STRING_AGG(channel_group, ' > ' ORDER BY touch_sequence ASC) AS channel_path
  FROM collapsed_touchpoints
  WHERE channel_group != COALESCE(previous_channel, '') 
  GROUP BY 1, 2
)

SELECT
  channel_path,
  path_length,
  COUNT(DISTINCT fullVisitorId) AS total_conversions,
  ROUND(SUM(actual_revenue), 2) AS total_revenue
FROM user_paths
GROUP BY 1, 2
ORDER BY total_revenue DESC;