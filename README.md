# STAT 605 · Statistical Computing Portfolio

**Yongrun Huang** · University of Wisconsin–Madison · Fall 2026 · [中文版](README.zh-CN.md)

| Project | Method | Key finding |
| --- | --- | --- |
| [Galaxy spectra](#finding-cb58-in-noisy-spectra) | Sliding-window search in R, distributed with HTCondor | The known cB58 spectrum rose from 32nd to 3rd out of 100 |
| [NYC Citi Bike](#citi-bike-trips-by-rider-type)<br>**Best Visualizations** | Trip-weighted means by rider type in R | Casual trips averaged 7.82 minutes longer, with endpoints only 0.25 km farther apart |
| [Flight delays](#departure-delays-in-madison) | Parallel processing of 22 yearly files with Bash and Slurm | Average departure delay ranged from 3.42 minutes on Saturdays to 6.45 on Thursdays |

## Finding cB58 in noisy spectra

One of the 100 noisy spectra in my test set came from the galaxy cB58. To find it, I slid a 2,181-sample template along each spectrum, one sample at a time. I ranked the spectra by their smallest distance to the template.

The cB58 observation contained 3,833 samples. Standardizing the full spectrum let 1,652 samples outside each window affect the comparison. I changed one factor at a time to see how the distance metric and the choice of samples affected the rank.

| Distance metric | Standardization scope | Rank of cB58 |
| --- | --- | ---: |
| Manhattan | Whole observation | 32 |
| Euclidean | Whole observation | 4 |
| Euclidean | Each candidate window | **3** |

[Experiment notes](spectra/validation/hw2.Rmd) · [R implementation](spectra/validation/hw2.R) · [Validation results](spectra/validation/hw2.csv)

### Scaling the search to 2,459 archives

I tested the search with one job, then five, at UW–Madison’s Center for High Throughput Computing (CHTC). For the full run, HTCondor processed one archive per job. All **2,459 jobs** finished successfully in **23 minutes 39 seconds**, including queue time. Together they used **399.1 CPU hours**.

I merged the results in Bash and kept the 100 closest matches. For the top ten, I used the saved offsets to reconstruct each alignment and checked its distance against the search result.

![The second-closest candidate in the full search in blue, aligned with the red cB58 template](spectra/cb58-alignment.png)

Shifting the second-ranked spectrum by 1,767 samples aligned its broad trough near sample 240 and two narrower dips near 400 and 650 with the template. Several sharp dips on the right appear only in the template.

[Search code](spectra/search/hw4.R) · [HTCondor configuration](spectra/search/hw4.sub) · [Merge script](spectra/search/hw4merge.sh) · [Top 100](spectra/search/hw4best100.csv) · [Alignment checks](spectra/search/hw4.Rmd) · [Job log](spectra/search/hw4.log)

## Citi Bike trips by rider type

Our team analyzed **89,775,559 Citi Bike trips** in New York City in 2024 and 2025. I compared members with casual riders using 96 groups of trips covering 24 months, two rider types, and weekdays versus weekends. I divided total minutes and total endpoint distance by the trip count for each rider type so that every ride carried the same weight.

| Rider type | Trips | Share | Mean duration | Mean distance between endpoints |
| --- | ---: | ---: | ---: | ---: |
| Member | 73,349,683 | 81.7% | 11.17 min | 1.96 km |
| Casual | 16,425,876 | 18.3% | 18.99 min | 2.21 km |

Casual trips lasted **70% longer** on average, while their endpoints were **13% farther apart**. A ride that ends where it starts has an endpoint distance of zero, regardless of the route.

![Monthly trips for members and casual riders, split by weekday and weekend, from January 2024 to December 2025](citi-bike/monthly-rides.png)

From February to August 2025, monthly trip counts rose by a factor of **6.0** for casual riders and **2.2** for members.

### Presentation and feedback

Our team’s *Citi Bike Usage* presentation was one of three selected for **Best Visualizations** in the class peer review.

- **Instructor John Gillett** highlighted how our charts showed differences by rider type, day of the week and season. He also valued our explanation of why a round trip can show zero distance.
- **Teaching assistant Ming Pei** singled out the difference in average trip duration, **19.0 minutes for casual riders and 11.2 for members**. Pei suggested reporting medians alongside the means to show how much unusually long rides affect the comparison.

[Project report](citi-bike/report.pdf) · [Slides 10–14](citi-bike/slides.pdf) · [R script for Kaggle](citi-bike/members_vs_casuals.R) · [Monthly data](citi-bike/monthly_group_summary.csv) · [Team repository](https://github.com/AdelaYan/stat405-group01-project)

<details>
<summary>Reproduce the rider comparison with base R</summary>

Run this from the repository root using the included monthly data.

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

## Departure delays in Madison

I used a Slurm array to extract flights departing from Madison, Wisconsin (MSN), with one task per year from 1987 to 2008. The `afterok` dependency started the summary job once all 22 tasks had succeeded. I pooled the records and calculated the mean departure delay for each day of the week in R, excluding missing values.

| Mean departure delay | Mon | Tue | Wed | Thu | Fri | Sat | Sun |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Minutes | 6.10 | 5.05 | 5.29 | **6.45** | 6.28 | **3.42** | 5.13 |

[Task dependencies](flights/submit.sh) · [Yearly extraction](flights/jobArray.sh) · [Aggregation](flights/summarize.sh) · [Results](flights/delays.txt)

[Additional exercises](exercises) cover distributed word counts, parallel reductions, Bash pattern matching and a one-sample t-test in R.
