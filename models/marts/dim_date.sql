-- One row per calendar day. Olist orders run from 2016 to 2018; the range adds
-- margin for estimated delivery dates. In the course this model is provided in the
-- starter files; students design how the facts use it.
with days as (
    select explode(sequence(to_date('2016-01-01'), to_date('2019-12-31'), interval 1 day)) as date_day
)

select
    {{ date_key('date_day') }} as date_key,
    date_day,
    year(date_day) as calendar_year,
    quarter(date_day) as calendar_quarter,
    month(date_day) as month_number,
    date_format(date_day, 'MMMM') as month_name,
    date_format(date_day, 'yyyy-MM') as year_month,
    dayofweek(date_day) as day_of_week_number,
    date_format(date_day, 'EEEE') as day_name,
    dayofweek(date_day) in (1, 7) as is_weekend
from days
