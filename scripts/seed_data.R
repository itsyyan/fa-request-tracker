# Creates data/fa_tracker.sqlite and fills it with FAKE data.
# Run from the project root:  Rscript scripts/seed_data.R

source("R/db.R")
set.seed(42)

dir.create("data", showWarnings = FALSE)
if (file.exists(DB_PATH)) file.remove(DB_PATH)
con <- db_connect()

# 1. Create tables from schema.sql (split on ';' and run each statement)
schema <- paste(readLines("sql/schema.sql"), collapse = "\n")
stmts  <- trimws(strsplit(schema, ";")[[1]])
stmts  <- stmts[nchar(gsub("--[^\n]*", "", stmts)) > 0]
for (s in stmts) dbExecute(con, s)

# 2. Analysts
analysts <- data.frame(
  name        = c("Analyst A", "Analyst B", "Analyst C", "Analyst D", "Analyst E"),
  skill_level = c(5, 4, 3, 3, 2),
  shift       = c("Day", "Day", "Day", "Night", "Night")
)
dbWriteTable(con, "analysts", analysts, append = TRUE)

# 3. Requests
n <- 120
created <- Sys.Date() - sample(0:180, n, replace = TRUE)
status  <- sample(c("Open", "In Progress", "On Hold", "Completed", "Cancelled"),
                  n, replace = TRUE, prob = c(.15, .2, .05, .55, .05))
done    <- status == "Completed"
completed <- rep(NA_character_, n)
completed[done] <- as.character(pmin(created[done] + sample(1:21, sum(done), TRUE),
                                     Sys.Date()))
requests <- data.frame(
  request_no   = sprintf("FA-%s-%04d", format(created, "%Y"), seq_len(n)),
  requester    = sample(c("Engineer 1", "Engineer 2", "Engineer 3", "Engineer 4"), n, TRUE),
  department   = sample(c("Process", "Product", "Customer Quality", "Reliability"), n, TRUE),
  failure_mode = sample(c("Leakage", "Open", "Short", "Contamination", "Parametric"), n, TRUE),
  priority     = sample(c("Low", "Normal", "High", "Urgent"), n, TRUE, prob = c(.2, .5, .2, .1)),
  status       = status,
  analyst_id   = ifelse(status == "Open", NA, sample(1:5, n, TRUE)),
  created_at   = as.character(created),
  completed_at = completed
)
dbWriteTable(con, "requests", requests, append = TRUE)

# 4. Samples (1-3 per request)
ids <- dbGetQuery(con, "SELECT request_id FROM requests")$request_id
per <- sample(1:3, length(ids), TRUE)
samples <- data.frame(
  request_id = rep(ids, per),
  lot_id     = sprintf("LOT%05d", sample(10000:99999, sum(per), TRUE)),
  wafer_no   = sample(1:25, sum(per), TRUE),
  technique  = sample(c("SEM", "FIB", "Optical", "EMMI"), sum(per), TRUE)
)
dbWriteTable(con, "samples", samples, append = TRUE)

cat("Seeded:", nrow(analysts), "analysts,", n, "requests,", nrow(samples), "samples\n")
dbDisconnect(con)
