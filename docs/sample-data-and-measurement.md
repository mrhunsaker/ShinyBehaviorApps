# Sample data and measurement conventions

The main application accepts pasted CSV text in its behavior modules. The common four-column layout is:

```csv
Session,Date,Condition,Total
1,2025-01-06,pre,5
2,2025-01-07,pre,6
3,2025-01-08,post1,3
4,2025-01-09,post1,2
5,2025-01-10,post2,1
```

These rows are synthetic examples for learning the input shape. They are not observations from a real student, client, or program.

## Field definitions

| Field | Meaning | Preparation rule |
|---|---|---|
| `Session` | Ordered observation/session index | Use a unique numeric sequence in chronological order. |
| `Date` | Date associated with the observation | Use an unambiguous date such as YYYY-MM-DD; keep dates consistent with session order. |
| `Condition` | Phase label supplied to the graph | Use the labels expected by the selected module (commonly `pre`, `post1`, and `post2`). |
| `Total` | Numeric outcome for the session | Use one unit and one operational definition throughout the series. |

The app's input label and module reference describe this common layout. The selected module's parser and plotting code remain authoritative: some modules provide additional metric controls, goal lines, or phase-specific graph features. Check the corresponding source before adapting the schema.

## Choose a measurement system before collecting data

Do not use the column name `Total` as a substitute for a measurement definition. Decide and document what the number represents:

- **Frequency/count:** number of discrete events during a defined observation period.
- **Duration:** total elapsed time spent in the defined behavior; record the unit (for example, minutes).
- **Rate:** events per unit of observation time. Calculate consistently and document the denominator.
- **Latency:** elapsed time from a defined cue or opportunity to a defined response. This is not interchangeable with duration.

The current procrastination module describes total time in minutes. Elopement has a duration/count selector. Physical aggression, touching, and inappropriate vocalizations are count-oriented in the module reference. These labels do not define the behavior operationally; the data collector must do that.

## Module-specific measurement cautions

- **Procrastination:** define the start and stop rules for a procrastination episode, the session length, and whether simultaneous activities are counted.
- **Elopement:** when using duration, define the boundary of an episode and the timer start/stop events; when using count, define what qualifies as a new event.
- **Physical aggression:** define observable topographies and event boundaries. Separate incidents consistently and avoid combining distinct behaviors without an explicit rationale.
- **Touching students/staff:** define what contact is included, the context, and the event boundary. Protect the privacy of people represented in the data.
- **Inappropriate vocalizations:** define the included vocal behavior, exclusions, and how continuous vocalization is segmented into events.

These are measurement-planning prompts, not definitions imposed by the software.

## Preparing and checking a CSV

1. Use one row per session and keep the rows in chronological order.
2. Keep the four field names exactly as shown unless the chosen module's code specifies otherwise.
3. Use numeric values in `Session` and `Total`; avoid text such as `five`, units embedded in the number, or thousands separators.
4. Check for blank cells, duplicate session indices, duplicate dates, and unexpected phase labels.
5. Confirm that the date order and session order agree.
6. Verify that all values use the same measurement unit and observation opportunity.
7. Paste the CSV and select **Load Data**. Inspect the plot and its accessible text description before interpreting it.

Some plots draw phase boundaries only when the expected adjacent phases are present. A missing phase can therefore affect whether an intervention marker or phase-specific trend is drawn. Do not interpret a missing marker as evidence that no intervention occurred.

## Measurement quality and interpretation

Record observation duration, setting, observer, data-collection method, and any changes to the operational definition outside the four-column graph file. If observation opportunities differ, raw counts may not be comparable; consider whether rate or another standardized measure is more appropriate.

A phase label is metadata supplied by the user. A change in the graph after a phase transition does not, by itself, establish that an intervention caused the change. Consider baseline stability, concurrent events, measurement reliability, treatment integrity, and replication before drawing conclusions.

## Privacy and data handling

Behavior records can be sensitive even when names are omitted. Use synthetic data in public examples and issue reports. Do not commit identifiable records, student names, dates that reveal identity, case notes, or screenshots containing private information to this repository. Follow the applicable organizational retention, access-control, and consent requirements for real records.
