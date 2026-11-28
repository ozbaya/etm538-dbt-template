select
    p.product_id,
    p.product_category_name as category_name_portuguese,
    coalesce(t.product_category_name_english, p.product_category_name, 'unknown') as category_name
from {{ source('olist_bronze', 'products') }} as p
left join {{ source('olist_bronze', 'product_category_name_translation') }} as t
    on p.product_category_name = t.product_category_name
