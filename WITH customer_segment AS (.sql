WITH customer_segment AS (
SELECT
segment_name,
CASE
WHEN segment_name in ("Analytics-Environment-Data_AE-Segments_MATTEL_2023_HW_V4_EXPOSED_1_-_-20231206105406",
"Analytics-Environment-Data_AE-Segments_MATTEL_2023_FP_V4_EXPOSED_1_-_-20231206105406",
"Analytics-Environment-Data_AE-Segments_MATTEL_2023_BB_V4_EXPOSED_1_-_-20231206105406" ) THEN "groupe_exposé"
WHEN segment_name in ("ABI_TK_Acheteurs_Triple_Karmelite_12M_control",
"ABI_TK_Acheteurs_bieres_specialite_12M_control",
"ABI_TK_acheteurs_lager_12M_control"
) THEN
"control_group"
ELSE "other"
END AS segment,
user_id AS ppid,
FROM
lranalytics-eu-665361.crf_artefact_fr_wh.customer_profiles_segments tablesample system (10 percent)
WHERE user_id IS NOT NULL
ORDER BY 1,2
)
select * from customer_segment
