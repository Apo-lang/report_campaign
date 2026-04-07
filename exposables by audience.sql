-- ===============================
-- Étape 1 : Filtrer les segments clients pertinents
-- ===============================
WITH customer_profiles_segments_filtered AS ( 

    SELECT
        DISTINCT user_id AS ppid,  -- On déduplique les utilisateurs et renomme user_id en ppid
        segment_name

    FROM
        crf_carrefour_es_wh.customer_profiles_segments

    WHERE 
        user_id IS NOT NULL  -- On garde uniquement les utilisateurs identifiés

        -- On filtre uniquement les segments utiles pour l'analyse (audiences ciblées)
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
-- Étape 2 : Filtrer les produits (barcodes étudiés)
-- ===============================
crf_PRODUCT_REFERENCE_filtered AS (

    SELECT
        DISTINCT barcode  -- On récupère les produits uniques

    FROM
        crf_carrefour_es_wh.crf_product_reference

    WHERE
        -- Liste des produits analysés (scope de l’étude)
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
retail_transactions_with_ppid AS ( -- permet de joindre ensuite avec les audiences

    SELECT
        retail_transactions.trx_id,
        retail_transactions.trx_line_amount,     -- montant de la ligne de transaction
        retail_transactions.trx_line_quantity,   -- quantité achetée
        retail_transactions.barcode,
        retail_transactions.card_id,
        retail_transactions.chain_type_desc,
        customer_audience.ppid                  -- récupération du ppid via jointure

        -- D'autres variables (âge, genre, etc.) peuvent être ajoutées si disponibles

    FROM
        crf_carrefour_es_wh.crf_retail_transactions retail_transactions

        -- Jointure pour récupérer le PPID à partir du customer_id
        LEFT JOIN
            crf_carrefour_es_wh.customer_audience customer_audience
            ON retail_transactions.customer_id = customer_audience.customer_id

    WHERE
        -- On garde uniquement les transactions valides
        retail_transactions.trx_total_amount > 0

        -- On exclut les lignes sans produit
        AND retail_transactions.barcode IS NOT NULL

        -- On exclut les remboursements (trx_type ≠ normal)
        AND retail_transactions.trx_type = "N"

        -- Filtre temporel : période d’analyse autour de la campagne
        AND retail_transactions.trx_date BETWEEN '2024-03-20' AND '2024-04-20'

        -- On garde uniquement les utilisateurs identifiés
        AND customer_audience.ppid IS NOT NULL
)

-- ===============================
-- Étape 4 : Résultat final
-- ===============================
SELECT
    cps.segment_name AS audience,              -- Nom du segment
    COUNT(DISTINCT cps.ppid) AS exposables    -- Nombre d'utilisateurs uniques par segment

FROM
    customer_profiles_segments_filtered cps

-- Agrégation par audience
GROUP BY
    cps.segment_name