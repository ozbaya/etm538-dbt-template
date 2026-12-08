-- One row per order line item. Grain: order_id + order_item_id.
-- order_id is a degenerate dimension: it identifies the order but has no table of its own.
-- purchase_date_key and delivered_date_key both join to dim_date (one dimension, two roles).
select
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,
    d.customer_key,
    c.customer_unique_id,
    o.order_status,
    o.order_purchase_timestamp,
    {{ date_key('o.order_purchase_timestamp') }} as purchase_date_key,
    {{ date_key('o.order_delivered_customer_date') }} as delivered_date_key,
    p.category_name as product_category,
    i.price,
    i.freight_value
from {{ ref('stg_order_items') }} as i
join {{ ref('stg_orders') }} as o on i.order_id = o.order_id
join {{ ref('stg_customers') }} as c on o.customer_id = c.customer_id
left join {{ ref('stg_products') }} as p on i.product_id = p.product_id
left join {{ ref('dim_customer') }} as d
    on c.customer_unique_id = d.customer_unique_id
    and o.order_purchase_timestamp >= d.valid_from
    and (d.valid_to is null or o.order_purchase_timestamp < d.valid_to)
