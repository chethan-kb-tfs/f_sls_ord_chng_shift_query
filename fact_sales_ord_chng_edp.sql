SELECT
  lift.`Sales_Order_Change_Key`                              AS `Sales_Order_Change_Key`,
  lift.`Transaction_Relative_Quarter_Number`                 AS `Transaction_Relative_Quarter_Number`,
  lift.`Transaction_Date__YYYYMMDD_`                         AS `Transaction_Date__YYYYMMDD_`,
  lift.`Source_Systems_Code`                                 AS `Source System Code`,
  lift.`Sales_Order_Number`                                  AS `Sales Order Number`,
  lift.`Sales_Order_Line_Number`                             AS `Sales Order Line Number`,
  lift.`Order_Qty`                                           AS `Order Qty`,
  lift.`Net_Order_Local_Currency_Amount`                     AS `Net Order Local Currency Amount`,
  lift.`Net_Order_Company_Amount`                            AS `Net Order Company Amount`,
  lift.`Net_Order_Company_Plan_Amount__USD_`                 AS `Net Order Company Plan Amount (USD)`,
  lift.`Net_Order_Company_MAR_Amount__USD_`                  AS `Net Order Company MAR Amount (USD)`,
  lift.`Net_Order_Prior_Year_MAR_Amount__USD_`               AS `Net Order Prior Year MAR Amount (USD)`,
  lift.`Net_Sales_Company_MER_Amount__Incl_Charges__USD_`    AS `Net Sales Company MER Amount Incl Charges (USD)`,
  lift.`Net_Sales_Company_MER_Amount__Incl_Charges__EUR_`    AS `Net Sales Company MER Amount Incl Charges (EUR)`,
  lift.`Net_Sales_Company_MER_Amount__Incl_Charges__CAD_`    AS `Net Sales Company MER Amount Incl Charges (CAD)`,
  lift.`Net_Sales_Company_MER_Amount__Incl_Charges__GBP_`    AS `Net Sales Company MER Amount Incl Charges (GBP)`,
  lift.`Credit_Exchange_Rate`                                AS `Credit Exchange Rate`,
  lift.`Sales_Order_Key`                                     AS `Sales_Order_Key`,
  lift.`Regional_Filter1`                                    AS `Region`,
  lift.`Gold_Product_Hierarchy_Division`                     AS `Gold_Product_Hierarchy_Division`,
  lift.`CRT_PROC_ID`                                         AS `CRT_PROC_ID`,
  lift.`CRT_TS`                                              AS `CRT_TS`,
  lift.`UPDT_PROC_ID`                                        AS `UPDT_PROC_ID`,
  lift.`UPDT_TS`                                             AS `UPDT_TS`,
  lift.`SRC_SYS_UPDT_TS`                                     AS `SRC_SYS_UPDT_TS`
FROM (
  SELECT * FROM (
    SELECT
      `SO_Change`.`Sales_Order_Change_Key` AS `Sales_Order_Change_Key`,
      `SO_Change`.`c2` AS `Transaction_Relative_Quarter_Number`,
      `SO_Change`.`Transaction_Date__YYYYMMDD_` AS `Transaction_Date__YYYYMMDD_`,
      `SO_Change`.`Source_Systems_Code` AS `Source_Systems_Code`,
      `SO_Change`.`Sales_Order_Number` AS `Sales_Order_Number`,
      `SO_Change`.`Sales_Order_Line_Number` AS `Sales_Order_Line_Number`,
      SUM(`SO_Change`.`Order_Qty`) AS `Order_Qty`,
      SUM(`SO_Change`.`c8`) AS `Net_Order_Local_Currency_Amount`,
      SUM(`SO_Change`.`Net_Order_Company_Amount`) AS `Net_Order_Company_Amount`,
      SUM(`SO_Change`.`c10`) AS `Net_Order_Company_Plan_Amount__USD_`,
      SUM(`SO_Change`.`c11`) AS `Net_Order_Company_MAR_Amount__USD_`,
      SUM(`SO_Change`.`c12`) AS `Net_Order_Prior_Year_MAR_Amount__USD_`,
      SUM(`SO_Change`.`c13`) AS `Net_Sales_Company_MER_Amount__Incl_Charges__USD_`,
      SUM(`SO_Change`.`c14`) AS `Net_Sales_Company_MER_Amount__Incl_Charges__EUR_`,
      SUM(`SO_Change`.`c15`) AS `Net_Sales_Company_MER_Amount__Incl_Charges__CAD_`,
      SUM(`SO_Change`.`c16`) AS `Net_Sales_Company_MER_Amount__Incl_Charges__GBP_`,
      SUM(`SO_Change`.`Credit_Exchange_Rate`) AS `Credit_Exchange_Rate`,
      `SO_Change`.`Sales_Order_Key` AS `Sales_Order_Key`,
      `SO_Change`.`Regional_Filter1` AS `Regional_Filter1`,
      `SO_Change`.`c20` AS `Gold_Product_Hierarchy_Division`,
      CAST(NULL AS DECIMAL(22,0)) AS `CRT_PROC_ID`,   /* column does not exist in EDP */
      `f_sls_ord_chng`.`CRT_TS` AS `CRT_TS`,
      CAST(NULL AS DECIMAL(22,0)) AS `UPDT_PROC_ID`,   /* column does not exist in EDP */
      `f_sls_ord_chng`.`UPDT_TS` AS `UPDT_TS`,
      `f_sls_ord_chng`.`SRC_SYS_UPDT_TS` AS `SRC_SYS_UPDT_TS`,  
      `SO_Change`.`HSKU` AS `HSKU`,
      MAX(`SO_Change`.`INCRMNTL_UPDT_TS`) AS `incrmntl_updt_ts` /* removed create and update timestamp */
    FROM (
      SELECT
        `T1`.`Sales_Order_Change_Key` AS `Sales_Order_Change_Key`,
        `T2`.`Relative_Quarter_Number` AS `c2`,
        `T1`.`Transaction_Date_Key` AS `Transaction_Date__YYYYMMDD_`,
        `T1`.`Source_Systems_Code` AS `Source_Systems_Code`,
        `T1`.`Sales_Order_Number` AS `Sales_Order_Number`,
        `T1`.`Sales_Order_Line_Number` AS `Sales_Order_Line_Number`,
        SUM(`T1`.`Quantity_Quantity`) AS `Order_Qty`,
        SUM(`T1`.`c19`) AS `c8`,
        SUM(`T1`.`c19` * `T1`.`Credit_Exchange_Rate`) AS `Net_Order_Company_Amount`,
        SUM((
          `T1`.`c19` * `T1`.`Credit_Exchange_Rate`
        ) * `T5`.`Plan_Rate`) AS `c10`,
        SUM((
          `T1`.`c19` * `T1`.`Credit_Exchange_Rate`
        ) * `T5`.`MAR_Rate`) AS `c11`,
        SUM((
          `T1`.`c19` * `T1`.`Credit_Exchange_Rate`
        ) * `T5`.`PY_MAR_Rate`) AS `c12`,
        SUM(
          (
            CASE WHEN (
              `T1`.`Source_Systems_Code` = 'EDW_E1'
            ) THEN 0 ELSE `T1`.`c19` END * `T1`.`Credit_Exchange_Rate`
          ) * `T5`.`MER_Rate`
        ) AS `c13`,
        SUM(
          (
            (
              CASE WHEN (
                `T1`.`Source_Systems_Code` = 'EDW_E1'
              ) THEN 0 ELSE `T1`.`c19` END * `T1`.`Credit_Exchange_Rate`
            ) * `T5`.`Plan_Rate`
          ) / NULLIF(`T6`.`Plan_Rate`, 0)
        ) AS `c14`,
        SUM(
          (
            (
              CASE WHEN (
                `T1`.`Source_Systems_Code` = 'EDW_E1'
              ) THEN 0 ELSE `T1`.`c19` END * `T1`.`Credit_Exchange_Rate`
            ) * `T5`.`Plan_Rate`
          ) / NULLIF(`T7`.`Plan_Rate`, 0)
        ) AS `c15`,
        SUM(
          (
            (
              CASE WHEN (
                `T1`.`Source_Systems_Code` = 'EDW_E1'
              ) THEN 0 ELSE `T1`.`c19` END * `T1`.`Credit_Exchange_Rate`
            ) * `T5`.`Plan_Rate`
          ) / NULLIF(`T8`.`Plan_Rate`, 0)
        ) AS `c16`,
        SUM(`T1`.`Credit_Exchange_Rate`) AS `Credit_Exchange_Rate`,
        `T1`.`Sales_Order_Key` AS `Sales_Order_Key`,
        CASE
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(REGEXP_REPLACE(TRIM(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING)), '\\.0+$', ''), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'E1LATAM',
            'EDW_ABI',
            'EDW_BID',
            'EDW_BPD',
            'EDW_E1',
            'EDW_FRT',
            'EDW_GL',
            'EDW_GLA',
            'EDW_GTO',
            'EDW_RST',
            'EDW_STO',
            'GBL_gbl|0010|PLANT',     --   'GBL_201',
            'GBL_gbl|0011|PLANT',    --    'GBL_202',
            'GBL_gbl|0013|PLANT',    --    'GBL_203',
            'GBL_gbl|0020|PLANT',    --    'GBL_204',
            'GBL_gbl|0021|PLANT',    --    'GBL_205',
            'GBL_gbl|0025|PLANT',    --    'GBL_206',
            'GBL_gbl|0030|PLANT',    --    'GBL_208',
            'GBL_gbl|0040|PLANT',    --    'GBL_209',
            'GBL_gbl|0050|PLANT',    --    'GBL_210',
            'GBL_gbl|0060|PLANT',    --    'GBL_211',
            'GBL_gbl|0070|PLANT',    --    'GBL_212',
            'GBL_gbl|0071|PLANT',    --    'GBL_213',
            'GBL_gbl|0075|PLANT',    --    'GBL_167422',
            'GBL_gbl|0080|PLANT',    --    'GBL_304',
            'GBL_gbl|0081|PLANT',    --    'GBL_305',
            'GBL_gbl|0400|PLANT',    --    'GBL_216',
            'GBL_gbl|0410|PLANT',    --    'GBL_217',
            'GBL_gbl|0700|PLANT',    --    'GBL_219',
            'GBL_gbl|0750|PLANT',    --    'GBL_220',
            'GBL_gbl|0760|PLANT'     --    'GBL_221',
            'GBL_gbl|0800|PLANT',    --    'GBL_307',
            'LCD_MACOLA',
            'LCD_SYSPRO_AUBURN',
            'LCD_SYSPRO_MIAMI',
            'LCD_SYSPRO_ROCKWOOD',
            'LED_BAAN',
            'LPD_ADJ',
            'ROC',
            'AA_OMS_US',
            'DDW'
          )
          THEN 'AMER'
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(REGEXP_REPLACE(TRIM(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING)), '\\.0+$', ''), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'AA_E1_CN',
  		      'E1_CHINA',
            'AMPK',
            'GBL_gbl|2001|PLANT',  -- 'GBL_258',
            'GBL_gbl|2011|PLANT',  -- 'GBL_260',
            'GBL_gbl|2012|PLANT',  -- 'GBL_261',
            'GBL_gbl|2018|PLANT',  -- 'GBL_262',
            'GBL_gbl|2019|PLANT',  -- 'GBL_263',
            'GBL_gbl|2030|PLANT',  -- 'GBL_265',
            'GBL_gbl|2031|PLANT',  -- 'GBL_266',
            'GBL_gbl|2040|PLANT',  -- 'GBL_267',
            'GBL_gbl|2041|PLANT',  -- 'GBL_268',
            'GBL_gbl|2042|PLANT',  -- 'GBL_269',
            'GBL_gbl|2043|PLANT',  -- 'GBL_270',
            'GBL_gbl|2044|PLANT',  -- 'GBL_271',
            'GBL_gbl|2045|PLANT',  -- 'GBL_272',
            'GBL_gbl|2046|PLANT',  -- 'GBL_273',
            'GBL_gbl|2047|PLANT',  -- 'GBL_274',
            'GBL_gbl|2048|PLANT',  -- 'GBL_275',
            'GBL_gbl|2049|PLANT',  -- 'GBL_276',
            'GBL_gbl|2050|PLANT',  -- 'GBL_277',
            'GBL_gbl|2060|PLANT',  -- 'GBL_278',
            'GBL_gbl|2070|PLANT',  -- 'GBL_279',
            'GBL_gbl|2080|PLANT',  -- 'GBL_280',
            'GBL_gbl|2081|PLANT',  -- 'GBL_281',
            'GBL_gbl|2082|PLANT',  -- 'GBL_282',
            'GBL_gbl|2100|PLANT',  -- 'GBL_283',
            'GBL_gbl|2102|PLANT',  -- 'GBL_284',
            'GBL_gbl|2104|PLANT',  -- 'GBL_285',
            'GBL_gbl|2120|PLANT',  -- 'GBL_286',
            'GBL_gbl|2122|PLANT',  -- 'GBL_287',
            'GBL_gbl|2124|PLANT',  -- 'GBL_288',
            'GBL_gbl|2126|PLANT',  -- 'GBL_289',
            'GBL_gbl|2128|PLANT',  -- 'GBL_290',
            'GBL_gbl|2130|PLANT',  -- 'GBL_291',
            'GBL_gbl|2132|PLANT',  -- 'GBL_292',
            'GBL_gbl|2134|PLANT',  -- 'GBL_293',
            'GBL_gbl|2136|PLANT',  -- 'GBL_294',
            'GBL_gbl|2138|PLANT',  -- 'GBL_295',
            'GBL_gbl|2140|PLANT',  -- 'GBL_296',
            'GBL_gbl|2142|PLANT',  -- 'GBL_2420',
            'GBL_gbl|2144|PLANT',  -- 'GBL_2421',
            'GBL_gbl|2146|PLANT',  -- 'GBL_2463',
            'GBL_gbl|2148|PLANT',  -- 'GBL_3121',
            'GBL_gbl|2150|PLANT',  -- 'GBL_37370',
            'GBL_gbl|2151|PLANT',  -- 'GBL_37371',
            'GBL_gbl|2152|PLANT',  -- 'GBL_37372',
            'GBL_gbl|2153|PLANT',  -- 'GBL_37373',
            'GBL_gbl|2154|PLANT',  -- 'GBL_37374',
            'GBL_gbl|2155|PLANT',  -- 'GBL_37375',
            'GBL_gbl|2156|PLANT',  -- 'GBL_37376',
            'GBL_gbl|2157|PLANT',  -- 'GBL_37377',
            'GBL_gbl|2158|PLANT',  -- 'GBL_37378',
            'GBL_gbl|2159|PLANT',  -- 'GBL_37379',
            'GBL_gbl|2160|PLANT',  -- 'GBL_37380',
            'GBL_gbl|2180|PLANT',  -- 'GBL_297',
            'GBL_gbl|2182|PLANT',  -- 'GBL_298',
            'GBL_gbl|2183|PLANT',  -- 'GBL_43618',
            'GBL_gbl|2184|PLANT',  -- 'GBL_299',
            'GBL_gbl|2186|PLANT',  -- 'GBL_300',
            'GBL_gbl|2188|PLANT',  -- 'GBL_3222',
            'GBL_gbl|2191|PLANT',  -- 'GBL_3162',
            'GBL_gbl|2192|PLANT',  -- 'GBL_3163',
            'GBL_gbl|2194|PLANT',  -- 'GBL_37387',
            'GBL_0',
            'LED_SYSPRO_SINGAPORE',
            'AA_E1_KR',
  		      'E1_KOREA',
            'AA_JDE_IN'
          )
          THEN 'APAC'
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(REGEXP_REPLACE(TRIM(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING)), '\\.0+$', ''), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'GBL_gbl|1001|PLANT',  -- 'GBL_223',
            'GBL_gbl|1002|PLANT',  -- 'GBL_224',
            'GBL_gbl|1020|PLANT',  -- 'GBL_225',
            'GBL_gbl|1030|PLANT',  -- 'GBL_226',
            'GBL_gbl|1080|PLANT',  -- 'GBL_162223',
            'GBL_gbl|1100|PLANT',  -- 'GBL_228',
            'GBL_gbl|1110|PLANT',  -- 'GBL_229',
            'GBL_gbl|1120|PLANT',  -- 'GBL_230',
            'GBL_gbl|1150|PLANT',  -- 'GBL_231',
            'GBL_gbl|1151|PLANT',  -- 'GBL_232',
            'GBL_gbl|1152|PLANT',  -- 'GBL_233',
            'GBL_gbl|1200|PLANT',  -- 'GBL_238',
            'GBL_gbl|1210|PLANT',  -- 'GBL_239',
            'GBL_gbl|1212|PLANT',  -- 'GBL_240',
            'GBL_gbl|1213|PLANT',  -- 'GBL_151682',
            'GBL_gbl|1220|PLANT',  -- 'GBL_241',
            'GBL_gbl|1300|PLANT',  -- 'GBL_242',
            'GBL_gbl|1310|PLANT',  -- 'GBL_243',
            'GBL_gbl|1320|PLANT',  -- 'GBL_244',
            'GBL_gbl|1400|PLANT',  -- 'GBL_245',
            'GBL_gbl|1520|PLANT',  -- 'GBL_247',
            'GBL_gbl|1530|PLANT',  -- 'GBL_248',
            'GBL_gbl|1600|PLANT',  -- 'GBL_251',
            'GBL_gbl|1610|PLANT',  -- 'GBL_252',
            'GBL_gbl|1710|PLANT',  -- 'GBL_255',
            'GBL_gbl|1800|PLANT',  -- 'GBL_256',
            'GBL_gbl|1820|PLANT',  -- 'GBL_151049',
            'GBL_gbl|1830|PLANT',  -- 'GBL_151050',
            'GBL_gbl|1900|PLANT',  -- 'GBL_257',
            'GBL_gbl|2091|PLANT',  -- 'GBL_149663',
            'GBL_gbl|2880|PLANT',  -- 'GBL_160742',
            'GBL_gbl|2900|PLANT',  -- 'GBL_1522',
            'GBL_gbl|2910|PLANT',  -- 'GBL_143486',
            'GBL_gbl|2930|PLANT',  -- 'GBL_151707',
            'GBL_gbl|2960|PLANT',  -- 'GBL_151683',
            'GBL_gbl|2980|PLANT',  -- 'GBL_160743',
            'GBL_gbl|3000|PLANT',  -- 'GBL_3242',
            'GBL_gbl|3900|PLANT',  -- 'GBL_165990',
            'GBL_gbl|5000|PLANT',  -- 'GBL_302',
            'GBL_gbl|IN21|PLANT',  -- 'GBL_4261',
            'GBL_gbl|IN22|PLANT',  -- 'GBL_37388',
            'GBL_gbl|IN23|PLANT',  -- 'GBL_40225',
            'GBL_gbl|IN24|PLANT',  -- 'GBL_40226',
            'GBL_gbl|IN25|PLANT',  -- 'GBL_40227',
            'GBL_gbl|IN26|PLANT',  -- 'GBL_40228',
            'GBL_gbl|IN27|PLANT',  -- 'GBL_40229',
            'GBL_gbl|IN28|PLANT',  -- 'GBL_40230',
            'ISCALA_FIN',
            'ISCALA_RUS',
            'LCD_INFOR_NEWPORT',
            'LCD_INFOR_ROSKILDE',
            'LCD_SYSPRO_ASHFORD',
            'LSB',
            'OXAION_LPG',
            'AA_JDE_UK',
  		      'JDE_HEY',
            'AA_JDE_DE',
  		      'JDE_KAN',
            'EUASW',
            'EUIBS'
          )
          THEN 'EMEA'
          ELSE 'Not Mapped'
        END AS `Regional_Filter1`,
        `T4`.`Hier_Level_08_Name` AS `c20`,
        CASE
          WHEN `T1`.`Source_Systems_Code` = 'GBL'
          THEN CASE
            WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
            THEN NULL
            ELSE NULLIF(
              CONCAT(
                COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                '_',
                COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
              ),
              ''
            )
          END
          ELSE `T1`.`Source_Systems_Code`
        END AS `Regional_Filter`,
        MAX(`T20`.`LKUP_Val_01`) AS `HSKU`, /* ------adding column HSKU------------ */
        MAX(
          CASE
            WHEN COALESCE(`T1`.`UPDT_TS`, TO_DATE('1900-01-01')) IS NULL
            OR COALESCE(`T1`.`CRT_TS`, TO_DATE('1900-01-01')) IS NULL
            OR COALESCE(`T1`.`SRC_SYS_UPDT_TS`, TO_DATE('1900-01-01')) IS NULL
            OR COALESCE(`Fact_Sales_Orders`.`SRC_UPDT_TS`, TO_DATE('1900-01-01')) IS NULL
            OR COALESCE(`Dim_Product`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) IS NULL
            OR COALESCE(`Dim_Customer_Sold_To`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) IS NULL
            OR COALESCE(`Dim_Customer_Bill_To`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) IS NULL
            OR COALESCE(`Dim_Company`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) IS NULL
            OR COALESCE(`Dim_Revenue_Reporting`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) IS NULL
            OR COALESCE(`Dim_HFM_Entity`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) IS NULL
            THEN NULL
            ELSE GREATEST(
              CAST(COALESCE(`T1`.`UPDT_TS`, TO_DATE('1900-01-01')) AS TIMESTAMP),
              CAST(COALESCE(`T1`.`CRT_TS`, TO_DATE('1900-01-01')) AS TIMESTAMP),
              CAST(COALESCE(`T1`.`SRC_SYS_UPDT_TS`, TO_DATE('1900-01-01')) AS TIMESTAMP),
              CAST(COALESCE(`Fact_Sales_Orders`.`SRC_UPDT_TS`, TO_DATE('1900-01-01')) AS TIMESTAMP),
              CAST(COALESCE(`Dim_Product`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) AS TIMESTAMP),
              CAST(COALESCE(`Dim_Customer_Sold_To`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) AS TIMESTAMP),
              CAST(COALESCE(`Dim_Customer_Bill_To`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) AS TIMESTAMP),
              CAST(COALESCE(`Dim_Company`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) AS TIMESTAMP),
              CAST(COALESCE(`Dim_Revenue_Reporting`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) AS TIMESTAMP),
              CAST(COALESCE(`Dim_HFM_Entity`.`UPDT_PROC_TS`, TO_DATE('1900-01-01')) AS TIMESTAMP)
            )
          END
        ) AS `INCRMNTL_UPDT_TS`, /* -----incremtal_updt_ts logic-------- */
        `Fact_Sales_Orders`.`Plant_Key` AS `Plant_Key`
      FROM (
        SELECT
          `CUSTOM_TIME_CATEGORIES`.`DT_KEY` AS `Date__YYYYMMDD_`,
          `CUSTOM_TIME_CATEGORIES`.`REL_QTR_NBR` AS `Relative_Quarter_Number`
        FROM edp_cdl_uat.common_dims.t_date_custom_time_cat AS `CUSTOM_TIME_CATEGORIES`   /* was CDW.T_DT_CUSTOM_TIME_CAT */
      ) AS `T2`
      INNER JOIN (
        SELECT
          `F_SLS_ORD_CHNG`.`SLS_ORD_CHNG_KEY` AS `Sales_Order_Change_Key`,
          `F_SLS_ORD_CHNG`.`TXN_DT_KEY` AS `Transaction_Date_Key`,
          `F_SLS_ORD_CHNG`.`SLS_ORD_KEY` AS `Sales_Order_Key`,
          CASE WHEN UPPER(TRIM(`F_SLS_ORD_CHNG`.`SRC_SYS_CD`)) = 'MACOLA' THEN 'LCD_MACOLA' ELSE UPPER(TRIM(`F_SLS_ORD_CHNG`.`SRC_SYS_CD`)) END AS `Source_Systems_Code`   /* was `F_SLS_ORD_CHNG`.`SRC_SYS_CD` */,
          `F_SLS_ORD_CHNG`.`SLS_ORD_NBR` AS `Sales_Order_Number`,
          `F_SLS_ORD_CHNG`.`SLS_ORD_LINE_NBR` AS `Sales_Order_Line_Number`,
          `F_SLS_ORD_CHNG`.`ORD_QTY` AS `Quantity_Quantity`,
          `F_SLS_ORD_CHNG`.`net_sls_lcur_amt` AS `c19`,
          `F_SLS_ORD_CHNG`.`CREDIT_EXCH_RT` AS `Credit_Exchange_Rate`,
          `F_SLS_ORD_CHNG`.`co_usd_curncy_mth_rt_key` AS `c21`   /* was CO_CURNCY_USD_MTH_RT_KEY - confirm in EDP */,
          `F_SLS_ORD_CHNG`.`src_updt_ts` AS `SRC_SYS_UPDT_TS`,
          --`F_SLS_ORD_CHNG`.`src_crt_ts` AS `CRT_TS`,
          --`F_SLS_ORD_CHNG`.`src_updt_ts` AS `UPDT_TS`
          `F_SLS_ORD_CHNG`.`rec_crt_ts` AS `CRT_TS`,
          `F_SLS_ORD_CHNG`.`rec_updt_ts` AS `UPDT_TS`
        FROM edp_cdl_uat.base.f_sls_ord_chng AS `F_SLS_ORD_CHNG`   /* was CDW.F_SLS_ORD_CHNG */
      ) AS `T1`
        ON `T2`.`Date__YYYYMMDD_` = `T1`.`Transaction_Date_Key`
      INNER JOIN (
        SELECT
          `D_CURNCY_MTH_RT`.`MAR_RT` AS `MAR_Rate`,
          `D_CURNCY_MTH_RT`.`PMAR_RT` AS `Plan_Rate`,
          `D_CURNCY_MTH_RT`.`MER_RT` AS `MER_Rate`,
          `D_CURNCY_MTH_RT`.`CURNCY_MTH_RT_KEY` AS `Currency_Month_Rate_Key`,
          `D_CURNCY_MTH_RT`.`PY_MAR_RT` AS `PY_MAR_Rate`
        FROM edp_cdl_uat.common_dims.d_curncy_mth_rt AS `D_CURNCY_MTH_RT`   /* was D_CURNCY_MTH_RT */
      ) AS `T5`
        ON `T1`.`c21` = `T5`.`Currency_Month_Rate_Key`
      LEFT OUTER JOIN (
        (
          (
            (
              (
                (
                  (
                    (
                      (
                        (
                          (
                            SELECT
                              `D_HFM_ENTITY`.`HFM_ENTITY_CD` AS `HFM_Entity_Code`,
                              `D_HFM_ENTITY`.`HFM_ENTITY_KEY` AS `HFM_Entity_Key`,
                              `D_HFM_ENTITY`.`UPDT_PROC_TS` AS `UPDT_PROC_TS`
                            FROM edp_cdl_uat.common_dims.d_hfm_entity AS `D_HFM_ENTITY`   /* was CDW.D_HFM_ENTITY */
                          ) AS `Dim_HFM_Entity`
                          INNER JOIN (
                            SELECT
                              `F_SLS_ORD`.`SLS_ORD_NBR` AS `Sales_Order_Number`,
                              CASE WHEN UPPER(TRIM(`F_SLS_ORD`.`SRC_SYS_CD`)) = 'MACOLA' THEN 'LCD_MACOLA' ELSE UPPER(TRIM(`F_SLS_ORD`.`SRC_SYS_CD`)) END AS `Source_System_Code`   /* was `F_SLS_ORD`.`SRC_SYS_CD` - EDP is lowercase */,
                              `F_SLS_ORD`.`CO_KEY` AS `Company_Key`,
                              `F_SLS_ORD`.`SOLD_TO_CUST_KEY` AS `Sold_To_Customer_Key`,
                              `F_SLS_ORD`.`BILL_TO_CUST_KEY` AS `Bill_To_Customer_Key`,
                              `F_SLS_ORD`.`ORD_DT_KEY` AS `Order_Date_Key`,
                              `F_SLS_ORD`.`SLS_ORD_KEY` AS `Sales_Order_Key`,
                              `F_SLS_ORD`.`ORD_HDR_CUST_KEY` AS `Order_Header_Customer_Key`,
                              `F_SLS_ORD`.`ORD_HDR_TYPE_STAT_KEY` AS `Order_Header_Type_Status_Key`,
                              `F_SLS_ORD`.`PLANT_KEY` AS `Plant_Key`,
                              `F_SLS_ORD`.`ORD_LINE_TYPE_STAT_KEY` AS `Order_Line_Type_Status_Key`,
                              `F_SLS_ORD`.`REVNU_REPT_KEY` AS `Revenue_Reporting_Key`,
                              `F_SLS_ORD`.`HFM_ENTITY_KEY` AS `Hfm_Entity_Key`,
                              `F_SLS_ORD`.`DW_SRC_CD` AS `DW_Source_Code`,
                              `F_SLS_ORD`.`SRC_UPDT_TS` AS `SRC_UPDT_TS`,
                              CASE
                                WHEN UPPER(TRIM(`F_SLS_ORD`.`SRC_SYS_CD`)) IN ('GBL', 'LSB')   /* was `F_SLS_ORD`.`SRC_SYS_CD` IN ('GBL', 'LSB') */
                                THEN `F_SLS_ORD`.`DERIVED_PROD_KEY`
                                ELSE `F_SLS_ORD`.`PROD_KEY`
                              END AS `Cal_Derived_Product_Key`
                            FROM edp_cdl_uat.base.f_sls_ord AS `F_SLS_ORD`   /* was CDW.F_SLS_ORD */
                            WHERE
                              NULLIF(CONCAT('XX', 'USPG2 Cognos LPD', 'XX'), '') = NULLIF(CONCAT('XX', 'USPG2 Cognos LPD', 'XX'), '')
                              AND NULLIF(CONCAT('XX', 'USPG2 Cognos LPD', 'XX'), '') = NULLIF(CONCAT('XX', 'USPG2 Cognos LPD', 'XX'), '')
                          ) AS `Fact_Sales_Orders`
                            ON `Dim_HFM_Entity`.`HFM_Entity_Key` = `Fact_Sales_Orders`.`Hfm_Entity_Key`
                        )
                        INNER JOIN (
                          SELECT
                            `D_PROD`.`SKU` AS `Product_Number`,
                            `D_PROD`.`MTL_TYPE_CD` AS `Material_Type_Code`,
                            `D_PROD`.`GL_CLASS_CD` AS `GL_Class_Code`,
                            CASE WHEN UPPER(TRIM(`D_PROD`.`SRC_SYS_CD`)) = 'MACOLA' THEN 'LCD_MACOLA' ELSE UPPER(TRIM(`D_PROD`.`SRC_SYS_CD`)) END AS `Source_System_Code`,   /* was `D_PROD`.`SRC_SYS_CD` */
                            `D_PROD`.`SRC_SYS_CD` AS `Source_System_Code_Raw`,   /* raw value for xref join */
                            `D_PROD`.`SKU_TYPE_CD` AS `SKU_Type_Code`,
                            `D_PROD`.`PROD_KEY` AS `Product_Key`,
                            `D_PROD`.`UPDT_PROC_TS` AS `UPDT_PROC_TS`
                          FROM edp_cdl_uat.common_dims.d_product AS `D_PROD`   /* was D_PROD */
                        ) AS `Dim_Product`
                          ON `Dim_Product`.`Product_Key` = `Fact_Sales_Orders`.`Cal_Derived_Product_Key`
                      )
                      INNER JOIN (
                        SELECT
                          `D_SLS_ORD_HDR_CUST`.`CUST_GRP_CD` AS `Customer_Group_Code`,
                          `D_SLS_ORD_HDR_CUST`.`ORD_HDR_CUST_KEY` AS `Order_Header_Customer_Key`
                        FROM edp_cdl_uat.common_dims.d_sls_ord_hdr_cust AS `D_SLS_ORD_HDR_CUST`
                      ) AS `T9`
                        ON `T9`.`Order_Header_Customer_Key` = `Fact_Sales_Orders`.`Order_Header_Customer_Key`
                    )
                    INNER JOIN (
                      SELECT
                        `D_SLS_ORD_HDR_TYPE_STAT`.`ORD_TYPE_CD` AS `Order_Type_Code`,
                        `D_SLS_ORD_HDR_TYPE_STAT`.`ORD_OVERALL_STAT_CD` AS `Order_Overall_Status_Code`,
                        `D_SLS_ORD_HDR_TYPE_STAT`.`ORD_CAT_CD` AS `Order_Category_Code`,
                        `D_SLS_ORD_HDR_TYPE_STAT`.`ORD_HDR_TYPE_STAT_KEY` AS `Order_Header_Type_Status_Key`
                      FROM edp_cdl_uat.common_dims.d_sls_ord_hdr_type_stat AS `D_SLS_ORD_HDR_TYPE_STAT`
                    ) AS `T10`
                      ON `T10`.`Order_Header_Type_Status_Key` = `Fact_Sales_Orders`.`Order_Header_Type_Status_Key`
                  )
                  INNER JOIN (
                    SELECT
                      `D_SLS_ORD_LINE_TYPE_STAT`.`ORD_LINE_CAT_CD` AS `Order_Line_Category_Code`,
                      `D_SLS_ORD_LINE_TYPE_STAT`.`ORD_LINE_OVERALL_STAT_CD` AS `Order_Line_Overall_Status_Code`,
                      `D_SLS_ORD_LINE_TYPE_STAT`.`ORD_LINE_TYPE_STAT_KEY` AS `Order_Line_Type_Status_Key`,
                      `D_SLS_ORD_LINE_TYPE_STAT`.`ORD_LINE_TYPE_CD` AS `Order_Line_Type_Code`
                    FROM edp_cdl_uat.common_dims.d_sls_ord_line_type_stat AS `D_SLS_ORD_LINE_TYPE_STAT`
                  ) AS `T11`
                    ON `T11`.`Order_Line_Type_Status_Key` = `Fact_Sales_Orders`.`Order_Line_Type_Status_Key`
                )
                INNER JOIN (
                  SELECT
                    `D_CO`.`CO_CD` AS `Company_Code`,
                    `D_CO`.`CO_KEY` AS `Company_Key`,
                    `D_CO`.`UPDT_PROC_TS` AS `UPDT_PROC_TS`
                  FROM edp_cdl_uat.common_dims.d_company AS `D_CO`   /* was D_CO */
                ) AS `Dim_Company`
                  ON `Dim_Company`.`Company_Key` = `Fact_Sales_Orders`.`Company_Key`
              )
              INNER JOIN (
                SELECT
                  `D_REVNU_REPT`.`revnu_div_cd` AS `Revenue_Division`,
                  `D_REVNU_REPT`.`REVNU_REPT_KEY` AS `REVNU_REPT_KEY`,
                  `D_REVNU_REPT`.`rec_updt_ts` AS `UPDT_PROC_TS` /* Jira396 */
                FROM edp_cdl_uat.common_dims.d_revnu_rept AS `D_REVNU_REPT`   /* was D_REVNU_REPT */
              ) AS `Dim_Revenue_Reporting`
                ON `Dim_Revenue_Reporting`.`REVNU_REPT_KEY` = `Fact_Sales_Orders`.`Revenue_Reporting_Key`
            )
            INNER JOIN (
              SELECT
                `D_CUST`.`CUST_ID` AS `Sold_To_Customer_Number`,
                `D_CUST`.`CUST_KEY` AS `Customer_Key`,
                `D_CUST`.`UPDT_PROC_TS` AS `UPDT_PROC_TS`
              FROM edp_cdl_uat.common_dims.d_customer AS `D_CUST`   /* was D_CUST */
            ) AS `Dim_Customer_Sold_To`
              ON `Dim_Customer_Sold_To`.`Customer_Key` = `Fact_Sales_Orders`.`Sold_To_Customer_Key`
          )
          INNER JOIN (
            SELECT
              `D_CUST`.`CUST_ID` AS `Bill_To_Customer_Number`,
              `D_CUST`.`CUST_KEY` AS `Customer_Key`,
              `D_CUST`.`UPDT_PROC_TS` AS `UPDT_PROC_TS`
            FROM edp_cdl_uat.common_dims.d_customer AS `D_CUST`   /* was D_CUST */
          ) AS `Dim_Customer_Bill_To`
            ON `Dim_Customer_Bill_To`.`Customer_Key` = `Fact_Sales_Orders`.`Bill_To_Customer_Key`
        )
        INNER JOIN (
          SELECT
            `D_DT`.`DT_KEY` AS `Order_Date__YYYYMMDD_`,
            `D_DT`.`FSCL_YR_PRD_NBR` AS `Fiscal_Year_Period_Number`
          FROM edp_cdl_uat.common_dims.d_date AS `D_DT`   /* was D_DT */
        ) AS `Dim_Sales_Order_Date`
          ON `Dim_Sales_Order_Date`.`Order_Date__YYYYMMDD_` = `Fact_Sales_Orders`.`Order_Date_Key`
      )
        ON `T1`.`Sales_Order_Key` = `Fact_Sales_Orders`.`Sales_Order_Key`
      LEFT OUTER JOIN (
        SELECT
          `SDW_ERP_SKU_XREF_V`.`LKUP_KEY_01` AS `LKUP_Key_01`,
          `SDW_ERP_SKU_XREF_V`.`LKUP_KEY_02` AS `LKUP_Key_02`,
          `SDW_ERP_SKU_XREF_V`.`LKUP_VAL_01` AS `LKUP_Val_01`
        /* "SDW_ERP_SKU_XREF_V"."HSKU" "HSKU"   --Jira396-Req1 */
        FROM edp_cdl_uat.common_dims.edp_erp_sku_xref AS `SDW_ERP_SKU_XREF_V`   /* was CDW.SDW_ERP_SKU_XREF_V */
        WHERE
          lower(`SDW_ERP_SKU_XREF_V`.`LKUP_TYP_NM`) = 'sdw_to_erp_sku_xref'
    	OR lower(`SDW_ERP_SKU_XREF_V`.`LKUP_TYP_NM`) = 'SDW_TO_ERP_SKU_XREF'/* was 'SDW_TO_ERP_SKU_XREF' - EDP value is lowercase */
      ) AS `T20`
        ON `Dim_Product`.`Source_System_Code_Raw` = `T20`.`LKUP_Key_01`   /* was `Dim_Product`.`Source_System_Code` */
        AND `Dim_Product`.`Product_Number` = `T20`.`LKUP_Key_02`
      LEFT OUTER JOIN (
        SELECT
          `D_PROD_MPN_ATTRIB`.`SDW_MPN_KEY` AS `SDW_MPN_Key`,
          regexp_replace(`D_PROD_MPN_ATTRIB`.`MINOR_CD`, '\\.0+$', '') AS `Minor_Code`   /* was `D_PROD_MPN_ATTRIB`.`MINOR_CD` - strip .0 */
        FROM edp_cdl_uat.common_dims.d_prod_mpn_attrib AS `D_PROD_MPN_ATTRIB`   /* was CDW.D_PROD_MPN_ATTRIB */
        WHERE
          CAST(CAST(`D_PROD_MPN_ATTRIB`.`IS_ACTIVE` AS DECIMAL(10,0)) AS STRING) = '1'   /* was IS_ACTIVE = '1' AND IS_ACTIVE = '1' */
      ) AS `Dim_Product_MPN_Attribute`
        ON `T20`.`LKUP_Val_01` = `Dim_Product_MPN_Attribute`.`SDW_MPN_Key`
      LEFT OUTER JOIN (
        SELECT
          `D_PROD_GENERIC_HIER_V`.`base_01_value` AS `Hier_Base_01`,
          `D_PROD_GENERIC_HIER_V`.`level_08_name` AS `Hier_Level_08_Name`
        FROM (
          SELECT
            *
          FROM edp_cdl_uat.common_dims.vw_d_prod_generic_hier   /* was D_PROD_GENERIC_HIER_V */
        ) AS `D_PROD_GENERIC_HIER_V`
        WHERE
          `D_PROD_GENERIC_HIER_V`.`hierarchy_name` = 'GOLD_PROD_HIER'
          AND (
            `D_PROD_GENERIC_HIER_V`.`level_01_code` = '1'
            AND `D_PROD_GENERIC_HIER_V`.`hierarchy_name` = 'GOLD_PROD_HIER'
            OR NOT (
              `D_PROD_GENERIC_HIER_V`.`hierarchy_name` = 'GOLD_PROD_HIER'
            )
          )
      ) AS `T4`
        ON `Dim_Product_MPN_Attribute`.`Minor_Code` = `T4`.`Hier_Base_01`
      LEFT OUTER JOIN (
        SELECT
          `D_CURNCY_MTH_RT`.`YR_MTH_NBR` AS `Fiscal_Year_Period__YYYYMM_`,
          `D_CURNCY_MTH_RT`.`FROM_CURNCY_CD` AS `Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`TO_CURNCY_CD` AS `To_USD_Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`PMAR_RT` AS `Plan_Rate`
        FROM edp_cdl_uat.common_dims.d_curncy_mth_rt AS `D_CURNCY_MTH_RT`   /* was D_CURNCY_MTH_RT */
      ) AS `T6`
        ON `Dim_Sales_Order_Date`.`Fiscal_Year_Period_Number` = `T6`.`Fiscal_Year_Period__YYYYMM_`
        AND 'USD' = `T6`.`To_USD_Monthly_Currency_Code`
        AND 'EUR' = `T6`.`Monthly_Currency_Code`
      LEFT OUTER JOIN (
        SELECT
          `D_CURNCY_MTH_RT`.`YR_MTH_NBR` AS `Fiscal_Year_Period__YYYYMM_`,
          `D_CURNCY_MTH_RT`.`FROM_CURNCY_CD` AS `Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`TO_CURNCY_CD` AS `To_USD_Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`PMAR_RT` AS `Plan_Rate`
        FROM edp_cdl_uat.common_dims.d_curncy_mth_rt AS `D_CURNCY_MTH_RT`   /* was D_CURNCY_MTH_RT */
      ) AS `T7`
        ON `Dim_Sales_Order_Date`.`Fiscal_Year_Period_Number` = `T7`.`Fiscal_Year_Period__YYYYMM_`
        AND 'USD' = `T7`.`To_USD_Monthly_Currency_Code`
        AND 'CAD' = `T7`.`Monthly_Currency_Code`
      LEFT OUTER JOIN (
        SELECT
          `D_CURNCY_MTH_RT`.`YR_MTH_NBR` AS `Fiscal_Year_Period__YYYYMM_`,
          `D_CURNCY_MTH_RT`.`FROM_CURNCY_CD` AS `Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`TO_CURNCY_CD` AS `To_USD_Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`PMAR_RT` AS `Plan_Rate`
        FROM edp_cdl_uat.common_dims.d_curncy_mth_rt AS `D_CURNCY_MTH_RT`   /* was D_CURNCY_MTH_RT */
      ) AS `T8`
        ON `Dim_Sales_Order_Date`.`Fiscal_Year_Period_Number` = `T8`.`Fiscal_Year_Period__YYYYMM_`
        AND 'USD' = `T8`.`To_USD_Monthly_Currency_Code`
        AND 'GBP' = `T8`.`Monthly_Currency_Code`
      WHERE
        `T2`.`Relative_Quarter_Number` BETWEEN -27 AND 0
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` IN (
            'LCD_SYSPRO_MIAMI',
            'LCD_SYSPRO_ROCKWOOD',
            'LCD_SYSPRO_ASHFORD',
            'LED_SYSPRO_SINGAPORE',
            'LCD_SYSPRO_AUBURN'
          )
          AND (
            `T9`.`Customer_Group_Code` <> 'Y' OR `T9`.`Customer_Group_Code` IS NULL
          )
          AND (
            NOT `T10`.`Order_Overall_Status_Code` IN ('?', ' ')
            OR NOT `T11`.`Order_Line_Overall_Status_Code` IN ('?', ' ')
          )
          AND (
            `T10`.`Order_Type_Code` = 'B'
            AND NOT `T11`.`Order_Line_Type_Code` IN ('4', '7')
            OR `T10`.`Order_Type_Code` IN ('O', 'C', 'D')
          )
          OR NOT `Fact_Sales_Orders`.`Source_System_Code` IN (
            'LCD_SYSPRO_MIAMI',
            'LCD_SYSPRO_ROCKWOOD',
            'LCD_SYSPRO_ASHFORD',
            'LED_SYSPRO_SINGAPORE',
            'LCD_SYSPRO_AUBURN'
          )
        )
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` = 'AMPK'
          AND NOT `Dim_Customer_Bill_To`.`Bill_To_Customer_Number` IN ('300000', '300001', '27576', '27578', '6007')
          OR `Fact_Sales_Orders`.`Source_System_Code` <> 'AMPK'
        )
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` IN ('ISCALA_FIN')
          AND `Dim_Customer_Sold_To`.`Sold_To_Customer_Number` NOT LIKE 'INTR%'
          OR `Fact_Sales_Orders`.`Source_System_Code` <> 'ISCALA_FIN'
        )
        AND CASE
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LSB'
            AND `T10`.`Order_Type_Code` IN (
              'KB',
              'KE',
              'KL',
              'KN',
              'SD2',
              'TA',
              'ZKPR',
              'G2',
              'GA2',
              'L2',
              'RK',
              'ZLE',
              'ZSC',
              'ZSD',
              'ZSP',
              'ZSE'
            )
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'ROC'
            AND `T10`.`Order_Type_Code` IN (
              'TA',
              'OR',
              'ZREV',
              'ZRV2',
              'ZRV3',
              'ZRV4',
              'ZRV5',
              'ZRV6',
              'G2',
              'L2',
              'RE',
              'ZCR',
              'ZDR',
              'ZEC',
              'ZPM',
              'ZQC',
              'ZSM',
              'ZWTY',
              'ZSER',
              'REB',
              'ZEC',
              'ZRV6'
            )
            OR `T10`.`Order_Type_Code` = '?NA?'
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LCD_MACOLA'
            AND NOT `T10`.`Order_Type_Code` IN ('M', 'C', 'I', 'Q')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'EUASW'
            AND `T10`.`Order_Type_Code` IN ('SO', 'RS', 'DS')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'EUIBS'
            AND `T10`.`Order_Type_Code` IN ('AO', 'NO', 'WO', 'MS')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'GBL'
            AND NOT `T10`.`Order_Type_Code` IN ('KA', 'ZEC', 'ZED', 'ZRC', 'ZZHR', 'ZPA', 'ZDRC', 'KE', 'ZKC', 'ZM')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LED_BAAN'
            AND NOT `Dim_Product`.`SKU_Type_Code` IN ('4', '5')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LED_BAAN'
            AND `T10`.`Order_Type_Code` IN ('SO2', 'SE4', 'SE5', 'SRV CON', 'SR4', 'SR5')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LED_SYSPRO_SINGAPORE'
            AND `T10`.`Order_Type_Code` = 'O'
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN (
              'LED_SYSPRO_SINGAPORE',
              'LCD_SYSPRO_MIAMI',
              'LCD_SYSPRO_AUBURN',
              'LCD_SYSPRO_ROCKWOOD'
            )
            AND `T10`.`Order_Type_Code` = 'O'
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN ('AA_E1_CN', 'AA_JDE_DE', 'AA_JDE_UK', 'AA_E1_KR', 'E1_CHINA', 'E1_KOREA', 'JDE_KAN', 'JDE_HEY')
            AND `T10`.`Order_Type_Code` IN ('SO', 'SP')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LCD_SYSPRO_ASHFORD'
            AND NOT `T10`.`Order_Type_Code` IN ('MI', 'IC')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'ISCALA_RUS'
            AND NOT `T10`.`Order_Type_Code` IN ('0')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN (
              'EDW_E1',
              'AMPK',
              'EDW_ABI',
              'OXAION_LPG',
              'DDW',
              'LCD_SYSPRO_MIAMI',
              'LPD_ADJ',
              'LCD_SYSPRO_ROCKWOOD',
              'LCD_SYSPRO_AUBURN',
              'AA_OMS_US',
              'ISCALA_FIN',
              'LCD_INFOR_ROSKILDE',
              'EDW_BID',
              'EDW_GL',
              'EDW_BPD',
              'EDW_FRT',
              'EDW_GLA',
              'EDW_RST',
              'EDW_STO',
              'EDW_GTO',
              'E1LATAM',
              'LCD_INFOR_NEWPORT'
            )
          )
          THEN 'Y'
          ELSE 'N'
        END = 'Y'
        AND CASE
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LSB'
            AND NOT `T11`.`Order_Line_Category_Code` IN (
              'AGN',
              'AGX',
              'IRLB',
              'ZAGP',
              'ZAGS',
              'ZAGX',
              'ZAM',
              'ZAPS',
              'ZGNW',
              'ZLBP',
              'ZLBS',
              'ZLFX',
              'ZLOC',
              'ZLOG',
              'ZLOP',
              'ZLRA',
              'ZLRE',
              'ZRED',
              'ZREL',
              'ZTAW',
              'ZTX',
              'ZAP',
              'ZTAG',
              'AFX',
              'IRAL',
              'IRRA',
              'IRRE',
              'LAN',
              'PVN',
              'TAL',
              'ZKPN',
              'ZRIN',
              'ZTAL',
              'ZRRA',
              'ZREN',
              'ZIRL'
            )
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN (
              'LED_SYSPRO_SINGAPORE',
              'LCD_SYSPRO_MIAMI',
              'LCD_SYSPRO_AUBURN',
              'LCD_SYSPRO_ROCKWOOD'
            )
            AND `T11`.`Order_Line_Type_Code` = '1'
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LCD_MACOLA'
            AND NOT `T11`.`Order_Line_Type_Code` IN ('Q')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'GBL'
            AND (
              NOT `T11`.`Order_Line_Category_Code` IN ('FREQ', 'KEN', 'KAN', 'ZAAC', 'ZGFS', 'ZHGR', 'ZREB', 'ZRKT', 'ZTAM')
              OR `Dim_Company`.`Company_Code` = '0740'
              AND `T11`.`Order_Line_Category_Code` IN ('ZTFI', 'ZTND')
            )
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LED_SYSPRO_SINGAPORE'
            AND NOT `T11`.`Order_Line_Type_Code` IN ('6', '7', '?')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN ('AA_E1_CN', 'AA_JDE_DE', 'AA_JDE_UK', 'AA_E1_KR', 'E1_CHINA', 'E1_KOREA', 'JDE_KAN', 'JDE_HEY')
            AND NOT `T11`.`Order_Line_Category_Code` IN ('S')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN (
              'EDW_E1',
              'EDW_ABI',
              'OXAION_LPG',
              'LED_SYSPRO_SINGAPORE',
              'AMPK',
              'DDW',
              'LCD_SYSPRO_ASHFORD',
              'LCD_SYSPRO_MIAMI',
              'LCD_SYSPRO_ROCKWOOD',
              'LCD_SYSPRO_AUBURN',
              'AA_OMS_US',
              'ISCALA_FIN',
              'ISCALA_RUS',
              'LPD_ADJ',
              'LCD_INFOR_ROSKILDE',
              'LCD_INFOR_NEWPORT',
              'EUASW',
              'EUIBS',
              'LED_BAAN',
              'ROC',
              'EDW_BID',
              'EDW_GL',
              'EDW_BPD',
              'EDW_FRT',
              'EDW_GLA',
              'EDW_RST',
              'EDW_STO',
              'EDW_GTO',
              'E1LATAM'
            )
          )
          THEN 'Y'
          ELSE 'N'
        END = 'Y'
        AND CASE
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LCD_SYSPRO_ASHFORD'
            AND `Fact_Sales_Orders`.`Sales_Order_Number` <= '000000000211357'
          )
          THEN 'N'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'ISCALA_FIN'
            AND (
              `Fact_Sales_Orders`.`Sales_Order_Number` BETWEEN '0000160000' AND '0000169999'
              OR `Fact_Sales_Orders`.`Sales_Order_Number` BETWEEN '0000170000' AND '0000179999'
              OR `Fact_Sales_Orders`.`Sales_Order_Number` BETWEEN '0000200000' AND '0000209999'
              OR `Fact_Sales_Orders`.`Sales_Order_Number` BETWEEN '1000000000' AND '1099999999'
            )
          )
          THEN 'N'
          ELSE 'Y'
        END = 'Y'
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` = 'LED_SYSPRO_SINGAPORE'
          AND `Dim_Product`.`Material_Type_Code` <> 'VND'
          OR `Fact_Sales_Orders`.`Source_System_Code` <> 'LED_SYSPRO_SINGAPORE'
        )
        AND NOT `Dim_HFM_Entity`.`HFM_Entity_Code` IN (
          'BSBrazil',
          'RSMalaysia',
          'RSMalaysiaMed',
          'RSMalaysiaOps',
          'RSMalaysiaElim',
          'RSMalaysiaHldgs',
          'RSSingaporeHoldings'
        )
        AND NOT `Dim_Revenue_Reporting`.`Revenue_Division` IN ('Not Available', 'Not Found')
        AND (
          `Fact_Sales_Orders`.`DW_Source_Code` IS NULL
          OR `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300100%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300200%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300300%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300400%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300500%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300700%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45309100%'
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'LSB'
          AND `T11`.`Order_Line_Category_Code` = 'ZKBT'
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'GBL'
          AND `T11`.`Order_Line_Category_Code` = 'ZWVK'
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'GBL'
          AND `T11`.`Order_Line_Category_Code` IN ('ZRAT', 'IRRE')
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'E1LATAM'
          AND `T11`.`Order_Line_Category_Code` IN ('SV', 'VR')
          AND `Dim_Product`.`GL_Class_Code` = 'SV02'
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'E1LATAM'
          AND `T10`.`Order_Type_Code` IN (
            'DE',
            'DT',
            'KZ',
            'M0',
            'MD',
            'ME',
            'MG',
            'MH',
            'MK',
            'MM',
            'QG',
            'S6',
            'S7',
            'TW',
            'UE',
            'UQ',
            'UV',
            'UW',
            'VL',
            'VZ',
            'X9',
            'XA',
            'XC',
            'XO',
            'XT',
            'XV',
            'S1',
            'CW',
            'D1',
            'D2',
            'D4',
            'D5',
            'D7',
            'D8',
            'K5',
            'K6',
            'K7',
            'K8',
            'K9',
            'KB',
            'KC',
            'KE',
            'KF',
            'KG',
            'KI',
            'KL',
            'KM',
            'KN',
            'KQ',
            'KR',
            'KV',
            'QB',
            'QD',
            'QE',
            'QF',
            'QI',
            'QL',
            'QO',
            'QP',
            'QS',
            'QX',
            'S0',
            'S5',
            'SA',
            'SB',
            'SD',
            'SE',
            'SG',
            'SH',
            'SI',
            'SY',
            'SJ',
            'SK',
            'SM',
            'SN',
            'SP',
            'SQ',
            'ST',
            'SU',
            'SX',
            'TO',
            'V3',
            'V4',
            'V5',
            'V6',
            'V7',
            'V9',
            'VA',
            'VB',
            'VC',
            'VE',
            'VF',
            'VG',
            'VH',
            'VY',
            'VJ',
            'VP',
            'VQ',
            'VT',
            'VU',
            'VV',
            'VW',
            'XX',
            'YB'
          )
        )
        AND (   `T4`.`Hier_Level_08_Name` IN ('LCD', 'GCX')
         --OR `T1`.`Source_Systems_Code` IN ('LCD_INFOR_ROSKILDE', 'LCD_INFOR_NEWPORT', 'ISCALA_FIN', 'LED_SYSPRO_SINGAPORE', 'LPD_ADJ')
        )
        AND `T1`.`Transaction_Date_Key` <= CAST(DATE_FORMAT(CURRENT_TIMESTAMP() - INTERVAL '1' DAY, 'yyyyMMdd') AS BIGINT)
        AND `T1`.`Source_Systems_Code` IN (
          'GBL',
          'DDW',
          'E1_CHINA',
          'E1_KOREA',
          'JDE_KAN',
          'JDE_HEY',
          'LED_BAAN',
          'ISCALA_FIN',
          'ISCALA_RUS',
          'LSB',
          'EDW_E1',
          'ROC',
          'LCD_INFOR_ROSKILDE',
          'LCD_MACOLA',
          'LCD_SYSPRO_ROCKWOOD',
          'LCD_SYSPRO_MIAMI',
          'LCD_SYSPRO_AUBURN',
          'LCD_SYSPRO_ASHFORD',
          'OXAION_LPG',
          'AMPK',
          'PRMS_RFD',
          'LCD_INFOR_NEWPORT',
          'LED_SYSPRO_SINGAPORE',
          'E1LATAM',
          'EDW_ABI',
          'EDW_AFFY',
          'EDW_AR',
          'EDW_BID',
          'EDW_BPD',
          'EDW_BR',
          'EDW_CL',
          'EDW_E1LATAM',
          'EDW_GL',
          'EDW_MD',
          'EDW_NA',
          'EDW_SH',
          'EDW_FRT',
          'EDW_GLA',
          'EDW_GTO',
          'EDW_RST',
          'EDW_STO',
          'LPD_ADJ',
          'PRO',
          'SDG_HANA',
          'EDW_BIO_SCI_EU',
		  'EUASW',
		  'DDW',
          'AA_OMS_US',
          'EUIBS',
          'AA_JDE_IN'
        )
        AND `Fact_Sales_Orders`.`Source_System_Code` IN (
          'GBL',
          'DDW',
          'E1_CHINA',
          'E1_KOREA',
          'JDE_KAN',
          'JDE_HEY',
          'LED_BAAN',
          'ISCALA_FIN',
          'ISCALA_RUS',
          'LSB',
          'EDW_E1',
          'ROC',
          'LCD_INFOR_ROSKILDE',
          'LCD_MACOLA',
          'LCD_SYSPRO_ROCKWOOD',
          'LCD_SYSPRO_MIAMI',
          'LCD_SYSPRO_AUBURN',
          'LCD_SYSPRO_ASHFORD',
          'OXAION_LPG',
          'AMPK',
          'PRMS_RFD',
          'LCD_INFOR_NEWPORT',
          'LED_SYSPRO_SINGAPORE',
          'E1LATAM',
          'EDW_ABI',
          'EDW_AFFY',
          'EDW_AR',
          'EDW_BID',
          'EDW_BPD',
          'EDW_BR',
          'EDW_CL',
          'EDW_E1LATAM',
          'EDW_GL',
          'EDW_MD',
          'EDW_NA',
          'EDW_SH',
          'EDW_FRT',
          'EDW_GLA',
          'EDW_GTO',
          'EDW_RST',
          'EDW_STO',
          'LPD_ADJ',
          'EDW_BIO_SCI_EU',
          'EUASW',
          'AA_OMS_US',
          'EUIBS',
          'AA_JDE_IN'
        )
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` IN ('GBL', 'LSB')
          AND `T10`.`Order_Category_Code` <> 'B'
          OR `T10`.`Order_Category_Code` IS NULL
          OR NOT `Fact_Sales_Orders`.`Source_System_Code` IN ('GBL', 'LSB')
        )
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` = 'ISCALA_RUS'
          AND `T10`.`Order_Type_Code` <> '0'
          OR `Fact_Sales_Orders`.`Source_System_Code` <> 'ISCALA_RUS'
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'LCD_MACOLA'
          AND `T10`.`Order_Type_Code` = 'Q'
        )
      GROUP BY
        `T1`.`Sales_Order_Change_Key`,
        `T2`.`Relative_Quarter_Number`,
        `T1`.`Transaction_Date_Key`,
        `T1`.`Source_Systems_Code`,
        `T1`.`Sales_Order_Number`,
        `T1`.`Sales_Order_Line_Number`,
        `T1`.`Sales_Order_Key`,
        CASE
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'E1LATAM',
            'EDW_ABI',
            'EDW_BID',
            'EDW_BPD',
            'EDW_E1',
            'EDW_FRT',
            'EDW_GL',
            'EDW_GLA',
            'EDW_GTO',
            'EDW_RST',
            'EDW_STO',
            'GBL_gbl|0010|PLANT',     --   'GBL_201',
            'GBL_gbl|0011|PLANT',    --    'GBL_202',
            'GBL_gbl|0013|PLANT',    --    'GBL_203',
            'GBL_gbl|0020|PLANT',    --    'GBL_204',
            'GBL_gbl|0021|PLANT',    --    'GBL_205',
            'GBL_gbl|0025|PLANT',    --    'GBL_206',
            'GBL_gbl|0030|PLANT',    --    'GBL_208',
            'GBL_gbl|0040|PLANT',    --    'GBL_209',
            'GBL_gbl|0050|PLANT',    --    'GBL_210',
            'GBL_gbl|0060|PLANT',    --    'GBL_211',
            'GBL_gbl|0070|PLANT',    --    'GBL_212',
            'GBL_gbl|0071|PLANT',    --    'GBL_213',
            'GBL_gbl|0075|PLANT',    --    'GBL_167422',
            'GBL_gbl|0080|PLANT',    --    'GBL_304',
            'GBL_gbl|0081|PLANT',    --    'GBL_305',
            'GBL_gbl|0400|PLANT',    --    'GBL_216',
            'GBL_gbl|0410|PLANT',    --    'GBL_217',
            'GBL_gbl|0700|PLANT',    --    'GBL_219',
            'GBL_gbl|0750|PLANT',    --    'GBL_220',
            'GBL_gbl|0760|PLANT'     --    'GBL_221',
            'GBL_gbl|0800|PLANT',    --    'GBL_307',
            'LCD_MACOLA',
            'LCD_SYSPRO_AUBURN',
            'LCD_SYSPRO_MIAMI',
            'LCD_SYSPRO_ROCKWOOD',
            'LED_BAAN',
            'LPD_ADJ',
            'ROC',
            'AA_OMS_US',
            'DDW'
          )
          THEN 'AMER'
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'AA_E1_CN',
  		      'E1_CHINA',
            'AMPK',
            'GBL_gbl|2001|PLANT',  -- 'GBL_258',
            'GBL_gbl|2011|PLANT',  -- 'GBL_260',
            'GBL_gbl|2012|PLANT',  -- 'GBL_261',
            'GBL_gbl|2018|PLANT',  -- 'GBL_262',
            'GBL_gbl|2019|PLANT',  -- 'GBL_263',
            'GBL_gbl|2030|PLANT',  -- 'GBL_265',
            'GBL_gbl|2031|PLANT',  -- 'GBL_266',
            'GBL_gbl|2040|PLANT',  -- 'GBL_267',
            'GBL_gbl|2041|PLANT',  -- 'GBL_268',
            'GBL_gbl|2042|PLANT',  -- 'GBL_269',
            'GBL_gbl|2043|PLANT',  -- 'GBL_270',
            'GBL_gbl|2044|PLANT',  -- 'GBL_271',
            'GBL_gbl|2045|PLANT',  -- 'GBL_272',
            'GBL_gbl|2046|PLANT',  -- 'GBL_273',
            'GBL_gbl|2047|PLANT',  -- 'GBL_274',
            'GBL_gbl|2048|PLANT',  -- 'GBL_275',
            'GBL_gbl|2049|PLANT',  -- 'GBL_276',
            'GBL_gbl|2050|PLANT',  -- 'GBL_277',
            'GBL_gbl|2060|PLANT',  -- 'GBL_278',
            'GBL_gbl|2070|PLANT',  -- 'GBL_279',
            'GBL_gbl|2080|PLANT',  -- 'GBL_280',
            'GBL_gbl|2081|PLANT',  -- 'GBL_281',
            'GBL_gbl|2082|PLANT',  -- 'GBL_282',
            'GBL_gbl|2100|PLANT',  -- 'GBL_283',
            'GBL_gbl|2102|PLANT',  -- 'GBL_284',
            'GBL_gbl|2104|PLANT',  -- 'GBL_285',
            'GBL_gbl|2120|PLANT',  -- 'GBL_286',
            'GBL_gbl|2122|PLANT',  -- 'GBL_287',
            'GBL_gbl|2124|PLANT',  -- 'GBL_288',
            'GBL_gbl|2126|PLANT',  -- 'GBL_289',
            'GBL_gbl|2128|PLANT',  -- 'GBL_290',
            'GBL_gbl|2130|PLANT',  -- 'GBL_291',
            'GBL_gbl|2132|PLANT',  -- 'GBL_292',
            'GBL_gbl|2134|PLANT',  -- 'GBL_293',
            'GBL_gbl|2136|PLANT',  -- 'GBL_294',
            'GBL_gbl|2138|PLANT',  -- 'GBL_295',
            'GBL_gbl|2140|PLANT',  -- 'GBL_296',
            'GBL_gbl|2142|PLANT',  -- 'GBL_2420',
            'GBL_gbl|2144|PLANT',  -- 'GBL_2421',
            'GBL_gbl|2146|PLANT',  -- 'GBL_2463',
            'GBL_gbl|2148|PLANT',  -- 'GBL_3121',
            'GBL_gbl|2150|PLANT',  -- 'GBL_37370',
            'GBL_gbl|2151|PLANT',  -- 'GBL_37371',
            'GBL_gbl|2152|PLANT',  -- 'GBL_37372',
            'GBL_gbl|2153|PLANT',  -- 'GBL_37373',
            'GBL_gbl|2154|PLANT',  -- 'GBL_37374',
            'GBL_gbl|2155|PLANT',  -- 'GBL_37375',
            'GBL_gbl|2156|PLANT',  -- 'GBL_37376',
            'GBL_gbl|2157|PLANT',  -- 'GBL_37377',
            'GBL_gbl|2158|PLANT',  -- 'GBL_37378',
            'GBL_gbl|2159|PLANT',  -- 'GBL_37379',
            'GBL_gbl|2160|PLANT',  -- 'GBL_37380',
            'GBL_gbl|2180|PLANT',  -- 'GBL_297',
            'GBL_gbl|2182|PLANT',  -- 'GBL_298',
            'GBL_gbl|2183|PLANT',  -- 'GBL_43618',
            'GBL_gbl|2184|PLANT',  -- 'GBL_299',
            'GBL_gbl|2186|PLANT',  -- 'GBL_300',
            'GBL_gbl|2188|PLANT',  -- 'GBL_3222',
            'GBL_gbl|2191|PLANT',  -- 'GBL_3162',
            'GBL_gbl|2192|PLANT',  -- 'GBL_3163',
            'GBL_gbl|2194|PLANT',  -- 'GBL_37387',
            'GBL_0',
            'LED_SYSPRO_SINGAPORE',
            'AA_E1_KR',
  		      'E1_KOREA',
            'AA_JDE_IN'
          )
          THEN 'APAC'
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'GBL_gbl|1001|PLANT',  -- 'GBL_223',
            'GBL_gbl|1002|PLANT',  -- 'GBL_224',
            'GBL_gbl|1020|PLANT',  -- 'GBL_225',
            'GBL_gbl|1030|PLANT',  -- 'GBL_226',
            'GBL_gbl|1080|PLANT',  -- 'GBL_162223',
            'GBL_gbl|1100|PLANT',  -- 'GBL_228',
            'GBL_gbl|1110|PLANT',  -- 'GBL_229',
            'GBL_gbl|1120|PLANT',  -- 'GBL_230',
            'GBL_gbl|1150|PLANT',  -- 'GBL_231',
            'GBL_gbl|1151|PLANT',  -- 'GBL_232',
            'GBL_gbl|1152|PLANT',  -- 'GBL_233',
            'GBL_gbl|1200|PLANT',  -- 'GBL_238',
            'GBL_gbl|1210|PLANT',  -- 'GBL_239',
            'GBL_gbl|1212|PLANT',  -- 'GBL_240',
            'GBL_gbl|1213|PLANT',  -- 'GBL_151682',
            'GBL_gbl|1220|PLANT',  -- 'GBL_241',
            'GBL_gbl|1300|PLANT',  -- 'GBL_242',
            'GBL_gbl|1310|PLANT',  -- 'GBL_243',
            'GBL_gbl|1320|PLANT',  -- 'GBL_244',
            'GBL_gbl|1400|PLANT',  -- 'GBL_245',
            'GBL_gbl|1520|PLANT',  -- 'GBL_247',
            'GBL_gbl|1530|PLANT',  -- 'GBL_248',
            'GBL_gbl|1600|PLANT',  -- 'GBL_251',
            'GBL_gbl|1610|PLANT',  -- 'GBL_252',
            'GBL_gbl|1710|PLANT',  -- 'GBL_255',
            'GBL_gbl|1800|PLANT',  -- 'GBL_256',
            'GBL_gbl|1820|PLANT',  -- 'GBL_151049',
            'GBL_gbl|1830|PLANT',  -- 'GBL_151050',
            'GBL_gbl|1900|PLANT',  -- 'GBL_257',
            'GBL_gbl|2091|PLANT',  -- 'GBL_149663',
            'GBL_gbl|2880|PLANT',  -- 'GBL_160742',
            'GBL_gbl|2900|PLANT',  -- 'GBL_1522',
            'GBL_gbl|2910|PLANT',  -- 'GBL_143486',
            'GBL_gbl|2930|PLANT',  -- 'GBL_151707',
            'GBL_gbl|2960|PLANT',  -- 'GBL_151683',
            'GBL_gbl|2980|PLANT',  -- 'GBL_160743',
            'GBL_gbl|3000|PLANT',  -- 'GBL_3242',
            'GBL_gbl|3900|PLANT',  -- 'GBL_165990',
            'GBL_gbl|5000|PLANT',  -- 'GBL_302',
            'GBL_gbl|IN21|PLANT',  -- 'GBL_4261',
            'GBL_gbl|IN22|PLANT',  -- 'GBL_37388',
            'GBL_gbl|IN23|PLANT',  -- 'GBL_40225',
            'GBL_gbl|IN24|PLANT',  -- 'GBL_40226',
            'GBL_gbl|IN25|PLANT',  -- 'GBL_40227',
            'GBL_gbl|IN26|PLANT',  -- 'GBL_40228',
            'GBL_gbl|IN27|PLANT',  -- 'GBL_40229',
            'GBL_gbl|IN28|PLANT',  -- 'GBL_40230',
            'ISCALA_FIN',
            'ISCALA_RUS',
            'LCD_INFOR_NEWPORT',
            'LCD_INFOR_ROSKILDE',
            'LCD_SYSPRO_ASHFORD',
            'LSB',
            'OXAION_LPG',
            'AA_JDE_UK',
  		  'JDE_HEY',
            'AA_JDE_DE',
  		  'JDE_KAN',
            'EUASW',
            'EUIBS'
          )
          THEN 'EMEA'
          ELSE 'Not Mapped'
        END,
        `T4`.`Hier_Level_08_Name`,
        CASE
          WHEN `T1`.`Source_Systems_Code` = 'GBL'
          THEN CASE
            WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
            THEN NULL
            ELSE NULLIF(
              CONCAT(
                COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                '_',
                COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
              ),
              ''
            )
          END
          ELSE `T1`.`Source_Systems_Code`
        END,
        `Fact_Sales_Orders`.`Plant_Key`
    ) AS `SO_Change`
    LEFT OUTER JOIN (
      SELECT DISTINCT
        `SQL1`.`SLS_ORD_CHNG_KEY` AS `SLS_ORD_CHNG_KEY`,
        -- `SQL1`.`CRT_PROC_ID` AS `CRT_PROC_ID`,   /* column does not exist in EDP */
        `SQL1`.`rec_crt_ts` AS `CRT_TS`,   /* was CRT_TS */
        -- `SQL1`.`UPDT_PROC_ID` AS `UPDT_PROC_ID`,   /* column does not exist in EDP */
        `SQL1`.`rec_updt_ts` AS `UPDT_TS`,   /* was UPDT_TS */
        `SQL1`.`src_sys_updt_ts` AS `SRC_SYS_UPDT_TS`   /* was SRC_SYS_UPDT_TS */
      FROM (
        SELECT
          *
        FROM edp_cdl_uat.base.f_sls_ord_chng   /* was f_sls_ord_chng */
      ) AS `SQL1`
    ) AS `f_sls_ord_chng`
      ON `SO_Change`.`Sales_Order_Change_Key` = `f_sls_ord_chng`.`SLS_ORD_CHNG_KEY`
    WHERE `SO_Change`.`INCRMNTL_UPDT_TS` >= CURRENT_TIMESTAMP() - INTERVAL '2560' DAYS
    GROUP BY
      `SO_Change`.`Sales_Order_Change_Key`,
      `SO_Change`.`c2`,
      `SO_Change`.`Transaction_Date__YYYYMMDD_`,
      `SO_Change`.`Source_Systems_Code`,
      `SO_Change`.`Sales_Order_Number`,
      `SO_Change`.`Sales_Order_Line_Number`,
      `SO_Change`.`Sales_Order_Key`,
      `SO_Change`.`Regional_Filter1`,
      `SO_Change`.`c20`,
      `SO_Change`.`HSKU`,
      -- `f_sls_ord_chng`.`CRT_PROC_ID`,   /* column does not exist in EDP */
      `f_sls_ord_chng`.`CRT_TS`,
      -- `f_sls_ord_chng`.`UPDT_PROC_ID`,   /* column does not exist in EDP */
      `f_sls_ord_chng`.`UPDT_TS`,
      `f_sls_ord_chng`.`SRC_SYS_UPDT_TS`  


    UNION ALL 


  SELECT
      `SO_Change`.`Sales_Order_Change_Key` AS `Sales_Order_Change_Key`,
      `SO_Change`.`c2` AS `Transaction_Relative_Quarter_Number`,
      `SO_Change`.`Transaction_Date__YYYYMMDD_` AS `Transaction_Date__YYYYMMDD_`,
      `SO_Change`.`Source_Systems_Code` AS `Source_Systems_Code`,
      `SO_Change`.`Sales_Order_Number` AS `Sales_Order_Number`,
      `SO_Change`.`Sales_Order_Line_Number` AS `Sales_Order_Line_Number`,
      SUM(`SO_Change`.`Order_Qty`) AS `Order_Qty`,
      SUM(`SO_Change`.`c8`) AS `Net_Order_Local_Currency_Amount`,
      SUM(`SO_Change`.`Net_Order_Company_Amount`) AS `Net_Order_Company_Amount`,
      SUM(`SO_Change`.`c10`) AS `Net_Order_Company_Plan_Amount__USD_`,
      SUM(`SO_Change`.`c11`) AS `Net_Order_Company_MAR_Amount__USD_`,
      SUM(`SO_Change`.`c12`) AS `Net_Order_Prior_Year_MAR_Amount__USD_`,
      SUM(`SO_Change`.`c13`) AS `Net_Sales_Company_MER_Amount__Incl_Charges__USD_`,
      SUM(`SO_Change`.`c14`) AS `Net_Sales_Company_MER_Amount__Incl_Charges__EUR_`,
      SUM(`SO_Change`.`c15`) AS `Net_Sales_Company_MER_Amount__Incl_Charges__CAD_`,
      SUM(`SO_Change`.`c16`) AS `Net_Sales_Company_MER_Amount__Incl_Charges__GBP_`,
      SUM(`SO_Change`.`Credit_Exchange_Rate`) AS `Credit_Exchange_Rate`,
      `SO_Change`.`Sales_Order_Key` AS `Sales_Order_Key`,
      `SO_Change`.`Regional_Filter1` AS `Regional_Filter1`,
      `SO_Change`.`c20` AS `Gold_Product_Hierarchy_Division`,
      CAST(NULL AS DECIMAL(22,0)) AS `CRT_PROC_ID`,
      `f_sls_ord_chng`.`CRT_TS` AS `CRT_TS`,
      CAST(NULL AS DECIMAL(22,0)) AS `UPDT_PROC_ID`,
      `f_sls_ord_chng`.`UPDT_TS` AS `UPDT_TS`,
      `f_sls_ord_chng`.`SRC_SYS_UPDT_TS` AS `SRC_SYS_UPDT_TS`,
      `SO_Change`.`HSKU` AS `HSKU`,
      CASE
        WHEN COALESCE(
          CAST(`f_sls_ord_chng`.`UPDT_TS` AS TIMESTAMP),
          cast('1900-01-01T00:00:00.000+00:00' as timestamp)
        ) IS NULL
        OR COALESCE(
          CAST(`SO_Change`.`SKU_XREF_UPDT_TS` AS TIMESTAMP),
          cast('1900-01-01T00:00:00.000+00:00' as timestamp)
        ) IS NULL
        OR COALESCE(
          CAST(`SO_Change`.`MPN_ATTRIB_UPDT_PROC_TS` AS TIMESTAMP),
          cast('1900-01-01T00:00:00.000+00:00' as timestamp)
        ) IS NULL
        THEN NULL
        ELSE GREATEST(
          COALESCE(
            CAST(`f_sls_ord_chng`.`UPDT_TS` AS TIMESTAMP),
            cast('1900-01-01T00:00:00.000+00:00' as timestamp)
          ),
          COALESCE(
            CAST(`SO_Change`.`SKU_XREF_UPDT_TS` AS TIMESTAMP),
            cast('1900-01-01T00:00:00.000+00:00' as timestamp)
          ),
          COALESCE(
            CAST(`SO_Change`.`MPN_ATTRIB_UPDT_PROC_TS` AS TIMESTAMP),
            cast('1900-01-01T00:00:00.000+00:00' as timestamp)
          )
        )
      END AS `incrmntl_updt_ts`
    FROM (
      SELECT
        `T1`.`Sales_Order_Change_Key` AS `Sales_Order_Change_Key`,
        `T2`.`Relative_Quarter_Number` AS `c2`,
        `T1`.`Transaction_Date_Key` AS `Transaction_Date__YYYYMMDD_`,
        `T1`.`Source_Systems_Code` AS `Source_Systems_Code`,
        `T1`.`Sales_Order_Number` AS `Sales_Order_Number`,
        `T1`.`Sales_Order_Line_Number` AS `Sales_Order_Line_Number`,
        SUM(`T1`.`Quantity_Quantity`) AS `Order_Qty`,
        SUM(`T1`.`c19`) AS `c8`,
        SUM(`T1`.`c19` * `T1`.`Credit_Exchange_Rate`) AS `Net_Order_Company_Amount`,
        SUM((
          `T1`.`c19` * `T1`.`Credit_Exchange_Rate`
        ) * `T5`.`Plan_Rate`) AS `c10`,
        SUM((
          `T1`.`c19` * `T1`.`Credit_Exchange_Rate`
        ) * `T5`.`MAR_Rate`) AS `c11`,
        SUM((
          `T1`.`c19` * `T1`.`Credit_Exchange_Rate`
        ) * `T5`.`PY_MAR_Rate`) AS `c12`,
        SUM(
          (
            CASE WHEN (
              `T1`.`Source_Systems_Code` = 'EDW_E1'
            ) THEN 0 ELSE `T1`.`c19` END * `T1`.`Credit_Exchange_Rate`
          ) * `T5`.`MER_Rate`
        ) AS `c13`,
        SUM(
          (
            (
              CASE WHEN (
                `T1`.`Source_Systems_Code` = 'EDW_E1'
              ) THEN 0 ELSE coalesce(`T1`.`c19`,0) END * coalesce(`T1`.`Credit_Exchange_Rate`,0)
            ) * coalesce(`T5`.`Plan_Rate`,0)
          ) / NULLIF(`T6`.`Plan_Rate`, 0)
        ) AS `c14`,
        SUM(
          (
            (
              CASE WHEN (
                `T1`.`Source_Systems_Code` = 'EDW_E1'
              ) THEN 0 ELSE `T1`.`c19` END * `T1`.`Credit_Exchange_Rate`
            ) * `T5`.`Plan_Rate`
          ) / NULLIF(`T7`.`Plan_Rate`, 0)
        ) AS `c15`,
        SUM(
          (
            (
              CASE WHEN (
                `T1`.`Source_Systems_Code` = 'EDW_E1'
              ) THEN 0 ELSE `T1`.`c19` END * `T1`.`Credit_Exchange_Rate`
            ) * `T5`.`Plan_Rate`
          ) / NULLIF(`T8`.`Plan_Rate`, 0)
        ) AS `c16`,
        SUM(`T1`.`Credit_Exchange_Rate`) AS `Credit_Exchange_Rate`,
        `T1`.`Sales_Order_Key` AS `Sales_Order_Key`,
        CASE
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'E1LATAM',
            'EDW_ABI',
            'EDW_BID',
            'EDW_BPD',
            'EDW_E1',
            'EDW_FRT',
            'EDW_GL',
            'EDW_GLA',
            'EDW_GTO',
            'EDW_RST',
            'EDW_STO',
    	      'GBL_gbl|0010|PLANT',     --   'GBL_201',
            'GBL_gbl|0011|PLANT',    --    'GBL_202',
            'GBL_gbl|0013|PLANT',    --    'GBL_203',
            'GBL_gbl|0020|PLANT',    --    'GBL_204',
            'GBL_gbl|0021|PLANT',    --    'GBL_205',
            'GBL_gbl|0025|PLANT',    --    'GBL_206',
            'GBL_gbl|0030|PLANT',    --    'GBL_208',
            'GBL_gbl|0040|PLANT',    --    'GBL_209',
            'GBL_gbl|0050|PLANT',    --    'GBL_210',
            'GBL_gbl|0060|PLANT',    --    'GBL_211',
            'GBL_gbl|0070|PLANT',    --    'GBL_212',
            'GBL_gbl|0071|PLANT',    --    'GBL_213',
            'GBL_gbl|0075|PLANT',    --    'GBL_167422',
            'GBL_gbl|0080|PLANT',    --    'GBL_304',
            'GBL_gbl|0081|PLANT',    --    'GBL_305',
            'GBL_gbl|0400|PLANT',    --    'GBL_216',
            'GBL_gbl|0410|PLANT',    --    'GBL_217',
            'GBL_gbl|0700|PLANT',    --    'GBL_219',
            'GBL_gbl|0750|PLANT',    --    'GBL_220',
            'GBL_gbl|0800|PLANT',    --    'GBL_307',
            'LCD_MACOLA',
            'LCD_SYSPRO_AUBURN',
            'LCD_SYSPRO_MIAMI',
            'LCD_SYSPRO_ROCKWOOD',
            'LED_BAAN',
            'LPD_ADJ',
            'ROC'
          )
          THEN 'AMER'
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'AMPK',
            'GBL_gbl|2001|PLANT',  -- 'GBL_258',
            'GBL_gbl|2011|PLANT',  -- 'GBL_260',
            'GBL_gbl|2012|PLANT',  -- 'GBL_261',
            'GBL_gbl|2018|PLANT',  -- 'GBL_262',
            'GBL_gbl|2019|PLANT',  -- 'GBL_263',
            'GBL_gbl|2030|PLANT',  -- 'GBL_265',
            'GBL_gbl|2031|PLANT',  -- 'GBL_266',
            'GBL_gbl|2040|PLANT',  -- 'GBL_267',
            'GBL_gbl|2041|PLANT',  -- 'GBL_268',
            'GBL_gbl|2042|PLANT',  -- 'GBL_269',
            'GBL_gbl|2043|PLANT',  -- 'GBL_270',
            'GBL_gbl|2044|PLANT',  -- 'GBL_271',
            'GBL_gbl|2045|PLANT',  -- 'GBL_272',
            'GBL_gbl|2046|PLANT',  -- 'GBL_273',
            'GBL_gbl|2047|PLANT',  -- 'GBL_274',
            'GBL_gbl|2048|PLANT',  -- 'GBL_275',
            'GBL_gbl|2049|PLANT',  -- 'GBL_276',
            'GBL_gbl|2050|PLANT',  -- 'GBL_277',
            'GBL_gbl|2060|PLANT',  -- 'GBL_278',
            'GBL_gbl|2070|PLANT',  -- 'GBL_279',
            'GBL_gbl|2080|PLANT',  -- 'GBL_280',
            'GBL_gbl|2081|PLANT',  -- 'GBL_281',
            'GBL_gbl|2082|PLANT',  -- 'GBL_282',
            'GBL_gbl|2100|PLANT',  -- 'GBL_283',
            'GBL_gbl|2102|PLANT',  -- 'GBL_284',
            'GBL_gbl|2104|PLANT',  -- 'GBL_285',
            'GBL_gbl|2120|PLANT',  -- 'GBL_286',
            'GBL_gbl|2122|PLANT',  -- 'GBL_287',
            'GBL_gbl|2124|PLANT',  -- 'GBL_288',
            'GBL_gbl|2126|PLANT',  -- 'GBL_289',
            'GBL_gbl|2128|PLANT',  -- 'GBL_290',
            'GBL_gbl|2130|PLANT',  -- 'GBL_291',
            'GBL_gbl|2132|PLANT',  -- 'GBL_292',
            'GBL_gbl|2134|PLANT',  -- 'GBL_293',
            'GBL_gbl|2136|PLANT',  -- 'GBL_294',
            'GBL_gbl|2138|PLANT',  -- 'GBL_295',
            'GBL_gbl|2140|PLANT',  -- 'GBL_296',
            'GBL_gbl|2142|PLANT',  -- 'GBL_2420',
            'GBL_gbl|2144|PLANT',  -- 'GBL_2421',
            'GBL_gbl|2146|PLANT',  -- 'GBL_2463',
            'GBL_gbl|2148|PLANT',  -- 'GBL_3121',
            'GBL_gbl|2150|PLANT',  -- 'GBL_37370',
            'GBL_gbl|2151|PLANT',  -- 'GBL_37371',
            'GBL_gbl|2152|PLANT',  -- 'GBL_37372',
            'GBL_gbl|2153|PLANT',  -- 'GBL_37373',
            'GBL_gbl|2154|PLANT',  -- 'GBL_37374',
            'GBL_gbl|2155|PLANT',  -- 'GBL_37375',
            'GBL_gbl|2156|PLANT',  -- 'GBL_37376',
            'GBL_gbl|2157|PLANT',  -- 'GBL_37377',
            'GBL_gbl|2158|PLANT',  -- 'GBL_37378',
            'GBL_gbl|2159|PLANT',  -- 'GBL_37379',
            'GBL_gbl|2160|PLANT',  -- 'GBL_37380',
            'GBL_gbl|2161|PLANT',  -- 'GBL_40224',
            'GBL_gbl|2180|PLANT',  -- 'GBL_297',
            'GBL_gbl|2182|PLANT',  -- 'GBL_298',
            'GBL_gbl|2183|PLANT',  -- 'GBL_43618',
            'GBL_gbl|2184|PLANT',  -- 'GBL_299',
            'GBL_gbl|2186|PLANT',  -- 'GBL_300',
            'GBL_gbl|2188|PLANT',  -- 'GBL_3222',
            'GBL_gbl|2191|PLANT',  -- 'GBL_3162',
            'GBL_gbl|2192|PLANT',  -- 'GBL_3163',
            'GBL_gbl|2194|PLANT',  -- 'GBL_37387',
            'GBL_0',
            'LED_SYSPRO_SINGAPORE',
            'E1_CHINA',
            'E1_KOREA'
          )
          THEN 'APAC'
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'GBL_gbl|1001|PLANT',  -- 'GBL_223',
            'GBL_gbl|1002|PLANT',  -- 'GBL_224',
            'GBL_gbl|1020|PLANT',  -- 'GBL_225',
            'GBL_gbl|1030|PLANT',  -- 'GBL_226',
            'GBL_gbl|1080|PLANT',  -- 'GBL_162223',
            'GBL_gbl|1100|PLANT',  -- 'GBL_228',
            'GBL_gbl|1110|PLANT',  -- 'GBL_229',
            'GBL_gbl|1120|PLANT',  -- 'GBL_230',
            'GBL_gbl|1150|PLANT',  -- 'GBL_231',
            'GBL_gbl|1151|PLANT',  -- 'GBL_232',
            'GBL_gbl|1152|PLANT',  -- 'GBL_233',
            'GBL_gbl|1200|PLANT',  -- 'GBL_238',
            'GBL_gbl|1210|PLANT',  -- 'GBL_239',
            'GBL_gbl|1212|PLANT',  -- 'GBL_240',
            'GBL_gbl|1213|PLANT',  -- 'GBL_151682',
            'GBL_gbl|1220|PLANT',  -- 'GBL_241',
            'GBL_gbl|1300|PLANT',  -- 'GBL_242',
            'GBL_gbl|1310|PLANT',  -- 'GBL_243',
            'GBL_gbl|1320|PLANT',  -- 'GBL_244',
            'GBL_gbl|1400|PLANT',  -- 'GBL_245',
            'GBL_gbl|1520|PLANT',  -- 'GBL_247',
            'GBL_gbl|1530|PLANT',  -- 'GBL_248',
            'GBL_gbl|1600|PLANT',  -- 'GBL_251',
            'GBL_gbl|1610|PLANT',  -- 'GBL_252',
            'GBL_gbl|1710|PLANT',  -- 'GBL_255',
            'GBL_gbl|1800|PLANT',  -- 'GBL_256',
            'GBL_gbl|1820|PLANT',  -- 'GBL_151049',
            'GBL_gbl|1830|PLANT',  -- 'GBL_151050',
            'GBL_gbl|1900|PLANT',  -- 'GBL_257',
            'GBL_gbl|2091|PLANT',  -- 'GBL_149663',
            'GBL_gbl|2880|PLANT',  -- 'GBL_160742',
            'GBL_gbl|2900|PLANT',  -- 'GBL_1522',
            'GBL_gbl|2910|PLANT',  -- 'GBL_143486',
            'GBL_gbl|2930|PLANT',  -- 'GBL_151707',
            'GBL_gbl|2960|PLANT',  -- 'GBL_151683',
            'GBL_gbl|2980|PLANT',  -- 'GBL_160743',
            'GBL_gbl|3000|PLANT',  -- 'GBL_3242',
            'GBL_gbl|3900|PLANT',  -- 'GBL_165990',
            'GBL_gbl|5000|PLANT',  -- 'GBL_302',
            'GBL_gbl|IN21|PLANT',  -- 'GBL_4261',
            'GBL_gbl|IN22|PLANT',  -- 'GBL_37388',
            'GBL_gbl|IN23|PLANT',  -- 'GBL_40225',
            'GBL_gbl|IN24|PLANT',  -- 'GBL_40226',
            'GBL_gbl|IN25|PLANT',  -- 'GBL_40227',
            'GBL_gbl|IN26|PLANT',  -- 'GBL_40228',
            'GBL_gbl|IN27|PLANT',  -- 'GBL_40229',
            'GBL_gbl|IN28|PLANT',  -- 'GBL_40230',
            'ISCALA_FIN',
            'ISCALA_RUS',
            'LCD_INFOR_NEWPORT',
            'LCD_INFOR_ROSKILDE',
            'LCD_SYSPRO_ASHFORD',
            'LSB',
            'OXAION_LPG',
            'JDE_KAN',
            'JDE_HEY'
          )
          THEN 'EMEA'
          ELSE 'Not Mapped'
        END AS `Regional_Filter1`,
        `T20`.`LKUP_Val_01` AS `HSKU`,
        `T4`.`Hier_Level_08_Name` AS `c20`,
        `T20`.`UPDT_TS` AS `SKU_XREF_UPDT_TS`,
        `Dim_Product_MPN_Attribute`.`UPDT_PROC_TS` AS `MPN_ATTRIB_UPDT_PROC_TS`,
        CASE
          WHEN `T1`.`Source_Systems_Code` = 'GBL'
          THEN CASE
            WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
            THEN NULL
            ELSE NULLIF(
              CONCAT(
                COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                '_',
                COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
              ),
              ''
            )
          END
          ELSE `T1`.`Source_Systems_Code`
        END AS `Regional_Filter`,
        `Fact_Sales_Orders`.`Plant_Key` AS `Plant_Key`
      FROM (
        SELECT
          `CUSTOM_TIME_CATEGORIES`.`DT_KEY` AS `Date__YYYYMMDD_`,
          `CUSTOM_TIME_CATEGORIES`.`REL_QTR_NBR` AS `Relative_Quarter_Number`
        FROM edp_cdl_uat.common_dims.t_date_custom_time_cat AS `CUSTOM_TIME_CATEGORIES`   /* was CDW.T_DT_CUSTOM_TIME_CAT */
      ) AS `T2`
      left JOIN (
        SELECT
          `F_SLS_ORD_CHNG`.`SLS_ORD_CHNG_KEY` AS `Sales_Order_Change_Key`,
          `F_SLS_ORD_CHNG`.`TXN_DT_KEY` AS `Transaction_Date_Key`,
          `F_SLS_ORD_CHNG`.`SLS_ORD_KEY` AS `Sales_Order_Key`,
          CASE WHEN UPPER(TRIM(`F_SLS_ORD_CHNG`.`SRC_SYS_CD`)) = 'MACOLA' THEN 'LCD_MACOLA' ELSE UPPER(TRIM(`F_SLS_ORD_CHNG`.`SRC_SYS_CD`)) END AS `Source_Systems_Code`   /* was `F_SLS_ORD_CHNG`.`SRC_SYS_CD` */,
          `F_SLS_ORD_CHNG`.`SLS_ORD_NBR` AS `Sales_Order_Number`,
          `F_SLS_ORD_CHNG`.`SLS_ORD_LINE_NBR` AS `Sales_Order_Line_Number`,
          `F_SLS_ORD_CHNG`.`ORD_QTY` AS `Quantity_Quantity`,
          `F_SLS_ORD_CHNG`.`net_sls_lcur_amt` AS `c19`,
          TRY_CAST(NULLIF(TRIM(`F_SLS_ORD_CHNG`.`CREDIT_EXCH_RT`), '') AS DOUBLE) AS `Credit_Exchange_Rate`,
          --`F_SLS_ORD_CHNG`.`CREDIT_EXCH_RT` AS `Credit_Exchange_Rate`,
          `F_SLS_ORD_CHNG`.`co_usd_curncy_mth_rt_key` AS `c21`   /* was CO_CURNCY_USD_MTH_RT_KEY - confirm in EDP */
        FROM edp_cdl_uat.base.f_sls_ord_chng AS `F_SLS_ORD_CHNG`   /* was CDW.F_SLS_ORD_CHNG */
      ) AS `T1`
        ON `T2`.`Date__YYYYMMDD_` = `T1`.`Transaction_Date_Key`
      left JOIN (
        SELECT
          `D_CURNCY_MTH_RT`.`MAR_RT` AS `MAR_Rate`,
          `D_CURNCY_MTH_RT`.`PMAR_RT` AS `Plan_Rate`,
          `D_CURNCY_MTH_RT`.`MER_RT` AS `MER_Rate`,
          `D_CURNCY_MTH_RT`.`CURNCY_MTH_RT_KEY` AS `Currency_Month_Rate_Key`,
          `D_CURNCY_MTH_RT`.`PY_MAR_RT` AS `PY_MAR_Rate`
        FROM edp_cdl_uat.common_dims.d_curncy_mth_rt AS `D_CURNCY_MTH_RT`   /* was D_CURNCY_MTH_RT */
      ) AS `T5`
        ON `T1`.`c21` = `T5`.`Currency_Month_Rate_Key`
      LEFT OUTER JOIN (
        (
          (
            (
              (
                (
                  (
                    (
                      (
                        (
                          (
                            SELECT
                              `D_HFM_ENTITY`.`HFM_ENTITY_CD` AS `HFM_Entity_Code`,
                              `D_HFM_ENTITY`.`HFM_ENTITY_KEY` AS `HFM_Entity_Key`
                            FROM edp_cdl_uat.common_dims.d_hfm_entity AS `D_HFM_ENTITY`   /* was CDW.D_HFM_ENTITY */
                          ) AS `Dim_HFM_Entity`
                          left JOIN (
                            SELECT
                              `F_SLS_ORD`.`SLS_ORD_NBR` AS `Sales_Order_Number`,
                              CASE WHEN UPPER(TRIM(`F_SLS_ORD`.`SRC_SYS_CD`)) = 'MACOLA' THEN 'LCD_MACOLA' ELSE UPPER(TRIM(`F_SLS_ORD`.`SRC_SYS_CD`)) END AS `Source_System_Code`   /* was `F_SLS_ORD`.`SRC_SYS_CD` - EDP is lowercase */,
                              `F_SLS_ORD`.`CO_KEY` AS `Company_Key`,
                              `F_SLS_ORD`.`SOLD_TO_CUST_KEY` AS `Sold_To_Customer_Key`,
                              `F_SLS_ORD`.`BILL_TO_CUST_KEY` AS `Bill_To_Customer_Key`,
                              `F_SLS_ORD`.`ORD_DT_KEY` AS `Order_Date_Key`,
                              `F_SLS_ORD`.`SLS_ORD_KEY` AS `Sales_Order_Key`,
                              `F_SLS_ORD`.`ORD_HDR_CUST_KEY` AS `Order_Header_Customer_Key`,
                              `F_SLS_ORD`.`ORD_HDR_TYPE_STAT_KEY` AS `Order_Header_Type_Status_Key`,
                              `F_SLS_ORD`.`PLANT_KEY` AS `Plant_Key`,
                              `F_SLS_ORD`.`ORD_LINE_TYPE_STAT_KEY` AS `Order_Line_Type_Status_Key`,
                              `F_SLS_ORD`.`REVNU_REPT_KEY` AS `Revenue_Reporting_Key`,
                              `F_SLS_ORD`.`HFM_ENTITY_KEY` AS `Hfm_Entity_Key`,
                              `F_SLS_ORD`.`DW_SRC_CD` AS `DW_Source_Code`,
                              CASE
                                WHEN UPPER(TRIM(`F_SLS_ORD`.`SRC_SYS_CD`)) IN ('GBL', 'LSB')   /* was `F_SLS_ORD`.`SRC_SYS_CD` IN ('GBL', 'LSB') */
                                THEN `F_SLS_ORD`.`DERIVED_PROD_KEY`
                                ELSE `F_SLS_ORD`.`PROD_KEY`
                              END AS `Cal_Derived_Product_Key`
                            FROM edp_cdl_uat.base.f_sls_ord AS `F_SLS_ORD`   /* was CDW.F_SLS_ORD */
                            WHERE
                              NULLIF(CONCAT('XX', 'USPG2 Cognos LPD', 'XX'), '') = NULLIF(CONCAT('XX', 'USPG2 Cognos LPD', 'XX'), '')
                              AND NULLIF(CONCAT('XX', 'USPG2 Cognos LPD', 'XX'), '') = NULLIF(CONCAT('XX', 'USPG2 Cognos LPD', 'XX'), '')
                          ) AS `Fact_Sales_Orders`
                            ON `Dim_HFM_Entity`.`HFM_Entity_Key` = `Fact_Sales_Orders`.`Hfm_Entity_Key`
                        )
                        left JOIN (
                          SELECT
                            trim(`D_PROD`.`SKU`) AS `Product_Number`,
                            `D_PROD`.`MTL_TYPE_CD` AS `Material_Type_Code`,
                            `D_PROD`.`GL_CLASS_CD` AS `GL_Class_Code`,
                            CASE WHEN UPPER(TRIM(`D_PROD`.`SRC_SYS_CD`)) = 'MACOLA' THEN 'LCD_MACOLA' ELSE UPPER(TRIM(`D_PROD`.`SRC_SYS_CD`)) END AS `Source_System_Code`,   /* was `D_PROD`.`SRC_SYS_CD` */
                            `D_PROD`.`SRC_SYS_CD` AS `Source_System_Code_Raw`,   /* raw value for xref join */
                            `D_PROD`.`SKU_TYPE_CD` AS `SKU_Type_Code`,
                            `SKU_Type_Code`,
                            `D_PROD`.`PROD_KEY` AS `Product_Key`
                          FROM edp_cdl_uat.common_dims.d_product AS `D_PROD`   /* was D_PROD */
                        ) AS `Dim_Product`
                          ON `Dim_Product`.`Product_Key` = `Fact_Sales_Orders`.`Cal_Derived_Product_Key`
                      )
                      left JOIN (
                        SELECT
                          `D_SLS_ORD_HDR_CUST`.`CUST_GRP_CD` AS `Customer_Group_Code`,
                          `D_SLS_ORD_HDR_CUST`.`ORD_HDR_CUST_KEY` AS `Order_Header_Customer_Key`
                        FROM edp_cdl_uat.common_dims.d_sls_ord_hdr_cust AS `D_SLS_ORD_HDR_CUST`
                      ) AS `T9`
                        ON `T9`.`Order_Header_Customer_Key` = `Fact_Sales_Orders`.`Order_Header_Customer_Key`
                    )
                    left JOIN (
                      SELECT
                        `D_SLS_ORD_HDR_TYPE_STAT`.`ORD_TYPE_CD` AS `Order_Type_Code`,
                        `D_SLS_ORD_HDR_TYPE_STAT`.`ORD_OVERALL_STAT_CD` AS `Order_Overall_Status_Code`,
                        `D_SLS_ORD_HDR_TYPE_STAT`.`ORD_CAT_CD` AS `Order_Category_Code`,
                        `D_SLS_ORD_HDR_TYPE_STAT`.`ORD_HDR_TYPE_STAT_KEY` AS `Order_Header_Type_Status_Key`
                      FROM edp_cdl_uat.common_dims.d_sls_ord_hdr_type_stat AS `D_SLS_ORD_HDR_TYPE_STAT`
                    ) AS `T10`
                      ON `T10`.`Order_Header_Type_Status_Key` = `Fact_Sales_Orders`.`Order_Header_Type_Status_Key`
                  )
                  left JOIN (
                    SELECT
                      `D_SLS_ORD_LINE_TYPE_STAT`.`ORD_LINE_CAT_CD` AS `Order_Line_Category_Code`,
                      `D_SLS_ORD_LINE_TYPE_STAT`.`ORD_LINE_OVERALL_STAT_CD` AS `Order_Line_Overall_Status_Code`,
                      `D_SLS_ORD_LINE_TYPE_STAT`.`ORD_LINE_TYPE_STAT_KEY` AS `Order_Line_Type_Status_Key`,
                      `D_SLS_ORD_LINE_TYPE_STAT`.`ORD_LINE_TYPE_CD` AS `Order_Line_Type_Code`
                    FROM edp_cdl_uat.common_dims.d_sls_ord_line_type_stat AS `D_SLS_ORD_LINE_TYPE_STAT`
                  ) AS `T11`
                    ON `T11`.`Order_Line_Type_Status_Key` = `Fact_Sales_Orders`.`Order_Line_Type_Status_Key`
                )
                left JOIN (
                  SELECT
                    `D_CO`.`CO_CD` AS `Company_Code`,
                    `D_CO`.`CO_KEY` AS `Company_Key`
                  FROM edp_cdl_uat.common_dims.d_company AS `D_CO`   /* was D_CO */
                ) AS `Dim_Company`
                  ON `Dim_Company`.`Company_Key` = `Fact_Sales_Orders`.`Company_Key`
              )
              left JOIN (
                SELECT
                  `D_REVNU_REPT`.`revnu_div_cd` AS `Revenue_Division`,
                  `D_REVNU_REPT`.`REVNU_REPT_KEY` AS `REVNU_REPT_KEY`
                FROM edp_cdl_uat.common_dims.d_revnu_rept AS `D_REVNU_REPT`   /* was D_REVNU_REPT */
              ) AS `Dim_Revenue_Reporting`
                ON `Dim_Revenue_Reporting`.`REVNU_REPT_KEY` = `Fact_Sales_Orders`.`Revenue_Reporting_Key`
            )
            left JOIN (
              SELECT
                `D_CUST`.`CUST_ID` AS `Sold_To_Customer_Number`,
                `D_CUST`.`CUST_KEY` AS `Customer_Key`
              FROM edp_cdl_uat.common_dims.d_customer AS `D_CUST`   /* was D_CUST */
            ) AS `Dim_Customer_Sold_To`
              ON `Dim_Customer_Sold_To`.`Customer_Key` = `Fact_Sales_Orders`.`Sold_To_Customer_Key`
          )
          left JOIN (
            SELECT
              `D_CUST`.`CUST_ID` AS `Bill_To_Customer_Number`,
              `D_CUST`.`CUST_KEY` AS `Customer_Key`
            FROM edp_cdl_uat.common_dims.d_customer AS `D_CUST`   /* was D_CUST */
          ) AS `Dim_Customer_Bill_To`
            ON `Dim_Customer_Bill_To`.`Customer_Key` = `Fact_Sales_Orders`.`Bill_To_Customer_Key`
        )
        left JOIN (
          SELECT
            `D_DT`.`DT_KEY` AS `Order_Date__YYYYMMDD_`,
            `D_DT`.`FSCL_YR_PRD_NBR` AS `Fiscal_Year_Period_Number`
          FROM edp_cdl_uat.common_dims.d_date AS `D_DT`   /* was D_DT */
        ) AS `Dim_Sales_Order_Date`
          ON `Dim_Sales_Order_Date`.`Order_Date__YYYYMMDD_` = `Fact_Sales_Orders`.`Order_Date_Key`
      )
        ON `T1`.`Sales_Order_Key` = `Fact_Sales_Orders`.`Sales_Order_Key`
      LEFT OUTER JOIN (
        SELECT
          `SDW_ERP_SKU_XREF_V`.`LKUP_KEY_01` AS `LKUP_Key_01`,
          `SDW_ERP_SKU_XREF_V`.`LKUP_KEY_02` AS `LKUP_Key_02`,
          `SDW_ERP_SKU_XREF_V`.`LKUP_VAL_01` AS `LKUP_Val_01`,
          `SDW_ERP_SKU_XREF_V`.`UPDT_TS` AS `UPDT_TS`
        FROM edp_cdl_uat.common_dims.edp_erp_sku_xref AS `SDW_ERP_SKU_XREF_V`   /* was CDW.SDW_ERP_SKU_XREF_V */
        WHERE
          lower(`SDW_ERP_SKU_XREF_V`.`LKUP_TYP_NM`) = 'sdw_to_erp_sku_xref'
    	OR lower(`SDW_ERP_SKU_XREF_V`.`LKUP_TYP_NM`) = 'SDW_TO_ERP_SKU_XREF'/* was 'SDW_TO_ERP_SKU_XREF' - EDP value is lowercase */
      ) AS `T20`
        ON `Dim_Product`.`Source_System_Code_Raw` = `T20`.`LKUP_Key_01`   /* was `Dim_Product`.`Source_System_Code` */
        AND `Dim_Product`.`Product_Number` = `T20`.`LKUP_Key_02`
      LEFT OUTER JOIN (
        SELECT
          `D_PROD_MPN_ATTRIB`.`SDW_MPN_KEY` AS `SDW_MPN_Key`,
          regexp_replace(`D_PROD_MPN_ATTRIB`.`MINOR_CD`, '\\.0+$', '') AS `Minor_Code`   /* was `D_PROD_MPN_ATTRIB`.`MINOR_CD` - strip .0 */,
          `D_PROD_MPN_ATTRIB`.`UPDT_PROC_TS` AS `UPDT_PROC_TS`
        FROM edp_cdl_uat.common_dims.d_prod_mpn_attrib AS `D_PROD_MPN_ATTRIB`   /* was CDW.D_PROD_MPN_ATTRIB */
        WHERE
          CAST(CAST(`D_PROD_MPN_ATTRIB`.`IS_ACTIVE` AS DECIMAL(10,0)) AS STRING) = '1'   /* was IS_ACTIVE = '1' AND IS_ACTIVE = '1' */
      ) AS `Dim_Product_MPN_Attribute`
        ON `T20`.`LKUP_Val_01` = `Dim_Product_MPN_Attribute`.`SDW_MPN_Key`
      LEFT OUTER JOIN (
        SELECT
          `D_PROD_GENERIC_HIER_V`.`base_01_value` AS `Hier_Base_01`,
          `D_PROD_GENERIC_HIER_V`.`level_08_name` AS `Hier_Level_08_Name`
        FROM (
          SELECT
            *
          FROM edp_cdl_uat.common_dims.vw_d_prod_generic_hier   /* was D_PROD_GENERIC_HIER_V */
        ) AS `D_PROD_GENERIC_HIER_V`
        WHERE
          `D_PROD_GENERIC_HIER_V`.`hierarchy_name` = 'GOLD_PROD_HIER'
          AND (
            `D_PROD_GENERIC_HIER_V`.`level_01_code` = '1'
            AND `D_PROD_GENERIC_HIER_V`.`hierarchy_name` = 'GOLD_PROD_HIER'
            OR NOT (
              `D_PROD_GENERIC_HIER_V`.`hierarchy_name` = 'GOLD_PROD_HIER'
            )
          )
      ) AS `T4`
        ON `Dim_Product_MPN_Attribute`.`Minor_Code` = `T4`.`Hier_Base_01`
      LEFT OUTER JOIN (
        SELECT
          `D_CURNCY_MTH_RT`.`YR_MTH_NBR` AS `Fiscal_Year_Period__YYYYMM_`,
          `D_CURNCY_MTH_RT`.`FROM_CURNCY_CD` AS `Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`TO_CURNCY_CD` AS `To_USD_Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`PMAR_RT` AS `Plan_Rate`
        FROM edp_cdl_uat.common_dims.d_curncy_mth_rt AS `D_CURNCY_MTH_RT`   /* was D_CURNCY_MTH_RT */
      ) AS `T6`
        ON `Dim_Sales_Order_Date`.`Fiscal_Year_Period_Number` = `T6`.`Fiscal_Year_Period__YYYYMM_`
        AND 'USD' = `T6`.`To_USD_Monthly_Currency_Code`
        AND 'EUR' = `T6`.`Monthly_Currency_Code`
      LEFT OUTER JOIN (
        SELECT
          `D_CURNCY_MTH_RT`.`YR_MTH_NBR` AS `Fiscal_Year_Period__YYYYMM_`,
          `D_CURNCY_MTH_RT`.`FROM_CURNCY_CD` AS `Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`TO_CURNCY_CD` AS `To_USD_Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`PMAR_RT` AS `Plan_Rate`
        FROM edp_cdl_uat.common_dims.d_curncy_mth_rt AS `D_CURNCY_MTH_RT`   /* was D_CURNCY_MTH_RT */
      ) AS `T7`
        ON `Dim_Sales_Order_Date`.`Fiscal_Year_Period_Number` = `T7`.`Fiscal_Year_Period__YYYYMM_`
        AND 'USD' = `T7`.`To_USD_Monthly_Currency_Code`
        AND 'CAD' = `T7`.`Monthly_Currency_Code`
      LEFT OUTER JOIN (
        SELECT
          `D_CURNCY_MTH_RT`.`YR_MTH_NBR` AS `Fiscal_Year_Period__YYYYMM_`,
          `D_CURNCY_MTH_RT`.`FROM_CURNCY_CD` AS `Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`TO_CURNCY_CD` AS `To_USD_Monthly_Currency_Code`,
          `D_CURNCY_MTH_RT`.`PMAR_RT` AS `Plan_Rate`
        FROM edp_cdl_uat.common_dims.d_curncy_mth_rt AS `D_CURNCY_MTH_RT`   /* was D_CURNCY_MTH_RT */
      ) AS `T8`
        ON `Dim_Sales_Order_Date`.`Fiscal_Year_Period_Number` = `T8`.`Fiscal_Year_Period__YYYYMM_`
        AND 'USD' = `T8`.`To_USD_Monthly_Currency_Code`
        AND 'GBP' = `T8`.`Monthly_Currency_Code`
      WHERE
        `T2`.`Relative_Quarter_Number` BETWEEN -27 AND 0
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` IN (
            'LCD_SYSPRO_MIAMI',
            'LCD_SYSPRO_ROCKWOOD',
            'LCD_SYSPRO_ASHFORD',
            'LED_SYSPRO_SINGAPORE',
            'LCD_SYSPRO_AUBURN'
          )
          AND (
            `T9`.`Customer_Group_Code` <> 'Y' OR `T9`.`Customer_Group_Code` IS NULL
          )
          AND (
            NOT `T10`.`Order_Overall_Status_Code` IN ('?', ' ')
            OR NOT `T11`.`Order_Line_Overall_Status_Code` IN ('?', ' ')
          )
          AND (
            `T10`.`Order_Type_Code` = 'B'
            AND NOT `T11`.`Order_Line_Type_Code` IN ('4', '7')
            OR `T10`.`Order_Type_Code` IN ('O', 'C', 'D')
          )
          OR NOT `Fact_Sales_Orders`.`Source_System_Code` IN (
            'LCD_SYSPRO_MIAMI',
            'LCD_SYSPRO_ROCKWOOD',
            'LCD_SYSPRO_ASHFORD',
            'LED_SYSPRO_SINGAPORE',
            'LCD_SYSPRO_AUBURN'
          )
        )
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` = 'AMPK'
          AND NOT `Dim_Customer_Bill_To`.`Bill_To_Customer_Number` IN ('300000', '300001', '27576', '27578', '6007')
          OR `Fact_Sales_Orders`.`Source_System_Code` <> 'AMPK'
        )
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` IN ('ISCALA_FIN')
          AND `Dim_Customer_Sold_To`.`Sold_To_Customer_Number` NOT LIKE 'INTR%'
          OR `Fact_Sales_Orders`.`Source_System_Code` <> 'ISCALA_FIN'
        )
        AND CASE
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LSB'
            AND `T10`.`Order_Type_Code` IN (
              'KB',
              'KE',
              'KL',
              'KN',
              'SD2',
              'TA',
              'ZKPR',
              'G2',
              'GA2',
              'L2',
              'RK',
              'ZLE',
              'ZSC',
              'ZSD',
              'ZSP',
              'ZSE'
            )
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'ROC'
            AND `T10`.`Order_Type_Code` IN (
              'TA',
              'OR',
              'ZREV',
              'ZRV2',
              'ZRV3',
              'ZRV4',
              'ZRV5',
              'ZRV6',
              'G2',
              'L2',
              'RE',
              'ZCR',
              'ZDR',
              'ZEC',
              'ZPM',
              'ZQC',
              'ZSM',
              'ZWTY',
              'ZSER',
              'REB',
              'ZEC',
              'ZRV6'
            )
            OR `T10`.`Order_Type_Code` = '?NA?'
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LCD_MACOLA'
            AND NOT `T10`.`Order_Type_Code` IN ('M', 'C', 'I', 'Q')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'EUASW'
            AND `T10`.`Order_Type_Code` IN ('SO', 'RS', 'DS')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'EUIBS'
            AND `T10`.`Order_Type_Code` IN ('AO', 'NO', 'WO', 'MS')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'GBL'
            AND NOT `T10`.`Order_Type_Code` IN ('KA', 'ZEC', 'ZED', 'ZRC', 'ZZHR', 'ZPA', 'ZDRC', 'KE', 'ZKC', 'ZM')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LED_BAAN'
            AND NOT `Dim_Product`.`SKU_Type_Code` IN ('4', '5')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LED_BAAN'
            AND `T10`.`Order_Type_Code` IN ('SO2', 'SE4', 'SE5', 'SRV CON', 'SR4', 'SR5')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LED_SYSPRO_SINGAPORE'
            AND `T10`.`Order_Type_Code` = 'O'
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN (
              'LED_SYSPRO_SINGAPORE',
              'LCD_SYSPRO_MIAMI',
              'LCD_SYSPRO_AUBURN',
              'LCD_SYSPRO_ROCKWOOD'
            )
            AND `T10`.`Order_Type_Code` = 'O'
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN ('AA_E1_CN', 'AA_JDE_DE', 'AA_JDE_UK', 'AA_E1_KR', 'E1_CHINA', 'E1_KOREA', 'JDE_KAN', 'JDE_HEY')
            AND `T10`.`Order_Type_Code` IN ('SO', 'SP')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LCD_SYSPRO_ASHFORD'
            AND NOT `T10`.`Order_Type_Code` IN ('MI', 'IC')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'ISCALA_RUS'
            AND NOT `T10`.`Order_Type_Code` IN ('0')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN (
              'EDW_E1',
              'AMPK',
              'EDW_ABI',
              'OXAION_LPG',
              'DDW',
              'LCD_SYSPRO_MIAMI',
              'LPD_ADJ',
              'LCD_SYSPRO_ROCKWOOD',
              'LCD_SYSPRO_AUBURN',
              'AA_OMS_US',
              'ISCALA_FIN',
              'LCD_INFOR_ROSKILDE',
              'EDW_BID',
              'EDW_GL',
              'EDW_BPD',
              'EDW_FRT',
              'EDW_GLA',
              'EDW_RST',
              'EDW_STO',
              'EDW_GTO',
              'E1LATAM',
              'LCD_INFOR_NEWPORT'
            )
          )
          THEN 'Y'
          ELSE 'N'
        END = 'Y'
        AND CASE
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LSB'
            AND NOT `T11`.`Order_Line_Category_Code` IN (
              'AGN',
              'AGX',
              'IRLB',
              'ZAGP',
              'ZAGS',
              'ZAGX',
              'ZAM',
              'ZAPS',
              'ZGNW',
              'ZLBP',
              'ZLBS',
              'ZLFX',
              'ZLOC',
              'ZLOG',
              'ZLOP',
              'ZLRA',
              'ZLRE',
              'ZRED',
              'ZREL',
              'ZTAW',
              'ZTX',
              'ZAP',
              'ZTAG',
              'AFX',
              'IRAL',
              'IRRA',
              'IRRE',
              'LAN',
              'PVN',
              'TAL',
              'ZKPN',
              'ZRIN',
              'ZTAL',
              'ZRRA',
              'ZREN',
              'ZIRL'
            )
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN (
              'LED_SYSPRO_SINGAPORE',
              'LCD_SYSPRO_MIAMI',
              'LCD_SYSPRO_AUBURN',
              'LCD_SYSPRO_ROCKWOOD'
            )
            AND `T11`.`Order_Line_Type_Code` = '1'
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LCD_MACOLA'
            AND NOT `T11`.`Order_Line_Type_Code` IN ('Q')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'GBL'
            AND (
              NOT `T11`.`Order_Line_Category_Code` IN ('FREQ', 'KEN', 'KAN', 'ZAAC', 'ZGFS', 'ZHGR', 'ZREB', 'ZRKT', 'ZTAM')
              OR `Dim_Company`.`Company_Code` = '0740'
              AND `T11`.`Order_Line_Category_Code` IN ('ZTFI', 'ZTND')
            )
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LED_SYSPRO_SINGAPORE'
            AND NOT `T11`.`Order_Line_Type_Code` IN ('6', '7', '?')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN ('AA_E1_CN', 'AA_JDE_DE', 'AA_JDE_UK', 'AA_E1_KR', 'E1_CHINA', 'E1_KOREA', 'JDE_KAN', 'JDE_HEY')
            AND NOT `T11`.`Order_Line_Category_Code` IN ('S')
          )
          THEN 'Y'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` IN (
              'EDW_E1',
              'EDW_ABI',
              'OXAION_LPG',
              'LED_SYSPRO_SINGAPORE',
              'AMPK',
              'DDW',
              'LCD_SYSPRO_ASHFORD',
              'LCD_SYSPRO_MIAMI',
              'LCD_SYSPRO_ROCKWOOD',
              'LCD_SYSPRO_AUBURN',
              'AA_OMS_US',
              'ISCALA_FIN',
              'ISCALA_RUS',
              'LPD_ADJ',
              'LCD_INFOR_ROSKILDE',
              'LCD_INFOR_NEWPORT',
              'EUASW',
              'EUIBS',
              'LED_BAAN',
              'ROC',
              'EDW_BID',
              'EDW_GL',
              'EDW_BPD',
              'EDW_FRT',
              'EDW_GLA',
              'EDW_RST',
              'EDW_STO',
              'EDW_GTO',
              'E1LATAM'
            )
          )
          THEN 'Y'
          ELSE 'N'
        END = 'Y'
        AND CASE
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'LCD_SYSPRO_ASHFORD'
            AND `Fact_Sales_Orders`.`Sales_Order_Number` <= '000000000211357'
          )
          THEN 'N'
          WHEN (
            `Fact_Sales_Orders`.`Source_System_Code` = 'ISCALA_FIN'
            AND (
              `Fact_Sales_Orders`.`Sales_Order_Number` BETWEEN '0000160000' AND '0000169999'
              OR `Fact_Sales_Orders`.`Sales_Order_Number` BETWEEN '0000170000' AND '0000179999'
              OR `Fact_Sales_Orders`.`Sales_Order_Number` BETWEEN '0000200000' AND '0000209999'
              OR `Fact_Sales_Orders`.`Sales_Order_Number` BETWEEN '1000000000' AND '1099999999'
            )
          )
          THEN 'N'
          ELSE 'Y'
        END = 'Y'
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` = 'LED_SYSPRO_SINGAPORE'
          AND `Dim_Product`.`Material_Type_Code` <> 'VND'
          OR `Fact_Sales_Orders`.`Source_System_Code` <> 'LED_SYSPRO_SINGAPORE'
        )
        AND NOT `Dim_HFM_Entity`.`HFM_Entity_Code` IN (
          'BSBrazil',
          'RSMalaysia',
          'RSMalaysiaMed',
          'RSMalaysiaOps',
          'RSMalaysiaElim',
          'RSMalaysiaHldgs',
          'RSSingaporeHoldings'
        )
        AND NOT `Dim_Revenue_Reporting`.`Revenue_Division` IN ('Not Available', 'Not Found')
        AND (
          `Fact_Sales_Orders`.`DW_Source_Code` IS NULL
          OR `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300100%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300200%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300300%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300400%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300500%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45300700%'
          AND `Fact_Sales_Orders`.`DW_Source_Code` NOT LIKE '%45309100%'
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'LSB'
          AND `T11`.`Order_Line_Category_Code` = 'ZKBT'
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'GBL'
          AND `T11`.`Order_Line_Category_Code` = 'ZWVK'
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'GBL'
          AND `T11`.`Order_Line_Category_Code` IN ('ZRAT', 'IRRE')
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'E1LATAM'
          AND `T11`.`Order_Line_Category_Code` IN ('SV', 'VR')
          AND `Dim_Product`.`GL_Class_Code` = 'SV02'
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'E1LATAM'
          AND `T10`.`Order_Type_Code` IN (
            'DE',
            'DT',
            'KZ',
            'M0',
            'MD',
            'ME',
            'MG',
            'MH',
            'MK',
            'MM',
            'QG',
            'S6',
            'S7',
            'TW',
            'UE',
            'UQ',
            'UV',
            'UW',
            'VL',
            'VZ',
            'X9',
            'XA',
            'XC',
            'XO',
            'XT',
            'XV',
            'S1',
            'CW',
            'D1',
            'D2',
            'D4',
            'D5',
            'D7',
            'D8',
            'K5',
            'K6',
            'K7',
            'K8',
            'K9',
            'KB',
            'KC',
            'KE',
            'KF',
            'KG',
            'KI',
            'KL',
            'KM',
            'KN',
            'KQ',
            'KR',
            'KV',
            'QB',
            'QD',
            'QE',
            'QF',
            'QI',
            'QL',
            'QO',
            'QP',
            'QS',
            'QX',
            'S0',
            'S5',
            'SA',
            'SB',
            'SD',
            'SE',
            'SG',
            'SH',
            'SI',
            'SY',
            'SJ',
            'SK',
            'SM',
            'SN',
            'SP',
            'SQ',
            'ST',
            'SU',
            'SX',
            'TO',
            'V3',
            'V4',
            'V5',
            'V6',
            'V7',
            'V9',
            'VA',
            'VB',
            'VC',
            'VE',
            'VF',
            'VG',
            'VH',
            'VY',
            'VJ',
            'VP',
            'VQ',
            'VT',
            'VU',
            'VV',
            'VW',
            'XX',
            'YB'
          )
        )
        AND `T4`.`Hier_Level_08_Name` IN ('LPD', 'LPE', 'LED', 'BID', 'BPG', 'BPD', 'SUD')
        AND `T1`.`Transaction_Date_Key` <= CAST(DATE_FORMAT(CURRENT_TIMESTAMP() - INTERVAL '1' DAY, 'yyyyMMdd') AS BIGINT)
        AND `T1`.`Source_Systems_Code` IN (
			'GBL',
			'E1_CHINA',
			'E1_KOREA',
			'JDE_KAN',
			'JDE_HEY',
			'LED_BAAN',
			'ISCALA_FIN',
			'ISCALA_RUS',
			'LSB',
			'EDW_E1',
			'ROC',
			'DDW',
			'LCD_INFOR_ROSKILDE',
			'LCD_MACOLA',
			'LCD_SYSPRO_ROCKWOOD',
			'LCD_SYSPRO_MIAMI',
			'LCD_SYSPRO_AUBURN',
			'LCD_SYSPRO_ASHFORD',
			'OXAION_LPG',
			'AMPK',
			'PRMS_RFD',
			'LCD_INFOR_NEWPORT',
			'LED_SYSPRO_SINGAPORE',
			'E1LATAM',
			'EDW_ABI',
			'EDW_AFFY',
			'EDW_AR',
			'EDW_BID',
			'EDW_BPD',
			'EDW_BR',
			'EDW_CL',
			'EDW_E1LATAM',
			'EDW_GL',
			'EDW_MD',
			'EDW_NA',
			'EDW_SH',
			'EDW_FRT',
			'EDW_GLA',
			'EDW_GTO',
			'EDW_RST',
			'EDW_STO',
			'LPD_ADJ',
			'E1LATAM',
			'PRO',
			'SDG_HANA',
			'EDW_BIO_SCI_EU'    
        )
        AND `Fact_Sales_Orders`.`Source_System_Code` IN (
			'GBL',
			'E1_CHINA',
			'E1_KOREA',
			'JDE_KAN',
			'JDE_HEY',
			'LED_BAAN',
			'ISCALA_FIN',
			'ISCALA_RUS',
			'LSB',
			'ROC',
			'LCD_INFOR_ROSKILDE',
			'LCD_MACOLA',
			'LCD_SYSPRO_ROCKWOOD',
			'LCD_SYSPRO_MIAMI',
			'LCD_SYSPRO_AUBURN',
			'LCD_SYSPRO_ASHFORD',
			'OXAION_LPG',
			'AMPK',
			'PRMS_RFD',
			'LCD_INFOR_NEWPORT',
			'LED_SYSPRO_SINGAPORE',
			'E1LATAM',
			'EDW_ABI',
			'EDW_AFFY',
			'EDW_AR',
			'EDW_BID',
			'EDW_BPD',
			'EDW_BR',
			'EDW_CL',
			'EDW_E1',
			'EDW_E1LATAM',
			'EDW_GL',
			'EDW_MD',
			'EDW_NA',
			'EDW_SH',
			'EDW_FRT',
			'EDW_GLA',
			'EDW_GTO',
			'EDW_RST',
			'EDW_STO',
			'LPD_ADJ',
			'E1LATAM',
			'EDW_BIO_SCI_EU'
        )
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` IN ('GBL', 'LSB')
          AND `T10`.`Order_Category_Code` <> 'B'
          OR `T10`.`Order_Category_Code` IS NULL
          OR NOT `Fact_Sales_Orders`.`Source_System_Code` IN ('GBL', 'LSB')
        )
        AND (
          `Fact_Sales_Orders`.`Source_System_Code` = 'ISCALA_RUS'
          AND `T10`.`Order_Type_Code` <> '0'
          OR `Fact_Sales_Orders`.`Source_System_Code` <> 'ISCALA_RUS'
        )
        AND NOT (
          `Fact_Sales_Orders`.`Source_System_Code` = 'LCD_MACOLA'
          AND `T10`.`Order_Type_Code` = 'Q'
        )
      GROUP BY
        `T1`.`Sales_Order_Change_Key`,
        `T2`.`Relative_Quarter_Number`,
        `T1`.`Transaction_Date_Key`,
        `T1`.`Source_Systems_Code`,
        `T1`.`Sales_Order_Number`,
        `T1`.`Sales_Order_Line_Number`,
        `T1`.`Sales_Order_Key`,
        `T20`.`UPDT_TS`, 
        `T20`.`LKUP_Val_01`,
        `Dim_Product_MPN_Attribute`.`UPDT_PROC_TS`,
        CASE
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'E1LATAM',
            'EDW_ABI',
            'EDW_BID',
            'EDW_BPD',
            'EDW_E1',
            'EDW_FRT',
            'EDW_GL',
            'EDW_GLA',
            'EDW_GTO',
            'EDW_RST',
            'EDW_STO',
    	      'GBL_gbl|0010|PLANT',     --   'GBL_201',
            'GBL_gbl|0011|PLANT',    --    'GBL_202',
            'GBL_gbl|0013|PLANT',    --    'GBL_203',
            'GBL_gbl|0020|PLANT',    --    'GBL_204',
            'GBL_gbl|0021|PLANT',    --    'GBL_205',
            'GBL_gbl|0025|PLANT',    --    'GBL_206',
            'GBL_gbl|0030|PLANT',    --    'GBL_208',
            'GBL_gbl|0040|PLANT',    --    'GBL_209',
            'GBL_gbl|0050|PLANT',    --    'GBL_210',
            'GBL_gbl|0060|PLANT',    --    'GBL_211',
            'GBL_gbl|0070|PLANT',    --    'GBL_212',
            'GBL_gbl|0071|PLANT',    --    'GBL_213',
            'GBL_gbl|0075|PLANT',    --    'GBL_167422',
            'GBL_gbl|0080|PLANT',    --    'GBL_304',
            'GBL_gbl|0081|PLANT',    --    'GBL_305',
            'GBL_gbl|0400|PLANT',    --    'GBL_216',
            'GBL_gbl|0410|PLANT',    --    'GBL_217',
            'GBL_gbl|0700|PLANT',    --    'GBL_219',
            'GBL_gbl|0750|PLANT',    --    'GBL_220',
            'GBL_gbl|0800|PLANT',    --    'GBL_307',
            'LCD_MACOLA',
            'LCD_SYSPRO_AUBURN',
            'LCD_SYSPRO_MIAMI',
            'LCD_SYSPRO_ROCKWOOD',
            'LED_BAAN',
            'LPD_ADJ',
            'ROC'
          )
          THEN 'AMER'
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'AMPK',
            'GBL_gbl|2001|PLANT',  -- 'GBL_258',
            'GBL_gbl|2011|PLANT',  -- 'GBL_260',
            'GBL_gbl|2012|PLANT',  -- 'GBL_261',
            'GBL_gbl|2018|PLANT',  -- 'GBL_262',
            'GBL_gbl|2019|PLANT',  -- 'GBL_263',
            'GBL_gbl|2030|PLANT',  -- 'GBL_265',
            'GBL_gbl|2031|PLANT',  -- 'GBL_266',
            'GBL_gbl|2040|PLANT',  -- 'GBL_267',
            'GBL_gbl|2041|PLANT',  -- 'GBL_268',
            'GBL_gbl|2042|PLANT',  -- 'GBL_269',
            'GBL_gbl|2043|PLANT',  -- 'GBL_270',
            'GBL_gbl|2044|PLANT',  -- 'GBL_271',
            'GBL_gbl|2045|PLANT',  -- 'GBL_272',
            'GBL_gbl|2046|PLANT',  -- 'GBL_273',
            'GBL_gbl|2047|PLANT',  -- 'GBL_274',
            'GBL_gbl|2048|PLANT',  -- 'GBL_275',
            'GBL_gbl|2049|PLANT',  -- 'GBL_276',
            'GBL_gbl|2050|PLANT',  -- 'GBL_277',
            'GBL_gbl|2060|PLANT',  -- 'GBL_278',
            'GBL_gbl|2070|PLANT',  -- 'GBL_279',
            'GBL_gbl|2080|PLANT',  -- 'GBL_280',
            'GBL_gbl|2081|PLANT',  -- 'GBL_281',
            'GBL_gbl|2082|PLANT',  -- 'GBL_282',
            'GBL_gbl|2100|PLANT',  -- 'GBL_283',
            'GBL_gbl|2102|PLANT',  -- 'GBL_284',
            'GBL_gbl|2104|PLANT',  -- 'GBL_285',
            'GBL_gbl|2120|PLANT',  -- 'GBL_286',
            'GBL_gbl|2122|PLANT',  -- 'GBL_287',
            'GBL_gbl|2124|PLANT',  -- 'GBL_288',
            'GBL_gbl|2126|PLANT',  -- 'GBL_289',
            'GBL_gbl|2128|PLANT',  -- 'GBL_290',
            'GBL_gbl|2130|PLANT',  -- 'GBL_291',
            'GBL_gbl|2132|PLANT',  -- 'GBL_292',
            'GBL_gbl|2134|PLANT',  -- 'GBL_293',
            'GBL_gbl|2136|PLANT',  -- 'GBL_294',
            'GBL_gbl|2138|PLANT',  -- 'GBL_295',
            'GBL_gbl|2140|PLANT',  -- 'GBL_296',
            'GBL_gbl|2142|PLANT',  -- 'GBL_2420',
            'GBL_gbl|2144|PLANT',  -- 'GBL_2421',
            'GBL_gbl|2146|PLANT',  -- 'GBL_2463',
            'GBL_gbl|2148|PLANT',  -- 'GBL_3121',
            'GBL_gbl|2150|PLANT',  -- 'GBL_37370',
            'GBL_gbl|2151|PLANT',  -- 'GBL_37371',
            'GBL_gbl|2152|PLANT',  -- 'GBL_37372',
            'GBL_gbl|2153|PLANT',  -- 'GBL_37373',
            'GBL_gbl|2154|PLANT',  -- 'GBL_37374',
            'GBL_gbl|2155|PLANT',  -- 'GBL_37375',
            'GBL_gbl|2156|PLANT',  -- 'GBL_37376',
            'GBL_gbl|2157|PLANT',  -- 'GBL_37377',
            'GBL_gbl|2158|PLANT',  -- 'GBL_37378',
            'GBL_gbl|2159|PLANT',  -- 'GBL_37379',
            'GBL_gbl|2160|PLANT',  -- 'GBL_37380',
            'GBL_gbl|2161|PLANT',  -- 'GBL_40224',
            'GBL_gbl|2180|PLANT',  -- 'GBL_297',
            'GBL_gbl|2182|PLANT',  -- 'GBL_298',
            'GBL_gbl|2183|PLANT',  -- 'GBL_43618',
            'GBL_gbl|2184|PLANT',  -- 'GBL_299',
            'GBL_gbl|2186|PLANT',  -- 'GBL_300',
            'GBL_gbl|2188|PLANT',  -- 'GBL_3222',
            'GBL_gbl|2191|PLANT',  -- 'GBL_3162',
            'GBL_gbl|2192|PLANT',  -- 'GBL_3163',
            'GBL_gbl|2194|PLANT',  -- 'GBL_37387',
            'GBL_0',
            'LED_SYSPRO_SINGAPORE',
            'E1_CHINA',
            'E1_KOREA'
          )
          THEN 'APAC'
          WHEN CASE
            WHEN (
              `T1`.`Source_Systems_Code` = 'GBL'
            )
            THEN CASE
              WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
              THEN NULL
              ELSE NULLIF(
                CONCAT(
                  COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                  '_',
                  COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
                ),
                ''
              )
            END
            ELSE `T1`.`Source_Systems_Code`
          END IN (
            'GBL_gbl|1001|PLANT',  -- 'GBL_223',
            'GBL_gbl|1002|PLANT',  -- 'GBL_224',
            'GBL_gbl|1020|PLANT',  -- 'GBL_225',
            'GBL_gbl|1030|PLANT',  -- 'GBL_226',
            'GBL_gbl|1080|PLANT',  -- 'GBL_162223',
            'GBL_gbl|1100|PLANT',  -- 'GBL_228',
            'GBL_gbl|1110|PLANT',  -- 'GBL_229',
            'GBL_gbl|1120|PLANT',  -- 'GBL_230',
            'GBL_gbl|1150|PLANT',  -- 'GBL_231',
            'GBL_gbl|1151|PLANT',  -- 'GBL_232',
            'GBL_gbl|1152|PLANT',  -- 'GBL_233',
            'GBL_gbl|1200|PLANT',  -- 'GBL_238',
            'GBL_gbl|1210|PLANT',  -- 'GBL_239',
            'GBL_gbl|1212|PLANT',  -- 'GBL_240',
            'GBL_gbl|1213|PLANT',  -- 'GBL_151682',
            'GBL_gbl|1220|PLANT',  -- 'GBL_241',
            'GBL_gbl|1300|PLANT',  -- 'GBL_242',
            'GBL_gbl|1310|PLANT',  -- 'GBL_243',
            'GBL_gbl|1320|PLANT',  -- 'GBL_244',
            'GBL_gbl|1400|PLANT',  -- 'GBL_245',
            'GBL_gbl|1520|PLANT',  -- 'GBL_247',
            'GBL_gbl|1530|PLANT',  -- 'GBL_248',
            'GBL_gbl|1600|PLANT',  -- 'GBL_251',
            'GBL_gbl|1610|PLANT',  -- 'GBL_252',
            'GBL_gbl|1710|PLANT',  -- 'GBL_255',
            'GBL_gbl|1800|PLANT',  -- 'GBL_256',
            'GBL_gbl|1820|PLANT',  -- 'GBL_151049',
            'GBL_gbl|1830|PLANT',  -- 'GBL_151050',
            'GBL_gbl|1900|PLANT',  -- 'GBL_257',
            'GBL_gbl|2091|PLANT',  -- 'GBL_149663',
            'GBL_gbl|2880|PLANT',  -- 'GBL_160742',
            'GBL_gbl|2900|PLANT',  -- 'GBL_1522',
            'GBL_gbl|2910|PLANT',  -- 'GBL_143486',
            'GBL_gbl|2930|PLANT',  -- 'GBL_151707',
            'GBL_gbl|2960|PLANT',  -- 'GBL_151683',
            'GBL_gbl|2980|PLANT',  -- 'GBL_160743',
            'GBL_gbl|3000|PLANT',  -- 'GBL_3242',
            'GBL_gbl|3900|PLANT',  -- 'GBL_165990',
            'GBL_gbl|5000|PLANT',  -- 'GBL_302',
            'GBL_gbl|IN21|PLANT',  -- 'GBL_4261',
            'GBL_gbl|IN22|PLANT',  -- 'GBL_37388',
            'GBL_gbl|IN23|PLANT',  -- 'GBL_40225',
            'GBL_gbl|IN24|PLANT',  -- 'GBL_40226',
            'GBL_gbl|IN25|PLANT',  -- 'GBL_40227',
            'GBL_gbl|IN26|PLANT',  -- 'GBL_40228',
            'GBL_gbl|IN27|PLANT',  -- 'GBL_40229',
            'GBL_gbl|IN28|PLANT',  -- 'GBL_40230',
            'ISCALA_FIN',
            'ISCALA_RUS',
            'LCD_INFOR_NEWPORT',
            'LCD_INFOR_ROSKILDE',
            'LCD_SYSPRO_ASHFORD',
            'LSB',
            'OXAION_LPG',
            'JDE_KAN',
            'JDE_HEY'
          )
          THEN 'EMEA'
          ELSE 'Not Mapped'
        END,
        `T4`.`Hier_Level_08_Name`,
        CASE
          WHEN `T1`.`Source_Systems_Code` = 'GBL'
          THEN CASE
            WHEN `T1`.`Source_Systems_Code` IS NULL OR `Fact_Sales_Orders`.`Plant_Key` IS NULL
            THEN NULL
            ELSE NULLIF(
              CONCAT(
                COALESCE(CAST(`T1`.`Source_Systems_Code` AS STRING), ''),
                '_',
                COALESCE(CAST(`Fact_Sales_Orders`.`Plant_Key` AS STRING), '')
              ),
              ''
            )
          END
          ELSE `T1`.`Source_Systems_Code`
        END,
        `Fact_Sales_Orders`.`Plant_Key`
    ) AS `SO_Change`
    LEFT OUTER JOIN (
      SELECT DISTINCT
        `SQL1`.`SLS_ORD_CHNG_KEY` AS `SLS_ORD_CHNG_KEY`,
        NULL AS `CRT_PROC_ID`,
        `SQL1`.`rec_crt_ts` AS `CRT_TS`,
        NULL AS `UPDT_PROC_ID`,
        `SQL1`.`rec_updt_ts` AS `UPDT_TS`,
        `SQL1`.`src_sys_updt_ts` AS `SRC_SYS_UPDT_TS`
      FROM (
        SELECT
          *
        FROM edp_cdl_uat.base.f_sls_ord_chng   /* was f_sls_ord_chng */
      ) AS `SQL1`
    ) AS `f_sls_ord_chng`
      ON `SO_Change`.`Sales_Order_Change_Key` = `f_sls_ord_chng`.`SLS_ORD_CHNG_KEY`
    WHERE
      CASE
        WHEN COALESCE(
          CAST(`f_sls_ord_chng`.`UPDT_TS` AS TIMESTAMP),
          cast('1900-01-01T00:00:00.000+00:00' as timestamp)
        ) IS NULL
        OR COALESCE(
          CAST(`SO_Change`.`SKU_XREF_UPDT_TS` AS TIMESTAMP),
          cast('1900-01-01T00:00:00.000+00:00' as timestamp)
        ) IS NULL
        OR COALESCE(
          CAST(`SO_Change`.`MPN_ATTRIB_UPDT_PROC_TS` AS TIMESTAMP),
          cast('1900-01-01T00:00:00.000+00:00' as timestamp)
        ) IS NULL
        THEN NULL
        ELSE GREATEST(
          COALESCE(
            CAST(`f_sls_ord_chng`.`UPDT_TS` AS TIMESTAMP),
            cast('1900-01-01T00:00:00.000+00:00' as timestamp)
          ),
          COALESCE(
            CAST(`SO_Change`.`SKU_XREF_UPDT_TS` AS TIMESTAMP),
            cast('1900-01-01T00:00:00.000+00:00' as timestamp)
          ),
          COALESCE(
            CAST(`SO_Change`.`MPN_ATTRIB_UPDT_PROC_TS` AS TIMESTAMP),
            cast('1900-01-01T00:00:00.000+00:00' as timestamp)
          )
        )
      END >= CURRENT_TIMESTAMP() - INTERVAL '2560' DAYS
    GROUP BY
      `SO_Change`.`Sales_Order_Change_Key`,
      `SO_Change`.`c2`,
      `SO_Change`.`Transaction_Date__YYYYMMDD_`,
      `SO_Change`.`Source_Systems_Code`,
      `SO_Change`.`Sales_Order_Number`,
      `SO_Change`.`Sales_Order_Line_Number`,
      `SO_Change`.`Sales_Order_Key`,
      `SO_Change`.`Regional_Filter1`,
      `SO_Change`.`HSKU`,
      `SO_Change`.`c20`,
      `SO_Change`.`SKU_XREF_UPDT_TS`,
      `SO_Change`.`MPN_ATTRIB_UPDT_PROC_TS`,
      --`f_sls_ord_chng`.`CRT_PROC_ID`,
      `f_sls_ord_chng`.`CRT_TS`,
      --`f_sls_ord_chng`.`UPDT_PROC_ID`,
      `f_sls_ord_chng`.`UPDT_TS`,
      `f_sls_ord_chng`.`SRC_SYS_UPDT_TS`
  ) u
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY u.`Sales_Order_Change_Key`
    ORDER BY u.`incrmntl_updt_ts` DESC NULLS LAST,
             u.`Gold_Product_Hierarchy_Division` DESC NULLS LAST,
             u.`HSKU` DESC NULLS LAST,
             u.`UPDT_TS` DESC NULLS LAST,
             u.`SRC_SYS_UPDT_TS` DESC NULLS LAST
  ) = 1
) AS lift