args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) {
  cat("usage: Rscript hw4.R <template spectrum> <data directory>\n")
  quit(status = 1L)
}

library(FITSio)
template_file <- args[1]
data_dir <- args[2]
stopifnot(file.exists(template_file), dir.exists(data_dir))

standardize <- function(x) {
  (x - mean(x)) / sd(x)
}

# Standardize each window separately before measuring its distance to the template.
find_best_match <- function(target_z, spectrum_z) {
  n <- length(target_z)
  n_positions <- length(spectrum_z) - n + 1L
  distances <- rep(Inf, n_positions)
  for (i in seq_len(n_positions)) {
    segment <- spectrum_z[i:(i + n - 1L)]
    if (sd(segment) == 0) next
    segment <- standardize(segment)
    distances[i] <- sqrt(sum((target_z - segment)^2))
  }
  best_i <- which.min(distances)
  c(distance = distances[best_i], i = best_i)
}

target <- readFrameFromFITS(template_file)
stopifnot(length(target$FLUX) >= 2L, all(is.finite(target$FLUX)),
          sd(target$FLUX) > 0)
target_z <- standardize(target$FLUX)

files <- sort(list.files(data_dir, pattern = "\\.fits$", full.names = TRUE))
if (length(files) == 0L) stop("No .fits files found in: ", data_dir)

limit <- Sys.getenv("HW4_MAX_SPECTRA", unset = "")
if (nzchar(limit)) {
  if (!grepl("^[1-9][0-9]*$", limit)) stop("Invalid HW4_MAX_SPECTRA")
  limit <- as.numeric(limit)
  if (!is.finite(limit)) stop("Invalid HW4_MAX_SPECTRA")
  files <- head(files, min(limit, length(files)))
}

results <- data.frame(
  distance = rep(NA_real_, length(files)),
  spectrumID = basename(files),
  i = rep(NA_integer_, length(files))
)

start_time <- proc.time()["elapsed"]
for (k in seq_along(files)) {
  cat("Processing", k, "of", length(files), basename(files[k]), "\n")
  spectrum <- readFrameFromFITS(files[k])
  flux <- spectrum$flux
  if (length(flux) < length(target_z) || !all(is.finite(flux))) {
    results$distance[k] <- Inf
    results$i[k] <- NA_integer_
    reason <- if (length(flux) < length(target_z)) "flux shorter than template" else "non-finite flux values"
    cat("Unmatchable spectrum:", basename(files[k]), "-", reason, "\n")
    next
  }
  if (sd(flux) == 0) {
    # A constant spectrum has no valid alignment.
    results$distance[k] <- Inf
    results$i[k] <- NA_integer_
    cat("Unmatchable constant spectrum:", basename(files[k]), "\n")
    next
  }
  spectrum_z <- standardize(flux)
  match_result <- find_best_match(target_z, spectrum_z)
  if (!is.finite(match_result["distance"])) {
    results$distance[k] <- Inf
    results$i[k] <- NA_integer_
    cat("Unmatchable spectrum:", basename(files[k]), "- no valid alignment\n")
    next
  }
  results$distance[k] <- match_result["distance"]
  # Convert the R index to a zero-based offset.
  results$i[k] <- as.integer(match_result["i"]) - 1L
}

results <- results[order(results$distance), ]
output_file <- paste0(basename(normalizePath(data_dir)), ".csv")
write.table(results, file = output_file, sep = ",",
            row.names = FALSE, col.names = FALSE, quote = FALSE)
cat("Wrote", nrow(results), "rows to", output_file, "\n")
cat("Search elapsed seconds:", proc.time()["elapsed"] - start_time, "\n")
print(head(results, 3))
