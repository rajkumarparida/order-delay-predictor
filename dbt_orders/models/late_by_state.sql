select
    customer_state,
    count(*) as total_orders,
    sum(is_late) as late_orders,
    round(100 * avg(is_late), 2) as late_percent
from {{ ref('fct_orders') }}
group by customer_state