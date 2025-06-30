# ShinyBehaviorApps

A suite of modular, accessible Shiny apps for behavior tracking, designed for flexible data entry and optimal screenreader accessibility. This project is licensed under the Apache 2.0 License.

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [App Modules](#app-modules)
- [How to Use](#how-to-use)
- [Accessibility](#accessibility)
- [Function Reference](#function-reference)
- [Contributing](#contributing)
- [License](#license)

---

## Overview

**ShinyBehaviorApps** is a collection of Shiny applications for tracking and visualizing behavioral data. Each app is modular, accessible, and supports manual data entry via CSV pasted into a text box. The suite is designed for educators, clinicians, and researchers who need flexible, privacy-friendly, and accessible tools for behavior monitoring.

---

## Features

- **Modular Design:** Each behavior type is implemented as a self-contained Shiny module.
- **Flexible Data Entry:** Paste CSV data directly into each app—no external data sources or authentication required.
- **Screenreader Accessibility:** All apps use semantic HTML, ARIA tags, and provide descriptive text for plots using [BrailleR](https://cran.r-project.org/package=BrailleR).
- **Downloadable Plots:** Export visualizations as PDF.
- **Easy Navigation:** A unified navigation bar for switching between behavior tracking modules.

---

## App Modules

The following behavior tracking modules are included:

- **Procrastination:** Track total time spent procrastinating per session.
- **Physical Aggressions:** Track the number of physical aggression incidents.
- **Touching Students/Staff:** Track inappropriate touching incidents.
- **Elopements (Duration/Count):** Track both the duration and count of elopement incidents, with a toggle for metric.
- **Inappropriate Vocalizations:** Track inappropriate vocalizations.

Each module is accessible from the main navigation bar in `app.R`.

---

## How to Use

### 1. Prerequisites

- R (>= 4.0.0)
- [Shiny](https://cran.r-project.org/package=shiny)
- [ggplot2](https://cran.r-project.org/package=ggplot2)
- [BrailleR](https://cran.r-project.org/package=BrailleR) (optional, for enhanced accessibility descriptions)

Install required packages in R:

```r
install.packages(c("shiny", "ggplot2", "BrailleR"))
```

### 2. Running the App

1. Clone or download this repository.
2. Open R or RStudio and set your working directory to the project root.
3. Run the app:

```r
shiny::runApp("app.R")
```

### 3. Entering Data

- For each module, paste your CSV data into the provided text box.
- The expected columns are: `Session`, `Date`, `Condition`, `Total`.
- Example:

```
Session,Date,Condition,Total
1,2023-01-01,pre,5
2,2023-01-02,pre,6
3,2023-01-03,post1,3
```

- Click **Load Data** to update the plot and description.

### 4. Downloading Plots

- Click the **Download Plot** button to save the current plot as a PDF.

---

## Accessibility

- **Semantic HTML & ARIA:** All UI elements use semantic HTML and ARIA attributes for optimal screenreader support.
- **Descriptive Text:** Below each plot, a description is generated using `VI()` from the BrailleR package (or a summary fallback if BrailleR is not installed). This description is in a live region and is next in the tab order.
- **Keyboard Navigation:** All interactive elements are accessible via keyboard.

---

## Function Reference

Each module consists of two main functions:

### UI Function

- `procrastinationAppUI(id)`
- `physicalAggressionsAppUI(id)`
- `touchingAppUI(id)`
- `elopementsAppUI(id)`
- `inappropriateVocalizationsAppUI(id)`

**Purpose:**
Returns the UI for the module, including data entry, plot, and description regions.
**Parameters:**
- `id`: Namespace string for the module instance.

### Server Function

- `procrastinationAppServer(id)`
- `physicalAggressionsAppServer(id)`
- `touchingAppServer(id)`
- `elopementsAppServer(id)`
- `inappropriateVocalizationsAppServer(id)`

**Purpose:**
Implements the server-side logic for data parsing, plotting, and generating descriptive text.
**Parameters:**
- `id`: Namespace string for the module instance.

### Main App

- `app.R` sources all modules, creates a navigation bar, and launches the Shiny app.

---

## Contributing

We welcome contributions! To contribute:

1. **Fork the repository** and create a new branch for your feature or bugfix.
2. **Follow the existing code style** and ensure your code is well-documented.
3. **Test your changes** locally.
4. **Submit a pull request** with a clear description of your changes.

### Guidelines

- All new features must include accessibility considerations.
- Use semantic HTML and ARIA attributes where appropriate.
- If adding new modules, follow the UI/server modular pattern.
- For bug reports or feature requests, please open an issue.

---

## License

This project is licensed under the [Apache License 2.0](LICENSE).

---

## Acknowledgments

- [BrailleR](https://cran.r-project.org/package=BrailleR) for accessible plot descriptions.
- The R and Shiny communities for their excellent open-source tools.

---

*For questions or support, please open an issue on GitHub.*
