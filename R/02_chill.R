###############################################################################
# 02_chill.R
# Chill accumulation at the field site, both seasons (Table 1 and Fig. 1).
#
# Input: data/raw/chill_map_hourly_2024-26.xlsx, sheet "Y1&2 Multi-Model".
#   Hourly air temperature logged at the UADA Fruit Research Station, Clarksville,
#   AR (Observant C3+ telemetry), with cumulative chill under four models already
#   computed in the workbook columns:
#     MW  Modified Weinberger: hours from 0 to 7.2 C, from the first hour <= -2.2 C
#     YC  Yazzetti and Clark (2001): hours below 7 C, from the first hour <= -2.2 C
#     MR  Modified Richardson: Utah chill units (Richardson et al. 1974)
#     WK  Warmund and Krumme (2005): hours from 0 to 9.1 C (weighted), from the
#         first hour <= -2.2 C
#
# MW (the model used throughout the analysis) and YC are RECOMPUTED here from the
# hourly temperatures, and the script stops if either disagrees with the workbook.
# MR and WK are taken from the workbook as given (comparison only).
#
# Outputs
#   results/chill_hourly.csv      hourly temperature and the four cumulative models
#   results/chill_daily.csv       daily mean / min / max temperature and end-of-day
#                                 cumulative chill (drawn in Fig. 1)
#   results/collection_chill.csv  chill at 0800 HR on each collection date (Table 1)
###############################################################################

H <- suppressMessages(read_excel(PATH$chill, sheet = "Y1&2 Multi-Model",
                                 skip = 3, col_names = FALSE))

## Column positions in the workbook (counted from 1).
##   Season 1 (2024-25): A datetime, C temp (C), F MW, G YC, H MR, I WK
##   Season 2 (2025-26): K datetime, M temp (C), U MW, R YC, S MR, T WK
COLS <- list(Y1 = c(dt = 1,  C = 3,  MW = 6,  YC = 7,  MR = 8,  WK = 9),
             Y2 = c(dt = 11, C = 13, MW = 21, YC = 18, MR = 19, WK = 20))

read_season <- function(code) {
  k <- COLS[[code]]
  x <- data.frame(season = code,
                  datetime = as.POSIXct(H[[k["dt"]]], tz = "UTC"),
                  temp_C = suppressWarnings(as.numeric(H[[k["C"]]])),
                  MW = suppressWarnings(as.numeric(H[[k["MW"]]])),
                  YC = suppressWarnings(as.numeric(H[[k["YC"]]])),
                  MR = suppressWarnings(as.numeric(H[[k["MR"]]])),
                  WK = suppressWarnings(as.numeric(H[[k["WK"]]])))
  x[!is.na(x$datetime) & !is.na(x$temp_C), ]
}

## ---- recompute the Modified Weinberger and Yazzetti and Clark models ---------
## Accumulation starts at the first hour at or below -2.2 C (the chilling
## inception of Warmund and Krumme 2005): 0100 HR 3 Dec 2024 and 0500 HR 30 Nov 2025.
check_models <- function(x) {
  start <- which(x$temp_C <= -2.2)[1]
  after <- seq_len(nrow(x)) >= start
  mw <- cumsum(after & x$temp_C >= 0 & x$temp_C <= 7.2)
  yc <- cumsum(after & x$temp_C < 7)
  if (any(abs(mw - x$MW) > 1e-9) || any(abs(yc - x$YC) > 1e-9))
    stop("Chill recomputed from the hourly temperatures does not match the workbook ",
         "for season ", x$season[1], ". Check the workbook before going on.", call. = FALSE)
  message("  ", x$season[1], ": chilling inception ", format(x$datetime[start], "%d %b %Y %H:%M"),
          "; MW and YC recomputed from hourly data agree with the workbook")
  x
}
hourly <- rbind(check_models(read_season("Y1")), check_models(read_season("Y2")))
write_out(transform(hourly, datetime = format(datetime, "%Y-%m-%d %H:%M")), "chill_hourly.csv")

## ---- daily summary for Fig. 1 ---------------------------------------------------
## Temperature: mean, minimum and maximum of the hourly readings in each calendar
## day. Chill: the cumulative value at the end of the day (its daily maximum).
hourly$date <- as.Date(hourly$datetime)
daily <- do.call(rbind, lapply(split(hourly, list(hourly$season, hourly$date), drop = TRUE),
  function(z) data.frame(season = z$season[1], date = z$date[1],
                         t_mean = mean(z$temp_C), t_min = min(z$temp_C), t_max = max(z$temp_C),
                         MW = max(z$MW), YC = max(z$YC), MR = max(z$MR), WK = max(z$WK))))
daily <- daily[order(daily$season, daily$date), ]
write_out(daily, "chill_daily.csv")

## ---- chill at each collection (Table 1) -------------------------------------
## Cuttings were collected at about 0800 HR, so chill is read at 08:00 on each date.
coll <- do.call(rbind, lapply(c("Y1", "Y2"), function(code) {
  x <- hourly[hourly$season == code, ]
  do.call(rbind, lapply(seq_along(COLLECTION[[code]]), function(i) {
    t8 <- as.POSIXct(paste(COLLECTION[[code]][i], "08:00:00"), tz = "UTC")
    r  <- x[x$datetime == t8, ][1, ]
    data.frame(season = code, collection = i, date = COLLECTION[[code]][i],
               MW = r$MW, YC = r$YC, MR = r$MR, WK = r$WK)
  }))
}))
## The analysis uses the MW values in 00_setup.R; stop if they are not these.
for (code in c("Y1", "Y2"))
  if (!identical(as.numeric(coll$MW[coll$season == code]), as.numeric(CHILL[[code]])))
    stop("MW chill at collection does not match CHILL$", code, " in 00_setup.R", call. = FALSE)
write_out(coll, "collection_chill.csv")
