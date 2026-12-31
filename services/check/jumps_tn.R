jumps_tn <- function(station, output, metadata, temp_change_threshold) {
  filena = paste(output, '_tn_jumps.csv', sep = '')
  datos <- read.table(station, col.names = c("year", "month", "day", "pc", "tx", "tn"), na.strings = '-99.9')
  diftn <- abs(round(diff(datos$tn, lag = 1, differences = 1), digits = 1))
  # Each difference belongs to the first row of its pair. Equal adjacent
  # differences are separate jumps. which() skips pairs with missing values.
  jumps <- datos[which(diftn >= temp_change_threshold), ]
  write_header(filena, paste0("Dates where the absolute change in TN to the next day is >= ", temp_change_threshold, " degrees."), metadata)
  write.table(cbind("Date", "TN"), sep = ",", append = TRUE, file = filena, quote = FALSE, row.names = FALSE, col.names = FALSE)
  if (nrow(jumps) == 0) {
    write.table("NO LARGE TN JUMPS FOUND", sep = ",", file = filena, append = TRUE, row.names = FALSE, col.names = FALSE)
  } else {
    date.tmp <- paste(jumps$year, jumps$month, jumps$day, sep = "-")
    write.table(cbind(date.tmp, jumps$tn), sep = ",", append = TRUE, file = filena, quote = FALSE, row.names = FALSE, col.names = FALSE)
  }
}
