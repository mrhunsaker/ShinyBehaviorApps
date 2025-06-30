# Combined Elopements App Module (Duration/Count Toggle)

elopementsAppUI <- function(id) {
  ns <- NS(id)
  tagList(
    fluidPage(
      tags$main(
        role = "main",
        verticalLayout(
          titlePanel(
            div("Elopements Tracking", role = "heading", "aria-level" = "1")
          ),
          tags$div(
            role = "region",
            "aria-label" = "Elopement Metric Selection",
            radioButtons(
              ns("type"),
              "Elopement Metric:",
              choices = c("Duration (min)" = "duration", "Count" = "count"),
              selected = "duration",
              inline = TRUE
            )
          ),
          uiOutput(ns("yaxis_ui")),
          tags$label("Paste CSV Data Below (columns: Session,Date,Condition,Total):", `for` = ns("csv_data")),
          textAreaInput(ns("csv_data"), label = "Paste CSV Data for Elopements", rows = 10, placeholder = "Session,Date,Condition,Total\n1,2023-01-01,pre,5\n2,2023-01-02,pre,6\n..."),
          actionButton(ns("load_data"), "Load Data", "aria-label" = "Load Data"),
          tags$div(
            role = "region",
            "aria-label" = "Elopements Plot",
            htmltools::tagQuery(
              plotOutput(ns("plot"), width = "100%")
            )$find("img")$addAttrs("aria-labelledby" = ns("plot_desc"))$all()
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

elopementsAppServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    library(ggplot2)
    library(dplyr)

    # Plot settings for each type
    data_sources <- list(
      duration = list(
        ylab = "Total Time (min)",
        title = "Duration of Elopements",
        y_choices = c("180 min" = 180),
        default_y = 180
      ),
      count = list(
        ylab = "Total Number",
        title = "Elopements",
        y_choices = c("10" = 10, "50" = 50),
        default_y = 50
      )
    )

    # Dynamically render y-axis choices based on type
    output$yaxis_ui <- renderUI({
      src <- data_sources[[input$type]]
      radioButtons(
        session$ns("yaxis"),
        "Y-axis Maximum:",
        choices = src$y_choices,
        selected = src$default_y,
        inline = TRUE
      )
    })

    # Reactive value to store parsed data
    user_data <- reactiveVal(NULL)

    observeEvent(input$load_data, {
      req(input$csv_data)
      dat <- tryCatch(
        read.csv(text = input$csv_data, stringsAsFactors = FALSE),
        error = function(e) NULL
      )
      user_data(dat)
    })

    plotInput <- reactive({
      req(input$type)
      src <- data_sources[[input$type]]
      dat <- user_data()
      req(!is.null(dat), nrow(dat) > 0)
      y_max <- as.numeric(input$yaxis %||% src$default_y)
      goal_line <- 0
      goal_text_y <- if (input$type == "duration") 11 else if (y_max == 10) 0.5 else 2
      intervention_text_y <- if (input$type == "duration") y_max / 2 else y_max / 2

      p <- ggplot(dat, aes(x = Session, y = Total)) +
        geom_line(data = subset(dat, Condition == "pre"), color = "blue", size = 1) +
        geom_point(data = subset(dat, Condition == "pre"), color = "blue", size = 2) +
        geom_line(data = subset(dat, Condition == "post1"), color = "blue", size = 1) +
        geom_point(data = subset(dat, Condition == "post1"), color = "blue", size = 2) +
        geom_line(data = subset(dat, Condition == "post2"), color = "blue", size = 1) +
        geom_point(data = subset(dat, Condition == "post2"), color = "blue", size = 2) +
        coord_cartesian(ylim = c(0, y_max)) +
        labs(title = src$title, y = src$ylab, x = "") +
        theme_minimal() +
        scale_x_continuous(breaks = dat$Session, labels = dat$Date) +
        theme(axis.text.x = element_text(angle = 45, hjust = 1))

      # Add intervention lines
      if (any(dat$Condition == "pre") && any(dat$Condition == "post1")) {
        point1 <- max(subset(dat, Condition == "pre")$Session)
        point2 <- min(subset(dat, Condition == "post1")$Session)
        x_intercept1 <- (point1 + point2) / 2
        p <- p + geom_vline(xintercept = x_intercept1, color = "red", size = 1) +
          annotate("text", x = x_intercept1 - 0.125, y = intervention_text_y, label = "Intervention", color = "red", angle = 90, size = 5)
      }
      if (any(dat$Condition == "post1") && any(dat$Condition == "post2")) {
        point3 <- max(subset(dat, Condition == "post1")$Session)
        point4 <- min(subset(dat, Condition == "post2")$Session)
        x_intercept2 <- (point3 + point4) / 2
        label2 <- if (input$type == "duration") "Intervention" else "Staff Change"
        p <- p + geom_vline(xintercept = x_intercept2, color = "red", size = 1) +
          annotate("text", x = x_intercept2 - 0.125, y = intervention_text_y, label = label2, color = "red", angle = 90, size = 5)
      }

      # Goal line
      p <- p + geom_hline(yintercept = goal_line, color = "green", size = 1) +
        annotate("text", x = 2, y = goal_text_y, label = "Goal", color = "green", size = 5)

      # Trend line for post1
      trend_data <- subset(dat, Condition == "post1")
      if (nrow(trend_data) > 1) {
        trend <- lm(Total ~ Session, data = trend_data)
        p <- p + geom_abline(
          intercept = coef(trend)[1],
          slope = coef(trend)[2],
          color = "purple",
          linetype = "dashed",
          size = 1
        )
      }
      p
    })

    output$plot <- renderPlot({
      plotInput()
    })

    output$downloadPlot <- downloadHandler(
      filename = function() {
        if (input$type == "duration") {
          "Duration-of-Elopements.pdf"
        } else {
          paste0("Elopements-", input$yaxis, ".pdf")
        }
      },
      content = function(file) {
        ggsave(file, plot = plotInput(), width = 10, height = 7.5)
      }
    )
  })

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
  }

# Helper for default value if NULL
`%||%` <- function(a, b) if (!is.null(a)) a else b
