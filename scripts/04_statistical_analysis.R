# PROJECT: SMART AGRICULTURE AND CROP MONITORING
# TASK 1: STATISTICAL ANALYSIS

# 1. Load datasets

farms <- read.csv("data/farms.csv")
fields <- read.csv("data/fields.csv")
soil <- read.csv("data/soil_data.csv")
weather <- read.csv("data/weather_data.csv")
monitoring <- read.csv("data/crop_monitoring.csv")

# 2. Farm statistics

cat("\n--- FARM STATISTICS ---\n")

cat("Total farms:", nrow(farms), "\n")
cat("Total registered farm area:",
    sum(farms$total_area_acres), "acres\n")

# 3. Field statistics

cat("\n--- FIELD STATISTICS ---\n")

cat("Total fields:", nrow(fields), "\n")
cat("Average field area:",
    mean(fields$area_acres), "acres\n")

# 4. Soil statistics

cat("\n--- SOIL STATISTICS ---\n")

cat("Average soil moisture:",
    mean(soil$moisture_percent), "%\n")

cat("Average soil temperature:",
    mean(soil$temperature_C), "C\n")

cat("Average soil pH:",
    mean(soil$pH), "\n")

# 5. Weather statistics

cat("\n--- WEATHER STATISTICS ---\n")

cat("Average temperature:",
    mean(weather$temperature_C), "C\n")

cat("Total recorded rainfall:",
    sum(weather$rainfall_mm), "mm\n")

cat("Average humidity:",
    mean(weather$humidity_percent), "%\n")

# 6. Crop monitoring statistics

cat("\n--- CROP MONITORING STATISTICS ---\n")

cat("Average crop health index:",
    mean(monitoring$health_index), "\n")

cat("Maximum crop health index:",
    max(monitoring$health_index), "\n")

cat("Minimum crop health index:",
    min(monitoring$health_index), "\n")

# 7. Save statistical summary

summary_data <- data.frame(
  Metric = c(
    "Total Farms",
    "Total Fields",
    "Average Field Area",
    "Average Soil Moisture",
    "Average Soil Temperature",
    "Average Soil pH",
    "Average Weather Temperature",
    "Total Rainfall",
    "Average Humidity",
    "Average Crop Health Index"
  ),
  Value = c(
    nrow(farms),
    nrow(fields),
    mean(fields$area_acres),
    mean(soil$moisture_percent),
    mean(soil$temperature_C),
    mean(soil$pH),
    mean(weather$temperature_C),
    sum(weather$rainfall_mm),
    mean(weather$humidity_percent),
    mean(monitoring$health_index)
  )
)

write.csv(
  summary_data,
  "outputs/statistical_summary.csv",
  row.names = FALSE
)

cat("\nStatistical analysis completed!\n")