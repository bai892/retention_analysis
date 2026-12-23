from urllib.parse import quote_plus
from sqlalchemy import create_engine
import pandas as pd
import matplotlib.pyplot as plt
plt.rcParams['font.sans-serif'] = ['SimHei', 'Microsoft YaHei']
plt.rcParams['axes.unicode_minus'] = False
password = quote_plus('密码')
df = pd.read_csv(r'D:/deepseek-harness/default-workspace/mooccubex_sample/mooccubex_events.csv')
engine = create_engine(f'mysql+pymysql://root:{password}@127.0.0.1:3306/new_schema?charset=utf8mb4')
##df.to_sql('mooccubex_events_fast', engine, if_exists='replace', index=False, chunksize=5000)


##从 MySQL 查每个用户的答题数
sql_cnt = """
select user_id, count(*) as cnt
from mooccubex_events_fast
group by user_id
"""
df_cnt = pd.read_sql(sql_cnt, engine)
##算均值和中位数，画参考线
median_cnt = df_cnt['cnt'].median()
mean_cnt = df_cnt['cnt'].mean()
##画直方图
plt.figure(figsize=(8, 4.5))
plt.hist(df_cnt['cnt'], bins=200, color='#4C72B0', edgecolor='black', alpha=0.8)
plt.xlim(0, 500)   # X轴只显示 0 到 500，把极端长尾截掉
plt.xticks(range(0, 501, 20))
plt.axvline(median_cnt, color='green', linestyle='--', linewidth=2, label=f'中位数 = {median_cnt:.0f}')
plt.axvline(mean_cnt, color='red', linestyle='--', linewidth=2, label=f'平均数 = {mean_cnt:.2f}')
plt.title('图1：每人答题数分布（右偏长尾）')
plt.xlabel('每人答题数')
plt.ylabel('用户数')
plt.legend()
plt.tight_layout()
plt.savefig(r'C:\Users\白玉琦\Desktop\fig1_user_events_dist.png', dpi=150)
plt.show()
# ========== 图2：每日 DAU 趋势 + 7日滚动平均 ==========
sql_dau = """
select date, count(distinct user_id) as dau
from mooccubex_events_fast
group by date
order by date
"""
df_dau = pd.read_sql(sql_dau, engine)
df_dau['date'] = pd.to_datetime(df_dau['date'])

# 7日滚动平均，平滑单日抖动
df_dau['dau_7d'] = df_dau['dau'].rolling(7, min_periods=1).mean()

plt.figure(figsize=(10, 4.5))
plt.plot(df_dau['date'], df_dau['dau'], alpha=0.35, color='steelblue', label='每日 DAU')
plt.plot(df_dau['date'], df_dau['dau_7d'], color='red', linewidth=2, label='7日滚动均值')

plt.title('图2：每日活跃用户数（DAU）趋势')
plt.xlabel('日期')
plt.ylabel('DAU')
plt.legend()
plt.tight_layout()
plt.savefig(r'C:\Users\白玉琦\Desktop\fig2_dau_trend.png', dpi=150)
plt.show()