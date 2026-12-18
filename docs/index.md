# ShinyBehaviorApps

A collection of modular R Shiny applications for recording and visualizing behavior data. The tools are intended for educators, clinicians, and researchers who need to enter session-level observations and review trends.

[Source repository](https://github.com/mrhunsaker/ShinyBehaviorApps) · [Issues](https://github.com/mrhunsaker/ShinyBehaviorApps/issues)

## Included modules

The main application in `app.R` mounts five behavior-tracking modules:

- **Procrastination** — total time spent procrastinating per session.
- **Physical aggression** — count of physical-aggression incidents.
- **Touching students or staff** — count of recorded touching incidents.
- **Elopement** — duration or count, selected through a metric control.
- **Inappropriate vocalizations** — count of recorded incidents.

Each module has a UI function and a corresponding server function. The module UI provides data entry, a plot, and a descriptive-text region.

## Run locally

Install R 4.0 or newer and the packages used by the application:

```r
install.packages(c("shiny", "ggplot2", "BrailleR"))
```

From the repository root:

```r
shiny::runApp("app.R")
```

You can also open `app.R` in RStudio and run the application from the IDE.

## Entering observations

The modules accept data pasted as CSV text. The common layout is:

```csv
Session,Date,Condition,Total
1,2025-01-06,pre,5
2,2025-01-07,pre,6
3,2025-01-08,post1,3
```

Use **Load Data** after pasting. Column names and accepted phase labels can vary by module; check the [module reference](module-reference.md) and selected module source.

- [Sample data and measurement conventions](sample-data-and-measurement.md) — field definitions, operational measurement choices, quality checks, and privacy guidance.

## Accessibility and interpretation

The project uses semantic HTML, ARIA attributes, keyboard-operable controls, and descriptive text associated with plots. BrailleR's `VI()` function can provide enhanced visual interpretation when installed; the application also provides a summary fallback. Plots can be downloaded as PDF.

Define target behaviors operationally and apply consistent observation procedures before comparing sessions. A phase marker does not establish that an intervention caused a change.

## Developer reference

- [Behavior tracking module reference](module-reference.md)
- [Main app source](https://github.com/mrhunsaker/ShinyBehaviorApps/blob/main/app.R)
- [Repository README](https://github.com/mrhunsaker/ShinyBehaviorApps/blob/main/README.md)


## Automated validation

The `.github/workflows/r-validation.yml` workflow parses all repository R source files on pushes and pull requests to `main`. This caught and corrected incomplete server-function closures in two modules. The workflow validates syntax only; it does not launch Shiny, connect to external data sources, test reactive behavior, or assess measurement validity. Continue to test module behavior with synthetic CSV data in a local Shiny session.
