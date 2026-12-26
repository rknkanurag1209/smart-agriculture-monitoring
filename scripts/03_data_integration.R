# PROJECT: SMART AGRICULTURE AND CROP MONITORING
# COURSE: STATISTICS WITH R PROGRAMMING
# TASK 1: DATA PROCESSING AND INTEGRATION
# SCRIPT: DATA INTEGRATION

# 1. Load datasets

farms <- read.csv("data/farms.csv")
fields <- read.csv("data/fields.csv")
crops <- read.csv("data/crops.csv")
crop_cycles <- read.csv("data/crop_cycles.csv")
soil_data <- read.csv("data/soil_data.csv")
weather_data <- read.csv("data/weather_data.csv")
crop_monitoring <- read.csv("data/crop_monitoring.csv")

# 2. Integrate farm and field information

farm_field_data <- merge(
  fields,
  farms,
  by = "farm_id"
)

# 3. Integrate crop-cycle information

crop_data <- merge(
  crop_cycles,
  crops,
  by = "crop_id"
)

# 4. Integrate crop, farm and field information

agriculture_data <- merge(
  farm_field_data,
  crop_data,
  by = "field_id"
)

# 5. Add soil information

agriculture_data <- merge(
  agriculture_data,
  soil_data,
  by = "field_id"
)

# 6. Add crop monitoring information

agriculture_data <- merge(
  agriculture_data,
  crop_monitoring,
  by = "field_id"
)

# 7. Add weather information using farm ID

agriculture_data <- merge(
  agriculture_data,
  weather_data,
  by = "farm_id"
)

# 8. Display integrated dataset

print(agriculture_data)

# 9. Save integrated dataset

write.csv(
  agriculture_data,
  "outputs/integrated_agriculture_data.csv",
  row.names = FALSE
)

cat("Data integration completed successfully!\n")