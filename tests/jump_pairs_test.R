# From the repository root, run Rscript --vanilla tests/jump_pairs_test.R
# Only the two station checks and base R are needed.
source("services/check/jumps_tx.R")
source("services/check/jumps_tn.R")
write_header <- function(filename, header, metadata) writeLines(header, filename)

check_pairs <- function(tx, tn, tx.rows, tn.rows, threshold = 20) {
  station <- tempfile()
  output <- tempfile()
  days <- seq_along(tx)
  write.table(cbind(2020, 1, days, 0, tx, tn), station, na = "-99.9",
              row.names = FALSE, col.names = FALSE)
  jumps_tx(station, output, NULL, threshold)
  jumps_tn(station, output, NULL, threshold)

  check_file <- function(tag, expected) {
    lines <- readLines(paste0(output, "_", tolower(tag), "_jumps.csv"))
    stopifnot(identical(lines[2], paste0("Date,", tag)))
    stopifnot(identical(lines[-(1:2)], expected))
    stopifnot(grepl(paste0(">= ", threshold), lines[1], fixed = TRUE))
  }
  check_file("TX", tx.rows)
  check_file("TN", tn.rows)
}

# A spike and its return are two jumps, even if their magnitudes match.
check_pairs(c(15, 35, 15), c(10, 30, 10),
            c("2020-1-1,15", "2020-1-2,35"), c("2020-1-1,10", "2020-1-2,30"))
# Each variable has its own dates. Keep the first observation of each pair.
check_pairs(c(29, 28, 4), c(22, 0, 1), "2020-1-2,28", "2020-1-1,22")
# Do not bridge a missing observation. Respect the configured threshold.
check_pairs(c(12, NA, 42, 36), c(7, NA, 27, 22), "2020-1-3,42", '"NO LARGE TN JUMPS FOUND"', 6)
check_pairs(c(16, 35.9), c(11, 30.9), '"NO LARGE TX JUMPS FOUND"', '"NO LARGE TN JUMPS FOUND"')
