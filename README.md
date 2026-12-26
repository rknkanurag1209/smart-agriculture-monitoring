Smart Agriculture and Crop Monitoring System

A data-driven platform for managing agricultural information using R Programming and Shiny.

1. Project Overview

The Smart Agriculture and Crop Monitoring System is an interactive web application developed to organise and manage agricultural information in one place.

It allows users to register farms, manage fields, maintain crop details, record cultivation activities, and store soil, weather, and crop growth observations.

The application is built using R Shiny, with CSV files used to store and manage the records. Its interface provides a simple way to enter, view, and maintain agricultural information.

2. Project Objectives

- Develop a centralised platform for managing agricultural information.
- Maintain organised records of farms, fields, and crops.
- Record crop cultivation activities and planting dates.
- Store soil and weather observations.
- Monitor crop growth stages and recorded health indices.
- Generate unique identification numbers for new records.
- Apply data validation to maintain data consistency.
- Display live record counts through an interactive dashboard.

3. Key Features

Overview Dashboard

- Displays six live-updating record metrics.
- Provides a quick summary of the available agricultural records.

Farm Management

- Register new farms.
- Store farm names, locations, and total land areas.
- Automatically generate unique farm IDs.

Field Management

- Register fields under their respective farms.
- Record field areas and soil types.
- Check field allocation against the registered farm area.

Crop Management and Cultivation

- Maintain a crop catalogue.
- Categorise registered crops.
- Record cultivation details, including field selection and planting dates.
- Automatically generate cultivation record IDs.

Soil Observations

- Record soil moisture, temperature, and pH values.
- Link each observation to a registered field.
- Validate entered measurements.

Weather Records

- Record air temperature, rainfall, and relative humidity.
- Link weather observations to registered farms.
- Validate entered values.

Crop Growth Monitoring

- Record crop growth stages.
- Store project-defined crop health index values.
- Maintain a history of crop growth observations.

4. Technologies Used

Technology| Purpose
R Programming| Application logic and data processing
RStudio| Development environment
Shiny| Interactive application interface
CSV| Structured data storage
Git| Version control

5. Project Structure

Smart_Agriculture/
│
├── app.R
├── Smart_Agriculture.Rproj
├── README.md
│
├── data/
│   ├── farms.csv
│   ├── fields.csv
│   ├── crops.csv
│   ├── crop_cycles.csv
│   ├── soil_data.csv
│   ├── weather_data.csv
│   └── crop_monitoring.csv
│
├── scripts/
│   ├── 01_create_datasets.R
│   ├── 02_data_validation.R
│   ├── 03_data_integration.R
│   └── 04_statistical_analysis.R
│
├── outputs/
│
└── reports/
    └── Task1_Platform_Enquiry_and_Architecture.md

6. Installation and Setup

Prerequisites

- R
- RStudio
- R Shiny package

Step 1: Install Shiny

Open the RStudio Console and execute:

install.packages("shiny")

Step 2: Open the Project

1. Open RStudio.
2. Open the "Smart_Agriculture.Rproj" project file.
3. Ensure the project directory contains "app.R" and the "data" folder.

Step 3: Launch the Application

Run the following command in the RStudio Console:

shiny::runApp()

Alternatively, open "app.R" and click Run App in RStudio.

7. Data Management

The application uses seven CSV datasets to organise agricultural information:

Dataset| Description
farms.csv| Farm registration details
fields.csv| Field information and farm relationships
crops.csv| Crop names and categories
crop_cycles.csv| Crop cultivation records
soil_data.csv| Soil observation records
weather_data.csv| Weather observation records
crop_monitoring.csv| Crop growth observations

Users can enter new records through the Shiny application. The records are then saved to their respective CSV files.

Automatically generated IDs and validation checks help maintain consistent data entry.

8. Data Validation and Integrity

The project includes separate R scripts for dataset creation, validation, integration, and statistical analysis.

Validation activities include:

- Checking for missing values.
- Identifying duplicate primary IDs.
- Checking foreign key relationships.
- Validating measurement ranges.
- Checking farm and field area consistency.

9. Current Project Scope

The application is currently developed as a local academic prototype.

- Data is stored in CSV files.
- Agricultural observations are entered manually through the application.
- Initial datasets contain illustrative sample records.
- Dashboard metrics update when records are added through the application.

The current version does not include live sensor integration, automatic weather data collection, automated disease detection, or AI-based agricultural recommendations.

10. Future Enhancements

Potential improvements for future versions include:

- Integration with IoT-based agricultural sensors.
- Automated weather data collection.
- Data visualisation and agricultural trend analysis.
- Machine learning-based crop analysis.
- Crop disease identification.
- Intelligent agricultural decision-support features.
- Database integration for scalable data management.

11. Academic Project

- Project: Smart Agriculture and Crop Monitoring System
- Programming Language: R
- Development Environment: RStudio
- Academic Context: Statistics with R Programming
- Institution: Saveetha Institute of Medical and Technical Sciences (SIMATS)

---

Developed as an academic project to explore data management, data validation, statistical programming, and interactive application development using R.
