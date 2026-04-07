-- ===============================
-- Étape 1 : Filtrer les segments clients pertinents
-- ===============================
WITH customer_profiles_segments_filtered AS ( 

    SELECT
        DISTINCT user_id AS ppid,  -- Déduplication des utilisateurs + renommage
        segment_name

    FROM
        crf_carrefour_es_wh.customer_profiles_segments

    WHERE 
        user_id IS NOT NULL  -- On garde uniquement les utilisateurs identifiés

        -- Filtre sur les segments utiles pour l’analyse (audiences ciblées)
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
-- Étape 2 : Filtrer les produits étudiés (scope produit)
-- ===============================
crf_PRODUCT_REFERENCE_filtered AS (

    SELECT
        DISTINCT barcode  -- Produits uniques

    FROM
        crf_carrefour_es_wh.crf_product_reference

    WHERE
        -- Liste des barcodes analysés (produits de l’étude)
        barcode IN (
            '5000277000906',
            '5000277001200',
            '7640171033730',
            '7640171038001',
            '7640171038438'
        )

), -- produits supportés et non supportés

-- ===============================
-- Étape 3 : Préparer les transactions avec PPID
-- ===============================
retail_transactions_with_ppid AS (

    SELECT
        retail_transactions.trx_id,
        retail_transactions.trx_line_amount,     -- Montant de la ligne
        retail_transactions.trx_line_quantity,   -- Quantité achetée
        retail_transactions.barcode,
        retail_transactions.card_id,
        retail_transactions.chain_type_desc,
        customer_audience.ppid                  -- Mapping vers identifiant utilisateur

    FROM
        crf_carrefour_es_wh.crf_retail_transactions retail_transactions

        -- Jointure pour récupérer le PPID
        LEFT JOIN
            crf_carrefour_es_wh.customer_audience customer_audience
            ON retail_transactions.customer_id = customer_audience.customer_id

    WHERE
        -- On garde uniquement les transactions valides
        retail_transactions.trx_total_amount > 0

        -- Exclusion des lignes sans produit
        AND retail_transactions.barcode IS NOT NULL

        -- Exclusion des remboursements
        AND retail_transactions.trx_type = "N"

        -- Fenêtre temporelle de la campagne
        AND retail_transactions.trx_date BETWEEN '2024-03-20' AND '2024-04-20'

        -- On garde uniquement les utilisateurs identifiés
        AND customer_audience.ppid IS NOT NULL
),

-- ===============================
-- Étape 4 : Définir le groupe exposable
-- ===============================
exposed_group AS (

    SELECT DISTINCT
        cps.ppid  -- Liste des utilisateurs appartenant aux segments définis

    FROM
        customer_profiles_segments_filtered cps
)

-- ===============================
-- Étape 5 : Calcul des métriques finales
-- ===============================
SELECT
    cps.segment_name AS audience,  -- Nom du segment

    -- Nombre total d’utilisateurs exposables (dans les segments)
    COUNT(DISTINCT eg.ppid) AS exposables,

    -- Nombre d’utilisateurs ayant eu au moins une impression publicitaire
    COUNT(DISTINCT il.ppid) AS exposed_with_impression

FROM
    exposed_group eg

-- Jointure avec les logs d'impression publicitaire (Xandr)
LEFT JOIN
    crf_carrefour_es_wh.impression_logs_xandr il
ON
    eg.ppid = il.ppid

-- Jointure pour récupérer le segment associé à chaque utilisateur
LEFT JOIN
    customer_profiles_segments_filtered cps
ON
    eg.ppid = cps.ppid

-- Agrégation par segment
GROUP BY
    cps.segment_name