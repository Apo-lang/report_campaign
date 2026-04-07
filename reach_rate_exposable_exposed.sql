----CONVERSION TUNNEL----
---Focus on REACH with exposable & exposed group---

WITH
    customer_profiles_segments_filtered AS ( 
    SELECT
        DISTINCT user_id AS ppid, 
        segment_name
    FROM
        crf_carrefour_es_wh.customer_profiles_segments
    WHERE 
        user_id IS NOT NULL
        AND segment_name IN ('Competencia_Whisky_OMG',
                             'Analytics-Environment-Data_AAB-Segments_Compradores-Ron_1_-_-20240318105757',
                             'Analytics-Environment-Data_AAB-Segments_Compradores-coñac-brandy-y-similares_1_-_-20240318110327',
                             'Analytics-Environment-Data_AAB-Segments_Compradores-Vodka_1_-_-20240318105710',
                             'Compradores_Dewars_no_ultimos_60_dias',
                             'Competencia_Dewars',
                             'Analytics-Environment-Data_AAB-Segments_Compradores-Ginebra-ult-2-años_1_-_-20240318105843',
                             'Analytics-Environment-Data_AAB-Segments_Compradores-licores-y-cremas_1_-_-20240318105453') --Replace segment_name by your campaign audiences
    ),


    exposed_group AS (
    SELECT DISTINCT
        cps.ppid
    FROM
        customer_profiles_segments_filtered cps
    )

SELECT
    cps.segment_name AS audience,
    COUNT(DISTINCT eg.ppid) AS exposables,
    COUNT(DISTINCT il.ppid) AS exposed_with_impression,
    ROUND((COUNT(DISTINCT il.ppid) * 100.0 / COUNT(DISTINCT eg.ppid)), 1) AS reach_percentage --To calculate REACH
FROM
    exposed_group eg
LEFT JOIN
    crf_carrefour_es_wh.impression_logs_xandr il 
ON
    eg.ppid = il.ppid
LEFT JOIN
    customer_profiles_segments_filtered cps
ON
    eg.ppid = cps.ppid
WHERE 
    SUBSTR(partition_time_millis, 1,10) BETWEEN '2024-03-20' AND '2024-04-20' -- filter on chosen date. Usually dates related to the campaign (1 week before, 2 weeks after)
    --campaign_id = "" -- Or filter on campaign_id. 
GROUP BY
    cps.segment_name
