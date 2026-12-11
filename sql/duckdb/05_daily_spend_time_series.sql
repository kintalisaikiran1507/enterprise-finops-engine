WITH daily_service_spend AS(
	SELECT
		CAST(DATE_TRUNC('day', TRY_CAST(ChargePeriodStart AS TIMESTAMP))AS DATE) AS usage_date,
		ProviderName,
		ServiceName,
		ROUND(SUM(COALESCE(ListCost,0)),2) AS daily_list_cost,
		ROUND(SUM(COALESCE(EffectiveCost,0)),2) AS daily_effective_cost

	FROM read_parquet('~/finops-lab/FOCUS-Sample-Data/focus_billing.parquet')
	WHERE Chargecategory='Usage'
	GROUP BY usage_date,ProviderName,ServiceName
)

SELECT
	usage_date,
	ProviderName,
	ServiceName,
	daily_list_cost,
	daily_effective_cost,
	ROUND((1.0-(daily_effective_cost/NULLIF(daily_list_cost,0)))*100,2) AS daily_esr_pct

FROM daily_service_spend
ORDER BY usage_date DESC , daily_effective_cost DESC
LIMIT 20;
