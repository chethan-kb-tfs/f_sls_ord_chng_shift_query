-- Databricks notebook source
/*********************************************************************************
Artefact Name :- f_sls_ord_chng for all the led_syspro_singapore sources
Description :-
----------------------------------------------------------------------------------
Change Log
Version :      Date :         Description                       Changed By
----------------------------------------------------------------------------------
0.0        21/September/2026     Initial Query                  Amit Prakash
0.1        19/October/2026       Updated Query                  Amit Prakash
0.1        30/October/2026       Updated Query 2                Amit Prakash
**********************************************************************************/
SELECT * FROM (
SELECT
  -- ---------------------------------------------------------------- PK
  CONCAT(
    COALESCE((CAST(src.sls_ord_key AS STRING)), '?'),                                    '|',
    COALESCE((CAST(TRY_CAST(COALESCE(src.ord_dt_key, -1) AS DECIMAL(38,0)) AS STRING)), '?'), '|',
    COALESCE((COALESCE(co.co_cd, 'Q')), '?'),                                            '|',
    COALESCE((CAST(src.ord_qty AS STRING)), '?'),                                        '|',
    COALESCE((CAST(src.net_val_lcur_amt AS STRING)), '?'),                               '|',
    CASE WHEN lk.lkup_val_01 IS NOT NULL
           OR COALESCE(src.src_sys_del_flg, 'N') = 'Y' THEN 'Y' ELSE 'N' END,                '|',
    COALESCE(CAST(src.credit_exch_rt AS STRING), '?')
  )                                                                     AS sls_ord_chng_key,
  -- ---------------------------------------------------------------- business columns
  TRY_CAST(COALESCE(src.ord_dt_key, -1)               AS DECIMAL(38,0)) AS txn_dt_key,
  src.sls_ord_key,
  src.src_sys_cd,
  src.sls_ord_nbr,
  src.sls_ord_line_nbr,
  TRY_CAST(COALESCE(src.ord_dt_key, -1)               AS DECIMAL(38,0)) AS ord_dt_key,
  TRY_CAST(COALESCE(dt.fscl_yr_prd_nbr, -1)           AS DECIMAL(38,0)) AS sls_yr_prd_nbr,
  TRY_CAST(COALESCE(dt.fscl_yr_nbr, -1)               AS DECIMAL(38,0)) AS sls_yr_nbr,
  COALESCE(co.co_cd, 'Q')                                               AS co_cd,
  COALESCE(CAST(src.co_key AS STRING), '-1')                               AS co_key,
  COALESCE(CAST(src.prod_key AS STRING), '-1')                             AS prod_key,
  COALESCE(CAST(src.derived_prod_key AS STRING), '-1')                     AS derived_prod_key,
  COALESCE(CAST(src.bill_to_cust_key AS STRING), '-1')                     AS bill_to_cust_key,
  COALESCE(CAST(src.ship_to_cust_key AS STRING), '-1')                     AS ship_to_cust_key,
  COALESCE(CAST(src.sold_to_cust_key AS STRING), '-1')                     AS sold_to_cust_key,
  COALESCE(CAST(src.ord_hdr_type_stat_key AS STRING), '-1')                AS ord_hdr_type_stat_key,
  CASE WHEN lk.lkup_val_01 IS NOT NULL
         OR COALESCE(src.src_sys_del_flg, 'N') = 'Y' THEN 'Y' ELSE 'N' END AS is_cancel_flg,
  src.ord_qty,
  src.net_val_lcur_amt                                                  AS net_sls_lcur_amt,
  CAST(src.credit_exch_rt AS STRING)                                    AS credit_exch_rt,
  COALESCE(CAST(src.co_usd_curncy_mth_rt_key AS STRING), '-1')           AS co_usd_curncy_mth_rt_key,
  COALESCE(CAST(src.revnu_div AS STRING), '-1')                          AS revnu_div_cd,
  COALESCE(CAST(src.revnu_rept_key AS STRING), '-1')                     AS revnu_rept_key,

  -- ---------------------------------------------------------------- legacy audit (ETL_PROCESS_ID removed)
  CAST(NULL AS DECIMAL(38,0))                                           AS src_crt_by,
  src.src_crt_ts                                                        AS src_crt_ts,
  CAST(NULL AS DECIMAL(38,0))                                           AS src_updt_by,
  src.src_updt_ts                                                       AS src_updt_ts,
  CAST(COALESCE(src.src_updt_ts, current_timestamp()) AS DATE)          AS src_sys_updt_ts,
  
  -- ---------------------------------------------------------------- Databricks audit
  current_timestamp()                                                   AS rec_crt_ts,
  current_timestamp()                                                   AS rec_updt_ts

FROM f_sls_ord src

-- Company code
LEFT JOIN (
  SELECT co_key, co_cd
  FROM d_company
  QUALIFY ROW_NUMBER() OVER (PARTITION BY co_key ORDER BY co_cd ASC) = 1
) co
  ON co.co_key = src.co_key

-- Order header overall status (SYSPRO / AMPK / AA_OMS_US sources)
LEFT JOIN (
  SELECT ord_hdr_type_stat_key, ord_overall_stat_cd
  FROM d_sls_ord_hdr_type_stat
  WHERE LOWER(TRIM(src_sys_cd)) IN ('lcd_syspro_auburn', 'lcd_syspro_miami', 'lcd_syspro_rockwood',
                                    'led_syspro_singapore', 'ampk', 'aa_oms_us')
  QUALIFY ROW_NUMBER() OVER (PARTITION BY ord_hdr_type_stat_key ORDER BY ord_overall_stat_cd ASC) = 1
) hdr
  ON hdr.ord_hdr_type_stat_key = src.ord_hdr_type_stat_key

-- Order line reject reason (GBL / LSB / ROC sources)
LEFT JOIN (
  SELECT sls_ord_block_band_key, ord_line_reject_rsn_cd
  FROM d_sls_ord_block_band
  WHERE LOWER(TRIM(src_sys_cd)) IN ('gbl', 'lsb', 'roc')
  QUALIFY ROW_NUMBER() OVER (PARTITION BY sls_ord_block_band_key ORDER BY ord_line_reject_rsn_cd ASC) = 1
) blk
  ON blk.sls_ord_block_band_key = src.sls_ord_block_band_key

-- Order line status (EDW_E1 / AA_* / E1 / JDE sources)
LEFT JOIN (
  SELECT ord_line_type_stat_key, current_ord_stat_cd
  FROM d_sls_ord_line_type_stat
  QUALIFY ROW_NUMBER() OVER (PARTITION BY ord_line_type_stat_key ORDER BY current_ord_stat_cd ASC) = 1
) lin
  ON lin.ord_line_type_stat_key = src.ord_line_type_stat_key

-- Cancelled-status lookup (same source-system groups as the incremental load)
LEFT JOIN (
  SELECT lkup_key_01_norm, lkup_key_02, lkup_val_01
  FROM (
    SELECT LOWER(TRIM(lkup_key_01)) AS lkup_key_01_norm, lkup_key_02, lkup_val_01
    FROM edp_lkup
    WHERE lkup_typ_nm = 'ORD_CHNG_OVERALL_STAT_CD_LKUP'
  ) lk_src
  QUALIFY ROW_NUMBER() OVER (PARTITION BY lkup_key_01_norm, lkup_key_02
                             ORDER BY lkup_val_01 ASC) = 1
) lk
  ON  lk.lkup_key_01_norm = LOWER(TRIM(src.src_sys_cd))
  AND lk.lkup_key_02 = CASE
        WHEN LOWER(TRIM(src.src_sys_cd)) IN ('lcd_syspro_auburn', 'lcd_syspro_miami', 'lcd_syspro_rockwood',
                                             'led_syspro_singapore', 'ampk', 'aa_oms_us')
          THEN hdr.ord_overall_stat_cd
        WHEN LOWER(TRIM(src.src_sys_cd)) IN ('gbl', 'lsb', 'roc')
          THEN blk.ord_line_reject_rsn_cd
        WHEN LOWER(TRIM(src.src_sys_cd)) IN ('edw_e1', 'aa_jde_de', 'aa_jde_uk', 'aa_e1_cn', 'aa_e1_kr',
                                             'e1_china', 'e1_korea', 'jde_kan', 'jde_hey')
          THEN lin.current_ord_stat_cd
      END

-- Fiscal year / period
LEFT JOIN (
  SELECT dt_key, fscl_yr_nbr, fscl_yr_prd_nbr
  FROM d_date
  QUALIFY ROW_NUMBER() OVER (PARTITION BY dt_key ORDER BY fscl_yr_nbr ASC) = 1
) dt
  ON dt.dt_key = src.ord_dt_key

WHERE LOWER(TRIM(src.src_sys_cd)) IN ('euibs','ddw','aa_e1_kr','gbl','led_baan',
        'iscala_fin','iscala_rus','lsb','roc','lcd_infor_roskilde','lcd_syspro_rockwood',
        'lcd_syspro_miami','lcd_syspro_auburn','lcd_syspro_ashford','oxaion','ampk',
        'prms_rfd','lcd_infor_newport','led_syspro_singapore','e1latam','edw_abi',
        'edw_affy','edw_ar','edw_bid','edw_bpd','edw_br','edw_cl','edw_e1','edw_e1latam',
        'edw_gl','edw_md','edw_na','edw_sh','edw_frt','edw_gla','edw_gto','edw_rst',
        'edw_sto','lpd_adj','euasw','aa_jde_uk','aa_jde_de','aa_e1_cn','aa_oms_us',
        'macola','e1_china', 'e1_korea', 'jde_kan', 'jde_hey')
  AND (TRY_CAST(src.ord_dt_key AS DOUBLE) >= 19700101 OR TRY_CAST(src.ord_dt_key AS DOUBLE) IS NULL)
  AND (src.ord_qty > 0 OR src.net_val_lcur_amt > 0)
  AND src.revnu_rept_key IS NOT NULL
  AND COALESCE(TRY_CAST(TRIM(src.revnu_rept_key) AS DOUBLE), 1) NOT IN (0, -1, -2)   -- string key: NULL excluded, '0'/'-1'/'-2' excluded
)
WHERE LOWER(TRIM(src_sys_cd)) = 'led_syspro_singapore'