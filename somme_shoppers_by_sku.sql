-- ===============================
-- CONVERSION TUNNEL
-- Focus : analyse du taux de conversion (shoppers)
-- ===============================

WITH

-- ===============================
-- Étape 1 : Filtrer les audiences (segments campagne)
-- ===============================
customer_profiles_segments_filtered AS 
(
   SELECT DISTINCT
      user_id AS ppid,       -- Identifiant utilisateur
      segment_name           -- Audience associée
   FROM
      crf_carrefour_es_wh.customer_profiles_segments 
   WHERE
      user_id IS NOT NULL    -- On garde uniquement les utilisateurs identifiés

      -- Sélection des audiences pertinentes pour la campagne
      AND segment_name IN 
      (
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
crf_PRODUCT_REFERENCE_filtered AS 
(
   SELECT DISTINCT
      barcode,
      global_main_holding_desc,  -- Catégorie globale produit
      local_brand_name,          -- Marque
      item_desc                  -- Description produit
   FROM
      crf_carrefour_es_wh.crf_product_reference 
   WHERE
      -- Liste des produits analysés
      barcode IN 
      (
         '5000277000906',
         '5000277001200',
         '7640171033730',
         '7640171038001',
         '7640171038438'
      )
),

-- ===============================
-- Étape 3 : Logs d'impression (exposition média)
-- ===============================
impression_logs_filtered AS 
(
   SELECT DISTINCT
      ppid,
      campaign_id 
   FROM
      crf_carrefour_es_wh.impression_logs_xandr 		

   -- Optionnel : filtrer sur une campagne spécifique
   -- WHERE campaign_id IN ('0')
),

-- ===============================
-- Étape 4 : Transactions enrichies avec PPID
-- ===============================
retail_transactions_with_ppid AS 
(
   SELECT
      retail_transactions.trx_id,
      retail_transactions.trx_line_amount,     -- Montant dépensé
      retail_transactions.trx_line_quantity,   -- Quantité achetée
      retail_transactions.barcode,
      retail_transactions.card_id,
      retail_transactions.chain_type_desc,
      customer_audience.ppid                  -- Mapping utilisateur

   FROM
      crf_carrefour_es_wh.crf_retail_transactions retail_transactions 

      -- Jointure pour récupérer le PPID
      LEFT JOIN
         crf_carrefour_es_wh.customer_audience customer_audience 
         ON retail_transactions.customer_id = customer_audience.customer_id 

   WHERE
      retail_transactions.trx_total_amount > 0     -- Transactions valides
      AND retail_transactions.barcode IS NOT NULL  -- Produits identifiés
      AND retail_transactions.trx_type = "N"       -- Exclusion des remboursements

      -- Fenêtre temporelle d’analyse (campagne)
      AND retail_transactions.trx_date BETWEEN '2024-03-20' AND '2024-04-20'

      AND customer_audience.ppid IS NOT NULL       -- Utilisateurs identifiés
)

-- ===============================
-- Étape 5 : Calcul des shoppers par type de SKU
-- ===============================
SELECT
   SKU_type,

   -- Nombre total d’acheteurs uniques
   SUM(shoppers) AS total_shoppers 

FROM
(
   SELECT
      -- ===============================
      -- Classification des produits
      -- ===============================
      CASE
         -- Produits supportés par la campagne
         WHEN pr.barcode IN 
         (
            '5000277000906',
            '5000277001200',
            '7640171033730'
         )
         THEN 'SKU supported'

         -- Autres produits (gamme)
         ELSE 'SKU gamme'
      END AS SKU_type,

      cps.segment_name AS audience,  -- Audience

      -- KPI : nombre d’acheteurs uniques
      COUNT(DISTINCT t.ppid) AS shoppers 

   FROM
      retail_transactions_with_ppid t 

      -- Jointure avec les produits étudiés
      INNER JOIN
         crf_PRODUCT_REFERENCE_filtered pr 
         ON t.barcode = pr.barcode 

      -- Jointure avec les audiences
      INNER JOIN
         customer_profiles_segments_filtered cps 
         ON t.ppid = cps.ppid 

   -- Agrégation par type de produit et audience
   GROUP BY
      1, 2 

) AS subquery 

-- Agrégation finale uniquement par type de SKU
GROUP BY
   SKU_type