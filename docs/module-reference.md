# Behavior tracking module reference

The main application in `app.R` mounts five modules in a Shiny navigation bar. Each module has a UI function and a server function, and the main server calls each module with a unique namespace ID.

## Modules

| Navigation tab | UI/server functions | Measure |
|---|---|---|
| Procrastination | `procrastinationAppUI()` / `procrastinationAppServer()` | Total time spent procrastinating per session. |
| Physical Aggressions | `physicalAggressionsAppUI()` / `physicalAggressionsAppServer()` | Incident count per session. |
| Touching Students/Staff | `touchingAppUI()` / `touchingAppServer()` | Recorded incident count. |
| Elopements | `elopementsAppUI()` / `elopementsAppServer()` | Duration or count, selected through the module's metric control. |
| Inappropriate Vocalizations | `inappropriateVocalizationsAppUI()` / `inappropriateVocalizationsAppServer()` | Incident count per session. |

The repository also contains standalone or alternate module files for repeated prompts and not-following-directions. They are not mounted by the current top-level `app.R`; run or integrate them deliberately rather than assuming they appear in the main navigation.

## CSV input contract

The common input layout documented by the project is:

```csv
Session,Date,Condition,Total
1,2025-01-06,pre,5
2,2025-01-07,pre,6
3,2025-01-08,post1,3
```

- `Session`: ordered numeric session index used on the x-axis.
- `Date`: session date, used for axis labels.
- `Condition`: phase label used to group observations and mark phase transitions.
- `Total`: numeric outcome for that session.

The combined modules commonly recognize `pre`, `post1`, and `post2` conditions. The plotting code draws phase segments and vertical intervention markers when both adjacent phases are present. Some modules include a goal line and/or a fitted linear trend over the first post-intervention phase. Check the selected module's source for its exact goal value, axis options, and phase labels.

## Workflow

1. Prepare one row per observation/session, in chronological order.
2. Ensure the column names match the expected schema exactly.
3. Paste the CSV into the module's input field and select **Load Data**.
4. Review the graph and its text description; verify that session order and phase boundaries are correct.
5. Download the graph as PDF when a static record is needed.

## Accessibility and outputs

The modules associate plots with descriptive text regions and use ARIA attributes/live regions for updated descriptions. BrailleR's `VI()` may be used when available; some modules fall back to a summary when it is not installed. Plots are downloadable as PDF.

## Data quality and interpretation

Define each target behavior operationally before collecting data. Specify whether `Total` is a frequency, duration, rate, or other metric, and use the same definition and observation opportunity across phases. A phase marker indicates the supplied condition labels; it does not establish that an intervention caused a change. Review missing sessions, duplicate session numbers, and inconsistent dates before interpreting a trend.