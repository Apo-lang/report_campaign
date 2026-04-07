WITH
    customer_profiles_segments_filtered AS ( --To select audiences of the campaign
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
                             'Analytics-Environment-Data_AAB-Segments_Compradores-licores-y-cremas_1_-_-20240318105453')
    ),

    impressions_filtered as (
        SELECT 
            partition_time_millis, ppid SUBSTR(partition_time_millis, 1,10) AS DATE_PART --To change date format
        FROM 
            lranalytics-eu-661061.crf_carrefour_es_wh.impression_logs_xandr
        WHERE 
            partition_time_millis, ppid SUBSTR(partition_time_millis, 1,10) BETWEEN '2024-03-20' AND '2024-04-20' --select campaign dates 
        AND 
            PPID is not null
    )

SELECT 
    partition_time_millis, 
    DATE_PART
FROM 
    customer_profiles_segments_filtered cps
INNER JOIN
    impression_logs_filtered ilf 
ON 
    cps.ppid = ilf.ppid
GROUP BY
    1,2
