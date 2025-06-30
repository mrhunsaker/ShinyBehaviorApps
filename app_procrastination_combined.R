# Combined Procrastination App Module (y-axis toggle 60/120 min)
procrastinationAppUI <- function(id) {
  ns <- NS(id)
  tagList(
    fluidPage(
      tags$main(
        role = "main",
        verticalLayout(
          titlePanel(
            div("Procrastination Tracking", role = "heading", "aria-level" = "1")
          ),
          tags$div(
            role = "region",
            "aria-label" = "Y-axis Maximum Selection",
            radioButtons(
              ns("yaxis"),
              "Y-axis Maximum (minutes):",
              choices = c("60 min" = 60, "120 min" = 120),
              selected = 60,
              inline = TRUE
            )
          ),
          tags$label("Paste CSV Data Below (columns: Session,Date,Condition,Total):", `for` = ns("csv_data")),
          textAreaInput(ns("csv_data"), label = "Paste CSV Data for Procrastination", rows = 10, placeholder = "Session,Date,Condition,Total\n1,2023-01-01,pre,30\n2,2023-01-02,pre,25\n..."),
          actionButton(ns("load_data"), "Load Data", "aria-label" = "Load Data"),
          tags$div(
            role = "region",
            "aria-label" = "Procrastination Plot",
            htmltools::tagQuery(
              plotOutput(ns("plot"), width = "100%")
            )$find("img")$addAttrs("aria-labelledby" = ns("plot_desc"))$all(),
            tags$h3(id = ns("coinPlotHeading"), "Procrastination Plot")
          ),
          tags$div(
            id = ns("plot_desc"),
            tabindex = "0",
            class = "well",
            style = "margin-top: 1em;",
            "aria-live" = "polite",
            "aria-label" = "Plot Description",
            uiOutput(ns("plot_vi"))
          ),
          br(),
          downloadButton(ns("downloadPlot"), label = "Download Plot", "aria-label" = "Download Plot as PDF")
        )
      )
    )
  )
}


procrastinationAppServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    library(dplyr)

    # Reactive value to store parsed data
    user_data <- reactiveVal(NULL)



    # Generate VI() description for accessibility
    output$plot_vi <- renderUI({
      dat <- user_data()
      req(!is.null(dat), nrow(dat) > 0)
      # Use VI() from BrailleR for description
      # If BrailleR is not installed, fallback to summary
      desc <- tryCatch({
        if (requireNamespace("BrailleR", quietly = TRUE)) {
          capture.output(BrailleR::VI(dat))
        } else {
          capture.output(summary(dat))
        }
      }, error = function(e) "No description available.")
      tags$pre(paste(desc, collapse = "\n"))
    })
  })
}
