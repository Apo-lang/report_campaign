-- Création d'une CTE (Common Table Expression) pour préparer les données clients segmentées
WITH customer_segment AS (

  -- Sélection des colonnes utiles et création d'un segment métier
  SELECT
    segment_name,

    -- Classification des utilisateurs en groupes selon le segment_name
    CASE
      -- Si le segment correspond à des segments exposés → groupe_exposé
      WHEN segment_name in (
        "Analytics-Environment-Data_AE-Segments_MATTEL_2023_HW_V4_EXPOSED_1_-_-20231206105406",
        "Analytics-Environment-Data_AE-Segments_MATTEL_2023_FP_V4_EXPOSED_1_-_-20231206105406",
        "Analytics-Environment-Data_AE-Segments_MATTEL_2023_BB_V4_EXPOSED_1_-_-20231206105406"
      ) THEN "groupe_exposé"

      -- Si le segment correspond à des groupes de contrôle → control_group
      WHEN segment_name in (
        "ABI_TK_Acheteurs_Triple_Karmelite_12M_control",
        "ABI_TK_Acheteurs_bieres_specialite_12M_control",
        "ABI_TK_acheteurs_lager_12M_control"
      ) THEN "control_group"

      -- Tous les autres cas → other
      ELSE "other"
    END AS segment,

    -- Renommage de user_id en ppid (identifiant utilisateur)
    user_id AS ppid,

  -- Source des données : table des profils clients avec un échantillonnage de 10%
  FROM
    lranalytics-eu-665361.crf_artefact_fr_wh.customer_profiles_segments 
    TABLESAMPLE SYSTEM (10 PERCENT)

  -- Filtre pour exclure les utilisateurs sans identifiant
  WHERE user_id IS NOT NULL

  -- Tri des données pour structurer le résultat intermédiaire
  ORDER BY 1,2
)

-- Requête finale : récupération de toutes les données préparées dans la CTE
SELECT * 
FROM customer_segment