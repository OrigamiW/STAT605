# Locate the monthly summary in the Kaggle inputs.
files <- list.files(
  "/kaggle/input",
  pattern = "^monthly_group_summary\\.csv$",
  recursive = TRUE,
  full.names = TRUE
)

if (length(files) == 0) {
  stop("找不到 monthly_group_summary.csv，请检查它是否已添加到当前 Notebook 的 Input。")
}
if (length(files) > 1) {
  stop("找到多份同名 CSV，请只保留一份作为当前 Notebook 的输入。")
}

rides <- read.csv(files[1])
cat("读取成功：", nrow(rides), "行，月份从",
    min(rides$year_month), "到", max(rides$year_month), "\n\n")

# Pool totals by rider type before computing per-trip averages.
totals <- aggregate(
  cbind(n, sum_duration_min, sum_distance_km) ~ member_casual,
  data = rides,
  FUN = sum
)

result <- data.frame(
  rider_type = totals$member_casual,
  trips = totals$n,
  share_pct = round(100 * totals$n / sum(totals$n), 1),
  mean_duration_min = round(totals$sum_duration_min / totals$n, 2),
  mean_start_to_end_km = round(totals$sum_distance_km / totals$n, 2)
)

result <- result[match(c("member", "casual"), result$rider_type), ]
print(result, row.names = FALSE)

write.csv(result, "/kaggle/working/members_vs_casuals.csv", row.names = FALSE)
