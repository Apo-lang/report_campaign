----CONVERSION TUNNEL----
---FOCUS ON CONVERSION RATE---


WITH customer_profiles_segments_filtered AS 
(
   SELECT DISTINCT
      user_id AS ppid,
      segment_name 
   FROM
      crf_carrefour_es_wh.customer_profiles_segments 
   WHERE
      user_id IS NOT NULL 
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
)
,
crf_PRODUCT_REFERENCE_filtered AS 
(
   SELECT DISTINCT
      barcode,
      global_main_holding_desc,
      -- if need to cross check
      local_brand_name,
      -- same
      item_desc 		-- same
   FROM
      crf_carrefour_es_wh.crf_product_reference 
   WHERE
      barcode IN 
      (
         '5000277000906',
         '5000277001200',
         '7640171033730',
         '7640171038001',
         '7640171038438'
      )
)
,
-- all barcodes under study, supported and non-supported
impression_logs_filtered AS 
(
   SELECT DISTINCT
      ppid,
      campaign_id 
   FROM
      crf_carrefour_es_wh.impression_logs_xandr 		
-- WHERE campaign_id IN ('0') -- filter on campaign ID
)
,
retail_transactions_with_ppid AS 
(
   -- to be able to join on PPIDs afterwards
   SELECT
      retail_transactions.trx_id,
      retail_transactions.trx_line_amount,
      retail_transactions.trx_line_quantity,
      retail_transactions.barcode,
      retail_transactions.card_id,
      retail_transactions.chain_type_desc,
      customer_audience.ppid 		-- other data (gender, age) are available for a premium
   FROM
      crf_carrefour_es_wh.crf_retail_transactions retail_transactions 
      LEFT JOIN
         crf_carrefour_es_wh.customer_audience customer_audience 
         ON retail_transactions.customer_id = customer_audience.customer_id 
   WHERE
      retail_transactions.trx_total_amount > 0 
      AND retail_transactions.barcode IS NOT NULL 
      AND retail_transactions.trx_type = "N" 		-- to outfilter refunds
      AND retail_transactions.trx_date BETWEEN '2024-03-20' AND '2024-04-20' -- filter on chosen date. Usually dates related to the campaign (1 week before, 2 weeks after)
      AND customer_audience.ppid IS NOT NULL 		-- same
)
SELECT
   SKU_type,
   SUM(shoppers) AS total_shoppers 
FROM
   (
      SELECT
         -- Dimensions : SKU supported/gamme, audience
         CASE
            WHEN
               pr.barcode IN 
               (
                  '5000277000906',
                  '5000277001200',
                  '7640171033730'
               )
            THEN
               'SKU supported' 
            ELSE
               'SKU gamme' 
         END
         AS SKU_type, cps.segment_name AS audience,	-- KPIs
         COUNT(DISTINCT t.ppid) AS shoppers 
      FROM
         retail_transactions_with_ppid t 
         INNER JOIN
            crf_PRODUCT_REFERENCE_filtered pr 
            ON t.barcode = pr.barcode 
         INNER JOIN
            customer_profiles_segments_filtered cps 
            ON t.ppid = cps.ppid 
      GROUP BY
         1, 2 
   )
   AS subquery 
GROUP BY
   SKU_type