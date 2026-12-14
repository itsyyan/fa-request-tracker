# Phase 2 practice: same questions answered with SQL and with dplyr.
# Run line by line in RStudio/Positron and compare the results.

library(dplyr)
source("R/db.R")
con <- db_connect()

# --- SQL way ---------------------------------------------------------------
dbGetQuery(con, "
  SELECT status, COUNT(*) AS n FROM requests GROUP BY status ORDER BY n DESC")

# --- dplyr way (same answer) ----------------------------------------------
reqs <- get_requests(con)
reqs |> count(status, sort = TRUE)

# Average turnaround per analyst (completed only)
reqs |>
  filter(status == "Completed") |>
  group_by(analyst) |>
  summarise(jobs = n(), avg_days = round(mean(turnaround_days), 1)) |>
  arrange(avg_days)

# TODO for you:
# 1. Which failure mode has the longest average turnaround?
# 2. How many Urgent requests are still not Completed?
# 3. Write question 2 in SQL too, and check both give the same number.

dbDisconnect(con)
