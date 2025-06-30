# Main Shiny App with Navigation Bar for Behavior Tracking Apps

# Load required libraries
library(shiny)

# Source modular app files
source("app_procrastination_combined.R")
source("app_physical_aggressions_combined.R")
source("app_touching_combined.R")
source("app_elopements_combined.R")
source("app_inappropriate_vocalizations_module.R")

# UI
ui <- navbarPage(
  "Behavior Tracking Apps",
  tabPanel(
    "Procrastination",
    procrastinationAppUI("procrastination")
  ),
  tabPanel(
    "Physical Aggressions",
    physicalAggressionsAppUI("physical_aggressions")
  ),
  tabPanel(
    "Touching Students/Staff",
    touchingAppUI("touching")
  ),
  tabPanel(
    "Elopements (Duration/Count)",
    elopementsAppUI("elopements")
  ),
  tabPanel(
    "Inappropriate Vocalizations",
    inappropriateVocalizationsAppUI("inappropriate_vocalizations")
  )
)

# Server
server <- function(input, output, session) {
  procrastinationAppServer("procrastination")
  physicalAggressionsAppServer("physical_aggressions")
  touchingAppServer("touching")
  elopementsAppServer("elopements")
  inappropriateVocalizationsAppServer("inappropriate_vocalizations")
}

# Run the application
shinyApp(ui = ui, server = server)
