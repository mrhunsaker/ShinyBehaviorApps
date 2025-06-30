# Inappropriate Vocalizations App Module (y-axis 100)

inappropriateVocalizationsAppUI <- function(id) {
  ns <- NS(id)
  tagList(
    fluidPage(
      tags$main(
        role = "main",
        verticalLayout(
          titlePanel(
            div("Inappropriate Vocalizations Tracking", role = "heading", "aria-level" = "1")
          ),
          tags$label("Paste CSV Data Below (columns: Session,Date,Condition,Total):", `for` = ns("csv_data")),
          textAreaInput(ns("csv_data"), label = "Paste CSV Data for Inappropriate Vocalizations", rows = 10, placeholder = "Session,Date,Condition,Total\n1,2023-01-01,pre,10\n2,2023-01-02,pre,12\n..."),
          actionButton(ns("load_data"), "Load Data", "aria-label" = "Load Data"),
          tags$div(
            role = "region",
            "aria-label" = "Inappropriate Vocalizations Plot",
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


inappropriateVocalizationsAppServer <- function(id) {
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

    observeEvent(input$load_data, {
      req(input$csv_data)
      dat <- tryCatch(
        read.csv(text = input$csv_data, stringsAsFactors = FALSE),
        error = function(e) NULL
      )
      user_data(dat)
    })

    plotInput <- reactive({
      dat <- user_data()
      req(!is.null(dat), nrow(dat) > 0)
      y_max <- 100
      goal_line <- 10
      goal_text_y <- 15
      intervention_text_y <- 50

      plot(
        Total ~ Session,
        data = subset(dat, Condition == "pre"),
        ylim = c(0, y_max),
        xlim = c(min(dat$Session), max(dat$Session)),
        main = "Inappropriate Vocalizations",
        ylab = "Total Number",
        xlab = "",
        xaxt = "n",
        type = "o",
        col = "blue",
        lwd = 2
      )

      axis(1, at = dat$Session, lab = FALSE)
      text(
        dat$Session,
        par()$usr[3] - 0.1 * (par()$usr[4] - par()$usr[3]),
        labels = dat$Date,
        srt = 45,
        adj = 0.75,
        xpd = TRUE
      )
      point1 <- max(subset(dat, Condition == "pre")$Session)
      point2 <- min(subset(dat, Condition == "post1")$Session)
      x <- (point1 + point2) / 2
      abline(v = x, col = "red", lwd = 1.5)
      text(x - 0.125, intervention_text_y, "Intervention", col = "red", srt = 90, cex = 2)

      point3 <- max(subset(dat, Condition == "post1")$Session)
      point4 <- min(subset(dat, Condition == "post2")$Session)
      x2 <- (point3 + point4) / 2
      abline(v = x2, col = "red", lwd = 1.5)
      text(x2 - 0.125, intervention_text_y, "Intervention", col = "red", srt = 90, cex = 2)

      abline(h = goal_line, col = "green", lwd = 1.5)
      text(2, goal_text_y, "Goal", col = "green", lwd = 1.5, cex = 2)
      trend <- lm(subset(dat, Condition == "post1")$Total ~ subset(dat, Condition == "post1")$Session)
      abline(trend, col = "purple", lty = "dashed", lwd = 2)

      lines(
        subset(dat, Condition == "post1")$Total ~ subset(dat, Condition == "post1")$Session,
        type = "o",
        col = "blue",
        lwd = 2
      )

      lines(
        subset(dat, Condition == "post2")$Total ~ subset(dat, Condition == "post2")$Session,
        type = "o",
        col = "blue",
        lwd = 2
      )
    })

    output$plot <- renderPlot({
      plotInput()
    })

    output$downloadPlot <- downloadHandler(
      filename = function() {
        "inappropriate-vocalizations.pdf"
      },
      content = function(file) {
        pdf(file, width = 10, height = 7.5)
        plotInput()
        dev.off()
      }
    )
  })
}
