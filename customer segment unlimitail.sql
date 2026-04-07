WITH customer_segment AS (
    SELECT
        DISTINCT user_id AS ppid, 
        CASE WHEN (segment_name LIKE "%Segments_ACTIVIA_09_buyers_6M_hors_tribe_V2_exposed%") THEN "exposed_group" 
        WHEN (segment_name LIKE "%Segments_ACTIVIA_09_buyers_6M_hors_tribe_1%") THEN "control_group" 
        ELSE "other" 
        END AS segment 
    FROM 
    `lranalytics-eu-700001.crf_fr_wh.customer_profiles_segments`
    WHERE 
        segment_name LIKE "%Segments_ACTIVIA_09_buyers_6M%" --filter on TK audiences
        AND user_id IS NOT NULL
)
select * from customer_segment