-- Databricks notebook source
/*********************************************************************************
Artefact Name :- f_sls_ord_chng for all the led_syspro_singapore sources
Description :-
----------------------------------------------------------------------------------
Change Log
Version :      Date :         Description                       Changed By
----------------------------------------------------------------------------------
0.0        21/September/2026     Initial Query                  Amit Prakash
0.1        19/October/2026       AA_E1_CN/AA_E1_KR/AA_JDE_DE/AA_JDE_UK mapped to E1_CHINA/E1_KOREA/JDE_KAN/JDE_HEY   Amit Prakash
0.1        30/October/2026       NEW txn date fallback uses rec_crt_ts; credit rate compared as DECIMAL   Amit Prakash
**********************************************************************************/

SELECT * FROM (
SELECT
  -- ---------------------------------------------------------------- PK
  CONCAT(
    COALESCE((CAST(b.sls_ord_key AS STRING)), '?'),                                  '|',
    COALESCE((CAST(TRY_CAST(COALESCE(b.txn_dt_key_raw, -1) AS DECIMAL(38,0)) AS STRING)), '?'), '|',
    COALESCE((b.co_cd), '?'),                                                        '|',
    COALESCE((CAST(b.ord_qty AS STRING)), '?'),                                      '|',
    COALESCE((CAST(b.net_sls_lcur_amt AS STRING)), '?'),                             '|',
    COALESCE(b.is_cancel_flg, '?'),                                                    '|',
    COALESCE(CAST(b.credit_exch_rt AS STRING), '?')
  )                                                                     AS sls_ord_chng_key,

  -- ---------------------------------------------------------------- business columns
  TRY_CAST(COALESCE(b.txn_dt_key_raw, -1) AS DECIMAL(38,0))             AS txn_dt_key,
  b.sls_ord_key,
  b.src_sys_cd,
  b.sls_ord_nbr,
  b.sls_ord_line_nbr,
  b.ord_dt_key,
  CAST(b.sls_yr_prd_nbr AS STRING)                                     AS sls_yr_prd_nbr,   -- table: STRING
  CAST(b.sls_yr_nbr     AS STRING)                                     AS sls_yr_nbr,       -- table: STRING
  b.co_cd,
  b.co_key,
  b.prod_key,
  b.derived_prod_key,
  b.bill_to_cust_key,
  b.ship_to_cust_key,
  b.sold_to_cust_key,
  CAST(b.ord_hdr_type_stat_key AS STRING)                              AS ord_hdr_type_stat_key,
  b.is_cancel_flg,
  b.ord_qty,
  b.net_sls_lcur_amt,
  b.credit_exch_rt,
  CAST(
    CASE
      WHEN b.sys_cd = 'lpd_adj'                                 THEN COALESCE(b.lpd_adj_rt_key, '-1')
      WHEN b.co_curncy_cd IS NULL OR b.txn_dt_key_raw IS NULL   THEN '0'
      ELSE COALESCE(CAST(cur.curncy_mth_rt_key AS STRING), '-1')
    END AS STRING)                                                      AS co_usd_curncy_mth_rt_key,
  b.revnu_div_cd,
  b.revnu_rept_key,

  -- ---------------------------------------------------------------- legacy audit (ETL_PROCESS_ID removed)
  CAST(NULL AS STRING)                                                 AS src_crt_by,
  b.src_crt_ts                                                          AS src_crt_ts,
  CAST(NULL AS STRING)                                                 AS src_updt_by,
  b.src_updt_ts                                                         AS src_updt_ts,
  CAST(b.src_sys_updt_ts AS TIMESTAMP)                                 AS src_sys_updt_ts,

  -- ---------------------------------------------------------------- Databricks audit
  CASE WHEN b.rec_typ = 'CHG_NEG' THEN current_timestamp() - INTERVAL 1 MICROSECOND
       ELSE current_timestamp() END                                     AS rec_crt_ts,
  CASE WHEN b.rec_typ = 'CHG_NEG' THEN current_timestamp() - INTERVAL 1 MICROSECOND
       ELSE current_timestamp() END                                     AS rec_updt_ts

FROM (
  -- ===========================================================================
  -- b : source rows + lookups, fanned out into router branches
  -- ===========================================================================
  SELECT
    r.rec_typ,
    LOWER(TRIM(s.src_sys_cd))                                           AS sys_cd,

    -- transaction date key before the -1 default (used for currency lookup)
    CASE r.rec_typ
      WHEN 'CANCEL' THEN
        CASE
          WHEN LOWER(TRIM(s.src_sys_cd)) IN ('aa_e1_kr', 'aa_jde_uk', 'aa_e1_cn', 'aa_jde_de',
                                             'e1_china', 'e1_korea', 'jde_kan', 'jde_hey')
           AND DATEDIFF(s.rec_crt_ts, dord.day_dt) > 5 
           AND CASE WHEN s.cancel_dt_key IS NULL OR s.cancel_dt_key IN (0, -1, -2)
                    THEN current_timestamp() ELSE dcncl.day_dt END >  s.rec_crt_ts
            THEN s.cancel_dt_key
          WHEN LOWER(TRIM(s.src_sys_cd)) IN ('aa_e1_kr', 'aa_jde_uk', 'aa_e1_cn', 'aa_jde_de',
                                             'e1_china', 'e1_korea', 'jde_kan', 'jde_hey')
           AND DATEDIFF(s.rec_crt_ts, dord.day_dt) > 5
           AND CASE WHEN s.cancel_dt_key IS NULL OR s.cancel_dt_key IN (0, -1, -2)
                    THEN current_timestamp() ELSE dcncl.day_dt END <= s.rec_crt_ts
            THEN CAST(date_format(date_add(s.rec_crt_ts, -1), 'yyyyMMdd') AS INT)
          WHEN s.cancel_dt_key IS NULL OR s.cancel_dt_key IN (0, -1, -2)
            THEN CAST(date_format(current_timestamp(), 'yyyyMMdd') AS INT)
          ELSE s.cancel_dt_key
        END
      WHEN 'NEW' THEN
        CASE
          WHEN (LOWER(TRIM(s.src_sys_cd)) = 'roc' AND SUBSTR(s.sls_ord_nbr, 1, 4) = '1600')
            OR LOWER(TRIM(s.src_sys_cd)) IN ('edw_frt', 'edw_gl', 'edw_gla')
            THEN s.ord_dt_key
          WHEN LOWER(TRIM(s.src_sys_cd)) IN ('aa_e1_kr', 'aa_jde_uk', 'aa_e1_cn', 'aa_jde_de', 'euasw',
                                             'e1_china', 'e1_korea', 'jde_kan', 'jde_hey')
           AND DATEDIFF(s.rec_crt_ts, dord.day_dt) > 5
            THEN CAST(date_format(date_add(s.rec_crt_ts, -1), 'yyyyMMdd') AS INT)
          WHEN dord.fscl_yr_prd_nbr < TRY_CAST(dcrt.fscl_yr_prd_nbr AS DECIMAL(38,0))
            THEN COALESCE(CAST(date_format(s.src_crt_ts,  'yyyyMMdd') AS INT),
                          CAST(date_format(s.rec_crt_ts,  'yyyyMMdd') AS INT))   -- was rec_updt_ts; CDW uses CRT_PROC_TS (create time)
          ELSE s.ord_dt_key
        END
      ELSE CAST(date_format(current_timestamp(), 'yyyyMMdd') AS INT)      -- CHG_NEG / CHG_POS
    END                                                                 AS txn_dt_key_raw,

    COALESCE(CAST(s.sls_ord_key AS STRING), '-1')                       AS sls_ord_key,
    -- EDP source codes: old AA_* codes renamed to the new EDP names (output column only;
    -- all filters/lookups below still use the raw s.src_sys_cd and already list both names)
    CASE LOWER(TRIM(s.src_sys_cd))
      WHEN 'aa_e1_cn'  THEN 'e1_china'
      WHEN 'aa_e1_kr'  THEN 'e1_korea'
      WHEN 'aa_jde_de' THEN 'jde_kan'
      WHEN 'aa_jde_uk' THEN 'jde_hey'
      ELSE s.src_sys_cd
    END                                                                 AS src_sys_cd,
    s.sls_ord_nbr,
    s.sls_ord_line_nbr,
    TRY_CAST(COALESCE(s.ord_dt_key, -1)             AS DECIMAL(38,0))   AS ord_dt_key,
    CASE WHEN r.rec_typ = 'CHG_POS' THEN TRY_CAST(0 AS DECIMAL(38,0))
         ELSE TRY_CAST(COALESCE(dord.fscl_yr_prd_nbr, -1) AS DECIMAL(38,0))
    END                                                                 AS sls_yr_prd_nbr,
    TRY_CAST(COALESCE(dord.fscl_yr_nbr, -1)         AS DECIMAL(38,0))   AS sls_yr_nbr,
    COALESCE(co.co_cd, 'Q')                                            AS co_cd,          -- from d_company
    co.co_curncy_cd,                                                                      -- from d_company
    COALESCE(CAST(s.co_key AS STRING), '-1')                               AS co_key,
    COALESCE(CAST(s.prod_key AS STRING), '-1')                             AS prod_key,
    COALESCE(CAST(s.derived_prod_key AS STRING), '-1')                     AS derived_prod_key,
    COALESCE(CAST(s.bill_to_cust_key AS STRING), '-1')                     AS bill_to_cust_key,
    COALESCE(CAST(s.ship_to_cust_key AS STRING), '-1')                     AS ship_to_cust_key,
    COALESCE(CAST(s.sold_to_cust_key AS STRING), '-1')                     AS sold_to_cust_key,
    COALESCE(CAST(s.ord_hdr_type_stat_key AS STRING), '-1')                AS ord_hdr_type_stat_key,

    CASE WHEN r.rec_typ = 'CANCEL' THEN 'Y' ELSE 'N' END                AS is_cancel_flg,

    CASE r.rec_typ
      WHEN 'CANCEL'  THEN CAST(-1 * prev.ord_qty AS DOUBLE)
      WHEN 'CHG_NEG' THEN COALESCE(CAST(-1 * prev.sum_ord_qty AS DOUBLE), 0D)
      WHEN 'CHG_POS' THEN COALESCE(CAST(s.ord_qty AS DOUBLE), 0D)
      ELSE CAST(s.ord_qty AS DOUBLE)
    END                                                                 AS ord_qty,
    
    CASE r.rec_typ
      WHEN 'CANCEL'  THEN CAST(-1 * prev.net_sls_lcur_amt AS DOUBLE)
      WHEN 'CHG_NEG' THEN COALESCE(CAST(-1 * prev.sum_net_sls_lcur_amt AS DOUBLE), 0D)
      WHEN 'CHG_POS' THEN COALESCE(CAST(s.net_val_lcur_amt AS DOUBLE), 0D)
      ELSE CAST(s.net_val_lcur_amt AS DOUBLE)
    END                                                                 AS net_sls_lcur_amt,
    
    CASE r.rec_typ
      WHEN 'CHG_NEG' THEN COALESCE(CAST(prev.credit_exch_rt AS STRING), '0')   -- prev already STRING
      WHEN 'CHG_POS' THEN COALESCE(CAST(s.credit_exch_rt   AS STRING), '0')
      ELSE CAST(s.credit_exch_rt AS STRING)
    END                                                                 AS credit_exch_rt,

    CASE WHEN r.rec_typ IN ('CHG_NEG', 'CHG_POS')
         THEN COALESCE(s.co_usd_curncy_mth_rt_key, '0')
         ELSE s.co_usd_curncy_mth_rt_key
    END                                                                 AS lpd_adj_rt_key,

	COALESCE(CAST(s.revnu_div AS STRING), '-1')                         AS revnu_div_cd,
	COALESCE(CAST(s.revnu_rept_key AS STRING), '-1')                     AS revnu_rept_key,
    CAST(COALESCE(s.src_updt_ts, current_timestamp()) AS TIMESTAMP)     AS src_sys_updt_ts,
	  s.src_crt_ts,
	  s.src_updt_ts,
	  s.rec_crt_ts,
	  s.rec_updt_ts

  FROM f_sls_ord s

  -- Company code / currency
  LEFT JOIN (
    SELECT co_key, co_cd, co_curncy_cd
    FROM d_company
    QUALIFY ROW_NUMBER() OVER (PARTITION BY co_key ORDER BY co_cd ASC) = 1
  ) co
    ON co.co_key = s.co_key

  -- Order header type / overall status
  LEFT JOIN (
    SELECT ord_hdr_type_stat_key, ord_type_cd, ord_overall_stat_cd
    FROM d_sls_ord_hdr_type_stat
    QUALIFY ROW_NUMBER() OVER (PARTITION BY ord_hdr_type_stat_key ORDER BY ord_type_cd ASC) = 1
  ) hdr
    ON hdr.ord_hdr_type_stat_key = s.ord_hdr_type_stat_key

  -- Order line reject reason
  LEFT JOIN (
    SELECT sls_ord_block_band_key, ord_line_reject_rsn_cd
    FROM d_sls_ord_block_band
    QUALIFY ROW_NUMBER() OVER (PARTITION BY sls_ord_block_band_key ORDER BY ord_line_reject_rsn_cd ASC) = 1
  ) blk
    ON blk.sls_ord_block_band_key = s.sls_ord_block_band_key

  -- Order line status
  LEFT JOIN (
    SELECT ord_line_type_stat_key, current_ord_stat_cd
    FROM d_sls_ord_line_type_stat
    QUALIFY ROW_NUMBER() OVER (PARTITION BY ord_line_type_stat_key ORDER BY current_ord_stat_cd ASC) = 1
  ) lin
    ON lin.ord_line_type_stat_key = s.ord_line_type_stat_key

  -- Latest existing change row per order + running totals (for reversal rows)
  LEFT JOIN (
    SELECT
	  sls_ord_chng_key,
      sls_ord_key,
      ord_qty,
      net_sls_lcur_amt,
      is_cancel_flg ,
      credit_exch_rt,
      SUM(ord_qty)          OVER (PARTITION BY sls_ord_key) AS sum_ord_qty,
      SUM(net_sls_lcur_amt) OVER (PARTITION BY sls_ord_key) AS sum_net_sls_lcur_amt
    FROM f_sls_ord_chng
    QUALIFY ROW_NUMBER() OVER (PARTITION BY sls_ord_key
                               ORDER BY rec_crt_ts DESC, sls_ord_chng_key DESC) = 1
  ) prev
    ON prev.sls_ord_key = s.sls_ord_key

  -- Cancelled / rejected status lookup
  LEFT JOIN (
    SELECT lkup_key_01_norm, lkup_key_02, lkup_val_01
    FROM (
      SELECT LOWER(TRIM(lkup_key_01)) AS lkup_key_01_norm, lkup_key_02, lkup_val_01
      FROM edp_lkup
      WHERE lkup_typ_nm = 'ORD_CHNG_OVERALL_STAT_CD_LKUP'
    )
    QUALIFY ROW_NUMBER() OVER (PARTITION BY lkup_key_01_norm, lkup_key_02
                               ORDER BY lkup_val_01 ASC) = 1
  ) lk
    ON  lk.lkup_key_01_norm = LOWER(TRIM(s.src_sys_cd))
    AND lk.lkup_key_02 = CASE
          WHEN LOWER(TRIM(s.src_sys_cd)) IN ('lcd_syspro_auburn', 'lcd_syspro_miami', 'lcd_syspro_rockwood',
                                             'led_syspro_singapore', 'ampk', 'aa_oms_us')
            THEN hdr.ord_overall_stat_cd
          WHEN LOWER(TRIM(s.src_sys_cd)) IN ('gbl', 'lsb', 'roc')
            THEN blk.ord_line_reject_rsn_cd
          WHEN LOWER(TRIM(s.src_sys_cd)) IN ('edw_e1', 'aa_jde_de', 'aa_jde_uk', 'aa_e1_cn', 'aa_e1_kr',
                                             'e1_china', 'e1_korea', 'jde_kan', 'jde_hey')
            THEN lin.current_ord_stat_cd
        END

  -- Order date: fiscal year/period (first by fscl_yr_nbr) and day_dt (first by day_dt)
  LEFT JOIN (
    SELECT
      dt_key,
      fscl_yr_nbr,
      fscl_yr_prd_nbr,
      FIRST_VALUE(day_dt) OVER (PARTITION BY dt_key ORDER BY day_dt ASC) AS day_dt
    FROM d_date
    QUALIFY ROW_NUMBER() OVER (PARTITION BY dt_key ORDER BY fscl_yr_nbr ASC) = 1
  ) dord
    ON dord.dt_key = s.ord_dt_key

  -- Cancel date
  LEFT JOIN (
    SELECT dt_key, day_dt
    FROM d_date
    QUALIFY ROW_NUMBER() OVER (PARTITION BY dt_key ORDER BY day_dt ASC) = 1
  ) dcncl
    ON dcncl.dt_key = s.cancel_dt_key

  -- Source create date: fiscal period
  LEFT JOIN (
    SELECT dt_key, fscl_yr_prd_nbr
    FROM d_date
    QUALIFY ROW_NUMBER() OVER (PARTITION BY dt_key ORDER BY fscl_yr_prd_nbr ASC) = 1
  ) dcrt
    ON dcrt.dt_key = CAST(date_format(s.src_crt_ts, 'yyyyMMdd') AS INT)

  -- Router fan-out (placed after lookups)
  CROSS JOIN (VALUES ('CANCEL'), ('CHG_NEG'), ('CHG_POS'), ('NEW')) AS r(rec_typ)

  WHERE
    -- ---------------------------------------------- source filter ($$FILTER)
        LOWER(TRIM(s.src_sys_cd)) IN ('euibs','ddw','aa_e1_kr','gbl','led_baan',
          'iscala_fin','iscala_rus','lsb','roc','lcd_infor_roskilde','lcd_syspro_rockwood',
          'lcd_syspro_miami','lcd_syspro_auburn','lcd_syspro_ashford','oxaion','ampk',
          'prms_rfd','lcd_infor_newport','led_syspro_singapore','e1latam','edw_abi',
          'edw_affy','edw_ar','edw_bid','edw_bpd','edw_br','edw_cl','edw_e1','edw_e1latam',
          'edw_gl','edw_md','edw_na','edw_sh','edw_frt','edw_gla','edw_gto','edw_rst',
          'edw_sto','lpd_adj','euasw','aa_jde_uk','aa_jde_de','aa_e1_cn','aa_oms_us',
          'macola','e1_china', 'e1_korea', 'jde_kan', 'jde_hey')
    AND s.revnu_rept_key IS NOT NULL
    AND COALESCE(TRY_CAST(TRIM(s.revnu_rept_key) AS DOUBLE), 1) NOT IN (0, -1, -2)   -- string key
    AND s.rec_updt_ts >= current_timestamp() - INTERVAL 1 DAY                          -- SYSDATE-1
    AND s.ord_dt_key   >= CAST(date_format(date_sub(current_date(), 730), 'yyyyMMdd') AS INT)

    -- ---------------------------------------------- router groups
    AND (
          -- NEW orders
          (r.rec_typ = 'NEW' AND prev.sls_ord_key IS NULL)

          -- CANCELLED / REJECTED orders
       OR (r.rec_typ = 'CANCEL'
           AND prev.sls_ord_key IS NOT NULL
           AND (lk.lkup_val_01 = 'Y' OR s.src_sys_del_flg = 'Y')
           AND prev.ord_qty >= 0
           AND prev.is_cancel_flg <> 'Y'
           AND (   prev.net_sls_lcur_amt >= 0
                OR (hdr.ord_type_cd = 'G2' AND -1 * prev.net_sls_lcur_amt >= 0)))

          -- CHANGED orders (reversal + new values)
       OR (r.rec_typ IN ('CHG_NEG', 'CHG_POS')
           AND prev.sls_ord_key IS NOT NULL
           AND (   prev.ord_qty          <> s.ord_qty
                OR prev.net_sls_lcur_amt <> s.net_val_lcur_amt
                OR TRY_CAST(s.credit_exch_rt AS DECIMAL(38,6)) <> TRY_CAST(prev.credit_exch_rt AS DECIMAL(38,6)))   -- numeric compare: '1' = '1.000000'
           AND (lk.lkup_val_01 = 'N'     OR lk.lkup_val_01 IS NULL)
           AND (s.src_sys_del_flg = 'N'  OR s.src_sys_del_flg IS NULL))
        )
) b

-- Transaction date: fiscal year (drives the USD monthly rate lookup)
LEFT JOIN (
  SELECT dt_key, fscl_yr_nbr, fscl_yr_prd_nbr
  FROM d_date
  QUALIFY ROW_NUMBER() OVER (PARTITION BY dt_key ORDER BY fscl_yr_prd_nbr ASC) = 1
) dtxn
  ON dtxn.dt_key = b.txn_dt_key_raw

-- Company currency -> USD monthly rate
LEFT JOIN (
  SELECT yr_mth_nbr, from_curncy_cd, curncy_mth_rt_key
  FROM d_curncy_mth_rt
  WHERE to_curncy_cd = 'USD'
  QUALIFY ROW_NUMBER() OVER (PARTITION BY yr_mth_nbr, from_curncy_cd, to_curncy_cd
                             ORDER BY curncy_mth_rt_key ASC) = 1
) cur
  ON  cur.yr_mth_nbr     = dtxn.fscl_yr_prd_nbr   --dtxn.fscl_yr_nbr
  AND cur.from_curncy_cd = b.co_curncy_cd
)
WHERE LOWER(TRIM(src_sys_cd)) = 'led_syspro_singapore'