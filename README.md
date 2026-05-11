Overview

This project presents an interactive Shiny dashboard designed to explore and visualize time‑series trends using publicly available educational datasets. The dashboard allows users to examine patterns over time, compare variables, and generate insights through dynamic filtering and visualization tools. The application is built in R using the Shiny, tidyverse, and plotly ecosystems, and is structured for reproducibility and academic evaluation.

Project Objectives

Provide an intuitive interface for exploring time‑series data.

Demonstrate competency in Shiny app development, reactive programming, and data visualization.

Produce a reproducible workflow aligned with graduate‑level analytics standards.

Support interactive exploration through filtering, dynamic plots, and user‑controlled parameters.

Features

Interactive time‑series plots with hover‑tooltips and zooming.

Variable selection menus for comparing multiple indicators.

Dynamic date filtering to isolate specific time windows.

Reactive summaries that update based on user input.

Clean UI layout using Shiny’s fluidPage and sidebarPanel structure.

Repository Structure

├── app.R                     # Main Shiny application
├── data/                     # Time-series dataset(s)
│   └── <your_data_files.csv>
├── README.md                 # Project documentation
└── reproducibility.Rmd       # Notebook for data prep and analysis

Data Description

The dashboard uses time‑series data containing:

Year or date fields representing temporal progression

One or more numeric indicators (e.g., enrollment counts, rates, or other longitudinal measures)

Optional categorical variables for grouping or comparison

The dataset is cleaned and prepared in the accompanying reproducibility notebook to ensure consistent formatting, proper date handling, and tidy structure.

How to Run the App

Open app.R and click Run App in the top‑right corner.

Methods Summary

Data imported and cleaned using tidyverse tools.

Time variables converted to proper date formats.

Visualizations built using ggplot2 and converted to interactive plotly objects.

Shiny reactivity used to update plots and summaries based on user selections.

Academic Alignment

This project fulfills requirements for a graduate‑level analytics assignment by demonstrating:

Reproducible workflow design

Interactive dashboard development

Time‑series visualization and interpretation

Clean, well‑documented code and project structure

Author

Simon Whitehouse
Graduate Student — Data Analytics
SUNY Polytechnic Institute
