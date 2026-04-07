-- Création d'une CTE pour identifier et segmenter les utilisateurs
WITH customer_segment AS (

    -- Sélection des utilisateurs uniques (DISTINCT) avec leur segment associé
    SELECT
        DISTINCT user_id AS ppid,  -- On renomme user_id en ppid et on déduplique

        -- Attribution d'un groupe selon le nom du segment
        CASE 
            -- Si le segment correspond aux utilisateurs exposés
            WHEN (segment_name LIKE "%Segments_ACTIVIA_09_buyers_6M_hors_tribe_V2_exposed%") 
                THEN "exposed_group" 

            -- Si le segment correspond au groupe de contrôle
            WHEN (segment_name LIKE "%Segments_ACTIVIA_09_buyers_6M_hors_tribe_1%") 
                THEN "control_group" 

            -- Tous les autres cas
            ELSE "other" 
        END AS segment 

    -- Source des données : table des segments clients
    FROM 
        `lranalytics-eu-700001.crf_fr_wh.customer_profiles_segments`

    -- Filtrage des données
    WHERE 
        -- On limite aux segments ACTIVIA 6 mois (TK audiences)
        segment_name LIKE "%Segments_ACTIVIA_09_buyers_6M%"

        -- On exclut les utilisateurs sans identifiant
        AND user_id IS NOT NULL
)

-- Requête finale : affichage du résultat de la CTE
SELECT * 
FROM customer_segment