--Create a user-level segmentation view

CREATE OR REPLACE VIEW analytics.vw_customer_segments AS

WITH activity AS (
    SELECT
        id,
        COUNT(*) AS activity_days,
        AVG(total_steps) AS avg_daily_steps,
        AVG(total_active_minutes) AS avg_active_minutes,
        AVG(sedentary_minutes) AS avg_sedentary_minutes,
        AVG(calories) AS avg_daily_calories,

        100.0 * COUNT(*) FILTER (
            WHERE total_steps >= 10000
        ) / NULLIF(COUNT(total_steps), 0)
            AS goal_achievement_pct

    FROM core.fact_daily_activity
    GROUP BY id
),

sleep AS (
    SELECT
        id,
        COUNT(*) AS sleep_days,
        AVG(sleep_hours) AS avg_sleep_hours,
        AVG(sleep_efficiency) * 100
            AS avg_sleep_efficiency_pct

    FROM core.fact_daily_sleep
    GROUP BY id
),

weight AS (
    SELECT
        id,
        COUNT(*) AS weight_logs
    FROM core.fact_weight_log
    GROUP BY id
)

SELECT
    u.id,

    COALESCE(a.activity_days, 0) AS activity_days,
    COALESCE(s.sleep_days, 0) AS sleep_days,
    COALESCE(w.weight_logs, 0) AS weight_logs,

    ROUND(a.avg_daily_steps, 2) AS avg_daily_steps,
    ROUND(a.avg_active_minutes, 2) AS avg_active_minutes,
    ROUND(a.avg_sedentary_minutes, 2)
        AS avg_sedentary_minutes,
    ROUND(a.avg_daily_calories, 2) AS avg_daily_calories,
    ROUND(a.goal_achievement_pct, 2)
        AS goal_achievement_pct,

    ROUND(s.avg_sleep_hours, 2) AS avg_sleep_hours,
    ROUND(s.avg_sleep_efficiency_pct, 2)
        AS avg_sleep_efficiency_pct,

    -- Physical activity segmentation
    CASE
        WHEN a.avg_daily_steps IS NULL
            THEN 'No Activity Data'
        WHEN a.avg_daily_steps < 5000
            THEN 'Sedentary'
        WHEN a.avg_daily_steps < 7500
            THEN 'Low Active'
        WHEN a.avg_daily_steps < 10000
            THEN 'Moderately Active'
        WHEN a.avg_daily_steps < 12500
            THEN 'Active'
        ELSE 'Highly Active'
    END AS activity_segment,

    -- Tracking consistency
    CASE
        WHEN COALESCE(a.activity_days, 0) = 0
            THEN 'No Activity Data'
        WHEN a.activity_days < 15
            THEN 'Low Engagement'
        WHEN a.activity_days < 30
            THEN 'Moderate Engagement'
        WHEN a.activity_days < 45
            THEN 'High Engagement'
        ELSE 'Very High Engagement'
    END AS engagement_segment,

    -- Number of features used
    (
        CASE WHEN a.id IS NOT NULL THEN 1 ELSE 0 END
        +
        CASE WHEN s.id IS NOT NULL THEN 1 ELSE 0 END
        +
        CASE WHEN w.id IS NOT NULL THEN 1 ELSE 0 END
    ) AS features_used,

    -- Multi-feature segmentation
    CASE
        WHEN a.id IS NOT NULL
         AND s.id IS NOT NULL
         AND w.id IS NOT NULL
            THEN 'Full Wellness Tracker'

        WHEN a.id IS NOT NULL
         AND s.id IS NOT NULL
            THEN 'Activity and Sleep Tracker'

        WHEN a.id IS NOT NULL
         AND w.id IS NOT NULL
            THEN 'Activity and Weight Tracker'

        WHEN a.id IS NOT NULL
            THEN 'Activity Only Tracker'

        ELSE 'Other Tracker'
    END AS customer_segment

FROM core.dim_user u

LEFT JOIN activity a ON u.id = a.id
LEFT JOIN sleep s ON u.id = s.id
LEFT JOIN weight w ON u.id = w.id;

--Analyze customer segments
--Business question: Which types of wellness trackers are most prevalent, and how do their behaviors differ?
SELECT
    customer_segment,
    COUNT(*) AS unique_users,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (), 2
    ) AS customer_share_pct,

    ROUND(AVG(activity_days), 2)
        AS avg_tracking_days,

    ROUND(AVG(avg_daily_steps), 2)
        AS avg_daily_steps,

    ROUND(AVG(avg_sleep_hours), 2)
        AS avg_sleep_hours,

    ROUND(AVG(goal_achievement_pct), 2)
        AS avg_goal_achievement_pct,

    ROUND(AVG(features_used), 2)
        AS avg_features_used

FROM analytics.vw_customer_segments

GROUP BY customer_segment
ORDER BY unique_users DESC;

--Activity and engagement cross-segmentation
--Business question: Which combinations of physical activity and tracking engagement represent potential marketing opportunities?

SELECT
    activity_segment,
    engagement_segment,
    COUNT(*) AS unique_users,

    ROUND(AVG(avg_daily_steps), 2)
        AS avg_daily_steps,

    ROUND(AVG(activity_days), 2)
        AS avg_tracking_days,

    ROUND(AVG(goal_achievement_pct), 2)
        AS avg_goal_achievement_pct,

    ROUND(AVG(features_used), 2)
        AS avg_features_used

FROM analytics.vw_customer_segments

GROUP BY
    activity_segment,
    engagement_segment

ORDER BY unique_users DESC;
