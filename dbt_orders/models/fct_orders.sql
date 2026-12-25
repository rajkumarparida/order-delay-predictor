select
    *,
    date_trunc('month', order_purchase_timestamp) as order_month,
    datediff(to_date(order_delivered_customer_date),
             to_date(order_estimated_delivery_date)) as delay_days
from {{ source('orders', 'gold_orders') }}