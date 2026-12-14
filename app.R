# FA Request Tracker - Shiny app (phase 3 starter)
# Run:  shiny::runApp()   (from the project root)

library(shiny)
library(DT)
library(dplyr)
source("R/db.R")

con <- db_connect()
onStop(function() dbDisconnect(con))

ui <- fluidPage(
  titlePanel("FA Request Tracker"),
  sidebarLayout(
    sidebarPanel(width = 3,
      selectInput("status", "Status", multiple = TRUE,
                  choices = c("Open", "In Progress", "On Hold", "Completed", "Cancelled"),
                  selected = c("Open", "In Progress", "On Hold")),
      selectInput("priority", "Priority", multiple = TRUE,
                  choices = c("Low", "Normal", "High", "Urgent"),
                  selected = c("Low", "Normal", "High", "Urgent")),
      hr(),
      h4("Update selected request"),
      selectInput("new_status", NULL,
                  choices = c("Open", "In Progress", "On Hold", "Completed", "Cancelled")),
      actionButton("save", "Save status", class = "btn-primary")
    ),
    mainPanel(width = 9,
      fluidRow(
        column(4, wellPanel(h5("Open jobs"),      h3(textOutput("n_open")))),
        column(4, wellPanel(h5("Urgent pending"), h3(textOutput("n_urgent")))),
        column(4, wellPanel(h5("Avg turnaround"), h3(textOutput("avg_tat"))))
      ),
      DTOutput("table")
    )
  )
)

server <- function(input, output, session) {
  # reactiveVal: bump it to force data to reload after a save
  refresh <- reactiveVal(0)

  all_requests <- reactive({
    refresh()                       # dependency -> re-runs when refresh changes
    get_requests(con)
  })

  filtered <- reactive({
    all_requests() |>
      filter(status %in% input$status, priority %in% input$priority)
  })

  output$n_open   <- renderText(sum(all_requests()$status %in% c("Open", "In Progress", "On Hold")))
  output$n_urgent <- renderText(sum(all_requests()$priority == "Urgent" &
                                    !all_requests()$status %in% c("Completed", "Cancelled")))
  output$avg_tat  <- renderText({
    d <- all_requests() |> filter(status == "Completed")
    paste(round(mean(d$turnaround_days), 1), "days")
  })

  output$table <- renderDT({
    datatable(filtered() |> select(-request_id),
              selection = "single", rownames = FALSE,
              options = list(pageLength = 15))
  })

  observeEvent(input$save, {
    row <- input$table_rows_selected
    if (is.null(row)) {
      showNotification("Select a request in the table first.", type = "warning")
      return()
    }
    id <- filtered()$request_id[row]
    update_status(con, id, input$new_status)
    refresh(refresh() + 1)
    showNotification("Status updated.", type = "message")
  })
}

shinyApp(ui, server)
