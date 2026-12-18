# app_repeated_prompts.R

app_repeated_prompts_ui <- function(id) {
  ns <- NS(id)

  data_url <- "https://docs.google.com/spreadsheets/d/18yRW6kVlBfV6oe5rUYuO2JzB3y3WTGMtQ1aiu7mt5lI/pubhtml"

  fluidPage(
    verticalLayout(
      titlePanel("Repeated Prompts"),
      tags$button(tags$a(href=paste0("https://docs.google.com/spreadsheets/d/", "18yRW6kVlBfV6oe5rUYuO2JzB3y3WTGMtQ1aiu7mt5lI"), "Edit Data Here", target="_blank")),
      radioButtons(ns("y_axis_max"), "Y-Axis Max:", choices = c(50, 250), selected = 250, inline = TRUE),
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
      downloadButton(outputId = ns("downloadPlot"), label = "Download Plot")
    )
  )
}

app_repeated_prompts_server <- function(input, output, session) {

  data_url <- "https://docs.google.com/spreadsheets/d/18yRW6kVlBfV6oe5rUYuO2JzB3y3WTGMtQ1aiu7mt5lI/pubhtml"

  plotInput <- reactive({
    # gs_auth() # You might need to uncomment and run this interactively if the token expires
    ss <- gs_url(data_url)
    ss_data <- gs_read_csv(ss, ws = 1)
    y_max <- as.numeric(input$y_axis_max)

    p <- ggplot(ss_data, aes(x = Session, y = Total)) +
      geom_line(data = subset(ss_data, Condition == "pre"), color = "blue", size = 1) +
      geom_point(data = subset(ss_data, Condition == "pre"), color = "blue", size = 2) +
      geom_line(data = subset(ss_data, Condition == "post1"), color = "blue", size = 1) +
      geom_point(data = subset(ss_data, Condition == "post1"), color = "blue", size = 2) +
      geom_line(data = subset(ss_data, Condition == "post2"), color = "blue", size = 1) +
      geom_point(data = subset(ss_data, Condition == "post2"), color = "blue", size = 2) +
      coord_cartesian(ylim = c(0, y_max)) +
      labs(title = "Repeated Prompts", y = "Total Number", x = "") +
      theme_minimal() +
      scale_x_continuous(breaks = ss_data$Session, labels = ss_data$Date) +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))

    # Add intervention lines if data exists
    if (any(ss_data$Condition == "pre") && any(ss_data$Condition == "post1")) {
        point1 <- max(subset(ss_data, Condition == "pre")$Session)
        point2 <- min(subset(ss_data, Condition == "post1")$Session)
        x_intercept1 <- (point1 + point2) / 2
        p <- p + geom_vline(xintercept = x_intercept1, color = "red", size = 1) +
                 annotate("text", x = x_intercept1 - 0.125, y = y_max / 2, label = "Intervention", color = "red", angle = 90, size = 5)
    }

    if (any(ss_data$Condition == "post1") && any(ss_data$Condition == "post2")) {
        point3 <- max(subset(ss_data, Condition == "post1")$Session)
        point4 <- min(subset(ss_data, Condition == "post2")$Session)
        x_intercept2 <- (point3 + point4) / 2
        p <- p + geom_vline(xintercept = x_intercept2, color = "red", size = 1) +
                 annotate("text", x = x_intercept2 - 0.125, y = y_max / 2, label = "Intervention 2", color = "red", angle = 90, size = 5)
    }

    # Add goal line based on y-axis selection
    if (y_max == 50) {
        p <- p + geom_hline(yintercept = 5, color = "green", size = 1) +
                 annotate("text", x = 2, y = 7, label = "Goal", color = "green", size = 5)
    } else if (y_max == 250) {
        p <- p + geom_hline(yintercept = 50, color = "green", size = 1) +
                 annotate("text", x = 2, y = 60, label = "Goal", color = "green", size = 5)
    }


    # Add trend line for post1 condition
    trend_data <- subset(ss_data, Condition == "post1")
    if (nrow(trend_data) > 1) {
      trend <- lm(Total ~ Session, data = trend_data)
      p <- p + geom_abline(intercept = coef(trend)[1], slope = coef(trend)[2], color = "purple", linetype = "dashed", size = 1)
    }

    p
  })

  output$plot <- renderPlot({
    plotInput()
  })

  output$downloadPlot <- downloadHandler(
    filename = function() {
      paste0("Repeated-Prompts-", input$y_axis_max, ".pdf")
    },
    content = function(file) {
      ggsave(file, plot = plotInput(), width = 10, height = 7.5)
    }
  )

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
}
