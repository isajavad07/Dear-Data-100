
# Smartphone Usage Visualisation

## What This Shows

A visualisation of 120 observations of my own smartphone use, recorded between **10 October and 7 December**.

Each observation represents one app and includes:
- Time spent using the app
- App category
- Number of notifications received
- Number of phone pick-ups

## How to Run

1. Open the sketch in **Processing (Java mode)**.
2. Make sure `phoneUsage.csv` is inside the sketch's `data` folder.
3. Press **Run** to launch the visualisation.

### Interacting with the Visualisation

- **Hover** over a mark to see its details.

## How the Data Is Shown

The visualisation uses a spiral layout to represent smartphone usage over time.

| Visual Element | What It Represents |
|---|---|
| Position | The spiral follows chronological order, with the earliest observation at the centre. |
| Dot size | Time spent using the app. |
| Ring size | Number of phone pick-ups. |
| Ring thickness | Number of notifications received. |
| Colour | App category. |

## How the Code Works

The `AppUsage` class represents a single observation.

The sketch reads the CSV file and creates one `AppUsage` object for each row, storing all objects in an `ArrayList`.

Each object is responsible for calculating its own position and visual properties (such as size and appearance), as well as drawing itself within the visualisation.
