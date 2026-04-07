-- ===============================
-- CONVERSION TUNNEL
-- Focus : mesure du REACH (exposables vs exposés)
-- ===============================

WITH

-- ===============================
-- Étape 1 : Filtrer les audiences de la campagne
-- ===============================
customer_profiles_segments_filtered AS ( 

    SELECT
        DISTINCT user_id AS ppid,  -- Déduplication des utilisateurs + renommage
        segment_name

    FROM
        crf_carrefour_es_wh.customer_profiles_segments

    WHERE 
        user_id IS NOT NULL  -- On garde uniquement les utilisateurs identifiés

        -- Sélection des segments correspondant aux audiences de la campagne
        AND segment_name IN (
            'Competencia_Whisky_OMG',
            'Analytics-Environment-Data_AAB-Segments_Compradores-Ron_1_-_-20240318105757',
            'Analytics-Environment-Data_AAB-Segments_Compradores-coñac-brandy-y-similares_1_-_-20240318110327',
            'Analytics-Environment-Data_AAB-Segments_Compradores-Vodka_1_-_-20240318105710',
            'Compradores_Dewars_no_ultimos_60_dias',
            'Competencia_Dewars',
            'Analytics-Environment-Data_AAB-Segments_Compradores-Ginebra-ult-2-años_1_-_-20240318105843',
            'Analytics-Environment-Data_AAB-Segments_Compradores-licores-y-cremas_1_-_-20240318105453'
        ) -- ⚠️ À adapter selon les audiences de ta campagne
),

-- ===============================
-- Étape 2 : Construire la base exposable
-- ===============================
exposed_group AS (

    SELECT DISTINCT
        cps.ppid  -- Liste des utilisateurs appartenant aux segments ciblés

    FROM
        customer_profiles_segments_filtered cps
)

-- ===============================
-- Étape 3 : Calcul des métriques de reach
-- ===============================
SELECT
    cps.segment_name AS audience,  -- Nom de l’audience

    -- Nombre total d’utilisateurs ciblables (reach potentiel)
    COUNT(DISTINCT eg.ppid) AS exposables,

    -- Nombre d’utilisateurs réellement exposés (avec au moins une impression)
    COUNT(DISTINCT il.ppid) AS exposed_with_impression,

    -- Calcul du reach en pourcentage (exposés / exposables)
    ROUND(
        (COUNT(DISTINCT il.ppid) * 100.0 / COUNT(DISTINCT eg.ppid)), 
        1
    ) AS reach_percentage

FROM
    exposed_group eg

-- Jointure avec les logs d'impression publicitaire
LEFT JOIN
    crf_carrefour_es_wh.impression_logs_xandr il 
ON
    eg.ppid = il.ppid

-- Jointure pour récupérer le segment de chaque utilisateur
LEFT JOIN
    customer_profiles_segments_filtered cps
ON
    eg.ppid = cps.ppid

-- ===============================
-- Étape 4 : Filtre temporel / campagne
-- ===============================
WHERE 
    -- Filtre sur la période de diffusion de la campagne
    SUBSTR(partition_time_millis, 1,10) 
    BETWEEN '2024-03-20' AND '2024-04-20'

    -- Optionnel : filtre par campagne spécifique
    -- campaign_id = ""

-- ===============================
-- Étape 5 : Agrégation finale
-- ===============================
GROUP BY
    cps.segment_name