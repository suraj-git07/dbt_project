SELECT
    *
FROM
    {{ ref('bronze_sales') }}
WHERE
    sales_amount < 0 AND net_amount < 0