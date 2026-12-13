rm(list=ls())
# Name: Yongrun Huang

library(FITSio)

standardize <- function(x) {
  (x - mean(x)) / sd(x)
}

# Search all possible starting positions
find_best_match <- function(target_z, noisy_z) {
  n <- length(target_z)
  n_positions <- length(noisy_z) - n + 1
  distances <- numeric(n_positions)

    for (i in seq_len(n_positions)) {
      segment <- noisy_z[i:(i + n - 1)]

      if (sd(segment) == 0) {
        distances[i] <- Inf
        next
      }

      segment <- standardize(segment)
      distances[i] <- sqrt(sum((target_z - segment)^2))
    }

  best_i <- which.min(distances)

  c(distance = distances[best_i], i = best_i)
}
 
target <- readFrameFromFITS("cB58_Lyman_break.fit")
target_z <- standardize(target$FLUX)

# Check the method on the known noisy cB58 spectrum
noisy <- readFrameFromFITS("data/spec-1353-53083-0579.fits")
noisy_z <- standardize(noisy$flux)

test_match <- find_best_match(target_z, noisy_z)
print(test_match)

files <- list.files("data", pattern = "\\.fits$", full.names = TRUE)
stopifnot(length(files) == 100)

# Prepare one row for each spectrum
results <- data.frame(
  distance = rep(NA_real_, length(files)),
  spectrumID = basename(files),
  i = rep(NA_integer_, length(files))
)

for (k in seq_along(files)) {
  spectrum <- readFrameFromFITS(files[k])
  spectrum_z <- standardize(spectrum$flux)

  stopifnot(
    length(spectrum_z) >= length(target_z),
    all(is.finite(spectrum_z))
  )

  match_result <- find_best_match(target_z, spectrum_z)

  results$distance[k] <- match_result["distance"]
  results$i[k] <- as.integer(match_result["i"]) - 1L

  cat("Finished", k, "of", length(files), "\n")
}

results <- results[order(results$distance), ]
rownames(results) <- NULL

# Write 100 data rows
write.table(
  results,
  file = "hw2.csv",
  sep = ",",
  row.names = FALSE,
  col.names = FALSE,
  quote = FALSE
)

print(head(results, 3))

known_rank <- which(
  results$spectrumID == "spec-1353-53083-0579.fits"
)

cat("Known cB58 rank:", known_rank, "\n")
