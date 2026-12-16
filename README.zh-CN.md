# STAT 605 · 统计计算作品集

**Yongrun Huang** · University of Wisconsin–Madison · 2026 年秋季 · [English](README.md)

| 项目 | 方法 | 主要结果 |
| --- | --- | --- |
| [星系光谱匹配](#从含噪光谱中识别-cb58) | 用 R 实现滑动窗口搜索，用 HTCondor 并行处理光谱 | 已知目标在 100 条光谱中的排名从第 32 名升至第 3 名 |
| [纽约 Citi Bike](#纽约-citi-bike-骑行行为)<br>**最佳可视化** | 用 R 按骑行次数加权，比较会员和临时用户的骑行行为 | 临时用户平均每趟多骑 7.82 分钟，起终点平均距离仅多出 0.25 公里 |
| [麦迪逊机场航班延误](#麦迪逊机场航班延误) | 用 Bash 和 Slurm 并行处理 22 年的航班记录 | 周六平均起飞延误最短，为 3.42 分钟，周四最长，为 6.45 分钟 |

## 从含噪光谱中识别 cB58

100 条含噪光谱中有一条来自星系 cB58。为了找出它，我沿每条观测光谱逐点移动长为 2,181 个采样点的模板，记录每条光谱与模板的最小距离，再按距离从小到大排序。

已知的 cB58 光谱有 3,833 个采样点。对整条光谱做标准化时，窗口外的 1,652 个点也会影响均值和标准差。我先改变距离指标，再调整标准化范围，分别观察排名变化。

| 距离指标 | 计算均值和标准差的范围 | 已知 cB58 的排名 |
| --- | --- | ---: |
| 曼哈顿距离 | 整条观测光谱 | 第 32 名 |
| 欧氏距离 | 整条观测光谱 | 第 4 名 |
| 欧氏距离 | 每个候选窗口 | **第 3 名** |

[实验设计与观察](spectra/validation/hw2.Rmd) · [R 算法](spectra/validation/hw2.R) · [验证结果](spectra/validation/hw2.csv)

### 并行搜索 2,459 个数据包

我在 UW–Madison 的高通量计算中心（CHTC）先用单个任务试跑，再测试 5 个并行任务。全量搜索时，HTCondor 为每个数据包分配一个任务。**2,459 个任务全部成功**，含排队时间共耗时 **23 分 39 秒**，累计使用 **399.1 CPU 小时**。

我用 Bash 合并结果，保留距离最小的 100 条光谱。对排名前 10 的光谱，我按记录的偏移量重新截取片段，复算距离并与搜索结果核对。

![全量搜索中排名第二的候选光谱为蓝线，cB58 模板为红线](spectra/cb58-alignment.png)

排名第二的光谱偏移 1,767 个采样点后，第 240 个点附近的宽谷和第 400、650 个点附近的两个窄谷都与模板对齐。右半段有几处尖锐的波谷只出现在模板中。

[搜索代码](spectra/search/hw4.R) · [HTCondor 配置](spectra/search/hw4.sub) · [合并排序](spectra/search/hw4merge.sh) · [前 100 名](spectra/search/hw4best100.csv) · [对齐验证](spectra/search/hw4.Rmd) · [运行日志](spectra/search/hw4.log)

## 纽约 Citi Bike 骑行行为

我们小组分析了 2024–2025 年纽约 Citi Bike 的 **89,775,559 次骑行**。我负责比较会员和临时用户的骑行行为。数据按月份、用户类型以及工作日和周末划分，共 96 组。我先按用户类型汇总骑行时长和起终点距离，再分别除以该类用户的总骑行次数，让每次骑行的权重相同。

| 用户类型 | 骑行次数 | 占比 | 平均时长 | 起终点平均距离 |
| --- | ---: | ---: | ---: | ---: |
| 会员 | 73,349,683 | 81.7% | 11.17 分钟 | 1.96 公里 |
| 临时用户 | 16,425,876 | 18.3% | 18.99 分钟 | 2.21 公里 |

临时用户的平均骑行时长比会员多 **70%**，起终点的平均距离多 **13%**。这里用起终点坐标计算距离。如果骑完回到出发点，无论沿途骑了多远，记录的起终点距离都是零。

![2024 至 2025 年会员与临时用户逐月的骑行量，蓝线为工作日，橙线为周末](citi-bike/monthly-rides.png)

2025 年 8 月，临时用户的骑行量是当年 2 月的 **6.0 倍**，会员为 **2.2 倍**。

### 展示获奖与课程反馈

在全班同学的展示互评中，我们小组的 *Citi Bike Usage* 获评**最佳可视化**，共有三个项目入选。

- **授课教师 John Gillett** 肯定了图表呈现的用户差异、工作日与周末的骑行规律和季节变化。他也赞赏我们解释了为什么骑回原站的行程会被记为零距离。
- **助教 Ming Pei** 认为，**临时用户平均骑行 19.0 分钟，会员平均骑行 11.2 分钟**，这组数字直观地呈现了两类用户的差异。助教还建议同时报告中位数，看看少数超长行程对平均值有多大影响。

[项目报告](citi-bike/report.pdf) · [展示稿第 10–14 页](citi-bike/slides.pdf) · [Kaggle 版 R 脚本](citi-bike/members_vs_casuals.R) · [月度数据](citi-bike/monthly_group_summary.csv) · [团队仓库](https://github.com/AdelaYan/stat405-group01-project)

<details>
<summary>用基础 R 复算两类用户的骑行差异</summary>

在仓库根目录运行以下代码，直接读取月度数据。

```r
rides <- read.csv("citi-bike/monthly_group_summary.csv")
totals <- aggregate(cbind(n, sum_duration_min, sum_distance_km) ~ member_casual,
                    data = rides, FUN = sum)
with(totals, data.frame(
  rider = member_casual,
  trips = n,
  share_pct = round(100 * n / sum(n), 1),
  minutes = round(sum_duration_min / n, 2),
  endpoint_km = round(sum_distance_km / n, 2)
))
```

</details>

## 麦迪逊机场航班延误

我用 Slurm 任务数组筛选从麦迪逊机场（MSN）出发的航班，1987–2008 年每年分配一个任务。通过 `afterok` 设置依赖，22 个任务全部成功后才启动汇总。我合并各年的记录，排除延误时间缺失的航班，再用 R 按星期计算平均起飞延误。

| 平均起飞延误 | 周一 | 周二 | 周三 | 周四 | 周五 | 周六 | 周日 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 分钟 | 6.10 | 5.05 | 5.29 | **6.45** | 6.28 | **3.42** | 5.13 |

[任务依赖](flights/submit.sh) · [按年筛选](flights/jobArray.sh) · [分组计算](flights/summarize.sh) · [延误结果](flights/delays.txt)

[其他练习](exercises)包括分布式词频统计、并行查找最小值、Bash 正则表达式和 R 单样本 t 检验。
