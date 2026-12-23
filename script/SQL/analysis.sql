select * from mooccubex_events_fast
limit 20;
select count(*) from  mooccubex_events_fast
group by is_correct;
select distinct event_type from mooccubex_events_fast;
select 
count(*) as "行为数量",
count(*)-count("user_id") as "空缺用户数量",
count(distinct user_id ) as "用户数量",
count(*)-count("event_time") as "行为时间缺失数量",
min(date) as first_date,
max(date) as last_date
 from mooccubex_events_fast;
 select count(*) - count(distinct `log_id`) as 重复行数 from mooccubex_events_fast;
 with user_events_cnt as (
  select user_id, count(*) as cnt
  from mooccubex_events_fast
  group by user_id
),
ordered as (
  select
    user_id,
    cnt,
    count(*) over () as total,
    row_number() over (order by cnt desc) as rn
  from user_events_cnt
)
 select 
 min(cnt) as 最小值,
 max(cnt) as 最大值,
 avg(cnt) as 平均数,
 avg(case 
 when rn in (floor((total+1)/2),ceil((total+1)/2))
 then cnt
 end) as 中位数
 from 
 ordered;
 select sum(
 case 
 when rn<=1993*0.1
 then cnt
 else 0
 end)/sum(cnt) as 前10用户刷题比例
 from (
  select
    cnt,
    count(*) over () as total,
    row_number() over (order by cnt desc) as rn
  from (
    select user_id, count(*) as cnt
    from mooccubex_events_fast
    group by user_id
  ) as user_events_cnt
) as ordered;
select date,count(distinct user_id) as DAU
from mooccubex_events_fast
group by date
order by date;
-- 漏斗分析
select
sum(case when sum_events>=1 then 1 else 0 end) as 首日作答人数,
sum(case when day0_cnt>=5 and sum_events>=1 then 1 else 0 end) as 首日活跃,
sum(case when day0_cnt>=5 and active_days>=2 then 1 else 0 end) as 二次回访,
sum(case when day0_cnt>=5 and active_days>=5 then 1 else 0 end) as 形成习惯,
sum(case when day0_cnt>=5 and active_days>=5 and max_user_day>=14 then 1 else 0 end) as 长期留存
from 
(select user_id,
count(*) as sum_events,
count(distinct user_day_index) as active_days,
sum(case when user_day_index=0 then 1 else 0 end) as day0_cnt,
max(user_day_index) as max_user_day
from mooccubex_events_fast
group by user_id) as t;
-- 全体留存
with user_days as (
  select distinct user_id, user_day_index
  from mooccubex_events_fast
)
select
  count(distinct user_id) as 总用户数,
  count(distinct case when user_day_index = 1 then user_id end) as d1_users,
  count(distinct case when user_day_index = 7 then user_id end) as d7_users,
  count(distinct case when user_day_index = 30 then user_id end) as d30_users,
  round(count(distinct case when user_day_index = 1 then user_id end) / count(distinct user_id), 4) as d1_留存率,
  round(count(distinct case when user_day_index = 7 then user_id end) / count(distinct user_id), 4) as d7_留存率,
  round(count(distinct case when user_day_index = 30 then user_id end) / count(distinct user_id), 4) as d30_留存率
from user_days;
with user_days as (
  select distinct user_id, user_day_index
  from mooccubex_events_fast
),
valid_users as (
  select user_id
  from mooccubex_events_fast
  group by user_id
  having sum(case when user_day_index = 0 then 1 else 0 end) >= 5
)
select
  count(distinct u.user_id) as 用户数,
  round(count(distinct case when u.user_day_index = 1 then u.user_id end) / count(distinct u.user_id), 4) as d1留存,
  round(count(distinct case when u.user_day_index = 7 then u.user_id end) / count(distinct u.user_id), 4) as d7留存,
  round(count(distinct case when u.user_day_index = 30 then u.user_id end) / count(distinct u.user_id), 4) as d30留存
from user_days u
join valid_users v on u.user_id = v.user_id;
-- 首日题量大于等于5留存
with user_days as (
  select distinct user_id, user_day_index
  from mooccubex_events_fast
),
valid_users as (
  select user_id
  from mooccubex_events_fast
  group by user_id
  having sum(case when user_day_index = 0 then 1 else 0 end) >= 5
)
select
  count(distinct u.user_id) as 用户数,
  round(count(distinct case when u.user_day_index = 1 then u.user_id end) / count(distinct u.user_id), 4) as d1留存,
  round(count(distinct case when u.user_day_index = 7 then u.user_id end) / count(distinct u.user_id), 4) as d7留存,
  round(count(distinct case when u.user_day_index = 30 then u.user_id end) / count(distinct u.user_id), 4) as d30留存
from user_days u
join valid_users v on u.user_id = v.user_id;
-- 首日题量小于5留存
with user_days as (
  select distinct user_id, user_day_index
  from mooccubex_events_fast
),
valid_users as (
  select user_id
  from mooccubex_events_fast
  group by user_id
  having sum(case when user_day_index = 0 then 1 else 0 end) < 5
)
select
  count(distinct u.user_id) as 用户数,
  round(count(distinct case when u.user_day_index = 1 then u.user_id end) / count(distinct u.user_id), 4) as d1留存,
  round(count(distinct case when u.user_day_index = 7 then u.user_id end) / count(distinct u.user_id), 4) as d7留存,
  round(count(distinct case when u.user_day_index = 30 then u.user_id end) / count(distinct u.user_id), 4) as d30留存
from user_days u
join valid_users v on u.user_id = v.user_id;






