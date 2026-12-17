# ShinyBehaviorApps

A collection of modular R Shiny applications for recording and visualizing behavior data. The tools are intended for educators, clinicians, and researchers who need a straightforward way to enter session-level observations and review trends.

[Source repository](https://github.com/mrhunsaker/ShinyBehaviorApps) · [Issues](https://github.com/mrhunsaker/ShinyBehaviorApps/issues)

## Included modules

The main application in `app.R` brings together these behavior-tracking modules:

- **Procrastination** — total time spent procrastinating per session.
- **Physical aggression** — count of physical-aggression incidents.
- **Touching students or staff** — count of recorded touching incidents.
- **Elopement** — duration or count, selectable through a metric toggle.
- **Inappropriate vocalizations** — count of recorded vocalization incidents.

Each module has a UI function and a corresponding server function. The module UI provides data entry, a plot, and a descriptive-text region; the server logic parses the entered data, updates the visualization, and generates a text description.

## Run locally

Requirements include R 4.0 or newer, Shiny, ggplot2, and (optionally) BrailleR for enhanced plot descriptions.

```r
install.packages(c("shiny", "ggplot2", "BrailleR"))
```

Clone or download the repository, open an R session in the project directory, and run:

```r
shiny::runApp("app.R")
```

You can also open `app.R` in RStudio and run the application from the IDE.

## Entering observations

The modules accept data pasted as CSV text. The documented common column layout is:

```csv
Session,Date,Condition,Total
1,2023-01-01,baseline,5
2,2023-01-02,baseline,6
3,2023-01-03,intervention,3
```

Use the **Load Data** control after pasting the data. The application then refreshes the plot and its description. The example is illustrative; ensure the column names and values match the selected module's instructions and the behavior metric being recorded.

## Accessibility and output

The project uses semantic HTML and ARIA attributes, keyboard-operable controls, and descriptive text associated with plots. BrailleR's `VI()` function can provide enhanced visual interpretation when the package is installed; the application also provides a summary fallback. Plot descriptions are placed in a live region to make updated information more discoverable to screen-reader users.

Plots can be downloaded as PDF. The application does not replace professional assessment or a validated data-collection protocol; define operational definitions and recording procedures consistently before comparing sessions.

## Developer reference

Module UI functions documented in the project include `procrastinationAppUI(id)`, `physicalAggressionsAppUI(id)`, `touchingAppUI(id)`, `elopementsAppUI(id)`, and `inappropriateVocalizationsAppUI(id)`. Each has a matching `...AppServer(id)` function. The `id` argument namespaces the module instance in Shiny.

See the [README](https://github.com/mrhunsaker/ShinyBehaviorApps/blob/main/README.md) for the project overview and [source code](https://github.com/mrhunsaker/ShinyBehaviorApps) for implementation details.

## Module reference

- [Behavior tracking module reference](module-reference.md) — current navigation, module responsibilities, CSV schema, and interpretation notes.
- [Main app source](https://github.com/mrhunsaker/ShinyBehaviorApps/blob/main/app.R)


## Module reference

- [Behavior tracking module reference](module-reference.md) — current navigation, module responsibilities, CSV schema, and interpretation notes.
- [Main app source](https://github.com/mrhunsaker/ShinyBehaviorApps/blob/main/app.R)
