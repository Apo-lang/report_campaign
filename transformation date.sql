-- ===============================
-- Étape 1 : Sélection des audiences de la campagne
-- ===============================
WITH customer_profiles_segments_filtered AS ( 

    SELECT
        DISTINCT user_id AS ppid,  -- Déduplication des utilisateurs
        segment_name               -- Audience associée

    FROM
        crf_carrefour_es_wh.customer_profiles_segments

    WHERE 
        user_id IS NOT NULL  -- On garde uniquement les utilisateurs identifiés

        -- Filtre sur les segments utilisés dans la campagne
        AND segment_name IN (
            'Competencia_Whisky_OMG',
            'Analytics-Environment-Data_AAB-Segments_Compradores-Ron_1_-_-20240318105757',
            'Analytics-Environment-Data_AAB-Segments_Compradores-coñac-brandy-y-similares_1_-_-20240318110327',
            'Analytics-Environment-Data_AAB-Segments_Compradores-Vodka_1_-_-20240318105710',
            'Compradores_Dewars_no_ultimos_60_dias',
            'Competencia_Dewars',
            'Analytics-Environment-Data_AAB-Segments_Compradores-Ginebra-ult-2-años_1_-_-20240318105843',
            'Analytics-Environment-Data_AAB-Segments_Compradores-licores-y-cremas_1_-_-20240318105453'
        )
),

-- ===============================
-- Étape 2 : Filtrer et formater les logs d'impression
-- ===============================
impressions_filtered AS (

    SELECT 
        partition_time_millis,  -- Timestamp brut des impressions
        ppid,

        -- Conversion du timestamp en format date (YYYY-MM-DD)
        SUBSTR(partition_time_millis, 1,10) AS DATE_PART 

    FROM 
        lranalytics-eu-661061.crf_carrefour_es_wh.impression_logs_xandr

    WHERE 
        -- Filtre sur la période de campagne
        SUBSTR(partition_time_millis, 1,10) 
        BETWEEN '2024-03-20' AND '2024-04-20'

        -- On garde uniquement les utilisateurs identifiés
        AND ppid IS NOT NULL
)

-- ===============================
-- Étape 3 : Jointure audiences + impressions
-- ===============================
SELECT 
    ilf.partition_time_millis,  -- Date/heure de l’impression
    ilf.DATE_PART               -- Date formatée

FROM 
    customer_profiles_segments_filtered cps

-- On ne garde que les utilisateurs ayant eu une impression
INNER JOIN
    impressions_filtered ilf 
ON 
    cps.ppid = ilf.ppid

-- ===============================
-- Étape 4 : Agrégation finale
-- ===============================
GROUP BY
    1, 2