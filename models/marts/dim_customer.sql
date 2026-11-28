-- SCD Type 2 dimension of OBSERVED customer location.
-- Olist doesn't record address changes. A new row starts when a customer's order ships
-- to a ZIP code prefix different from the one on their previous order, so a gift sent
-- to another city also starts a new row.
with customer_orders as (
    select
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        c.zip_code_prefix,
        c.customer_city,
        c.customer_state
    from {{ ref('stg_orders') }} as o
    join {{ ref('stg_customers') }} as c on o.customer_id = c.customer_id
),

with_previous as (
    select
        *,
        lag(zip_code_prefix) over (
            partition by customer_unique_id
            order by order_purchase_timestamp, order_id
        ) as previous_zip_code_prefix
    from customer_orders
),

location_changes as (
    select *
    from with_previous
    where previous_zip_code_prefix is null
        or previous_zip_code_prefix <> zip_code_prefix
)

select
    cast(md5(concat_ws('|', customer_unique_id, order_id)) as string) as customer_key,
    customer_unique_id,
    zip_code_prefix as observed_zip_code_prefix,
    customer_city as observed_city,
    customer_state as observed_state,
    order_purchase_timestamp as valid_from,
    lead(order_purchase_timestamp) over (
        partition by customer_unique_id
        order by order_purchase_timestamp, order_id
    ) as valid_to,
    lead(order_id) over (
        partition by customer_unique_id
        order by order_purchase_timestamp, order_id
    ) is null as is_current
from location_changes
