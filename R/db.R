# Database helpers -------------------------------------------------------
library(DBI)
library(RSQLite)

DB_PATH <- file.path("data", "fa_tracker.sqlite")

db_connect <- function(path = DB_PATH) {
  con <- dbConnect(RSQLite::SQLite(), path)
  dbExecute(con, "PRAGMA foreign_keys = ON;")
  con
}

# Requests joined with analyst name, plus turnaround days for completed ones
get_requests <- function(con) {
  dbGetQuery(con, "
    SELECT r.request_id, r.request_no, r.requester, r.department,
           r.failure_mode, r.priority, r.status,
           a.name AS analyst, r.created_at, r.completed_at,
           CAST(julianday(r.completed_at) - julianday(r.created_at) AS INTEGER)
             AS turnaround_days
    FROM requests r
    LEFT JOIN analysts a ON a.analyst_id = r.analyst_id
    ORDER BY r.created_at DESC
  ")
}

get_analysts <- function(con) {
  dbGetQuery(con, "SELECT analyst_id, name FROM analysts ORDER BY name")
}

# Parameterised query (the ? placeholders) protects against SQL injection
update_status <- function(con, request_id, new_status) {
  completed <- if (new_status == "Completed") as.character(Sys.Date()) else NA
  dbExecute(con,
    "UPDATE requests SET status = ?, completed_at = ? WHERE request_id = ?",
    params = list(new_status, completed, request_id))
}
