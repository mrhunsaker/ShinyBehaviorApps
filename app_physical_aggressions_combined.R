# Combined Physical Aggressions App Module (y-axis toggle 25/50)

physicalAggressionsAppUI <- function(id) {
  ns <- NS(id)
  tagList(
    fluidPage(
      verticalLayout(
        titlePanel("Physical Aggressions Tracking"),
        radioButtons(
          ns("yaxis"),
          "Y-axis Maximum (count):",
          choices = c("25" = 25, "50" = 50),
          selected = 25,
          inline = TRUE
        ),
        tags$label("Paste CSV Data Below (columns: Session,Date,Condition,Total):"),
        textAreaInput(ns("csv_data"), NULL, rows = 10, placeholder = "Session,Date,Condition,Total\n1,2023-01-01,pre,2\n2,2023-01-02,pre,1\n..."),
        actionButton(ns("load_data"), "Load Data"),
        htmltools::tagQuery(
          plotOutput(ns("plot"), width = "100%")
        )$find("img")$addAttrs("aria-labelledby" = ns("plot_desc"))$all(),
        tags$div(
          id = ns("plot_desc"),
          tabindex = "0",
          class = "well",
          style = "margin-top: 1em;",
          "aria-live" = "polite",
          uiOutput(ns("plot_vi"))
        ),
        br(),
        downloadButton(ns("downloadPlot"), label = "Download Plot")
      )
    )
  )
}

physicalAggressionsAppServer <- function(id) {
  moduleServer(id, function(input, output, session) {
    library(dplyr)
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
      dat <- user_data()
      req(!is.null(dat), nrow(dat) > 0)
      y_max <- as.numeric(input$yaxis)
      goal_line <- 0
      goal_text_y <- ifelse(y_max == 25, 1.75, 2)
      intervention_text_y <- y_max / 2

      plot(
        Total ~ Session,
        data = subset(dat, Condition == "pre"),
        ylim = c(0, y_max),
        xlim = c(min(dat$Session), max(dat$Session)),
        main = "Physical Aggressions",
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

    # Generate VI() description for accessibility
    output$plot_vi <- renderUI({
      dat <- user_data()
      req(!is.null(dat), nrow(dat) > 0)
      desc <- tryCatch({
        if (requireNamespace("BrailleR", quietly = TRUE)) {
          capture.output(BrailleR::VI(dat))
        } else {
          capture.output(summary(dat))
        }
      }, error = function(e) "No description available.")
      tags$pre(paste(desc, collapse = "\n"))
    })

    output$downloadPlot <- downloadHandler(
      filename = function() {
        paste0("Physical-Aggressions_", input$yaxis, ".pdf")
      },
      content = function(file) {
        pdf(file, width = 10, height = 7.5)
        plotInput()
        dev.off()
      }
    )
  })
}
