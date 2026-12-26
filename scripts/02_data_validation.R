# ==================================================
# SMART AGRICULTURE AND CROP MONITORING SYSTEM
# TASK 1: DATA VALIDATION AND INTEGRITY
# SCRIPT: 02_data_validation.R
# ==================================================

# Load agricultural datasets

farms <- read.csv("data/farms.csv")
fields <- read.csv("data/fields.csv")
crops <- read.csv("data/crops.csv")

crop_cycles <- read.csv("data/crop_cycles.csv")
soil_data <- read.csv("data/soil_data.csv")
weather_data <- read.csv("data/weather_data.csv")
crop_monitoring <- read.csv("data/crop_monitoring.csv")

cat("All seven datasets loaded successfully!\n")

# ==========================================
# CHECK 1: MISSING VALUES
# ==========================================

datasets <- list(
  farms = farms,
  fields = fields,
  crops = crops,
  crop_cycles = crop_cycles,
  soil_data = soil_data,
  weather_data = weather_data,
  crop_monitoring = crop_monitoring
)

for (name in names(datasets)) {
  
  missing_count <- sum(is.na(datasets[[name]]))
  
  cat(
    name,
    "- Missing values:",
    missing_count,
    "\n"
  )
}

# ==========================================
# CHECK 2: DUPLICATE PRIMARY KEYS
# ==========================================

key_checks <- list(
  farms = list(data = farms, key = "farm_id"),
  fields = list(data = fields, key = "field_id"),
  crops = list(data = crops, key = "crop_id"),
  crop_cycles = list(data = crop_cycles, key = "cycle_id"),
  soil_data = list(data = soil_data, key = "reading_id"),
  weather_data = list(data = weather_data, key = "weather_id"),
  crop_monitoring = list(data = crop_monitoring, key = "observation_id")
)

for (name in names(key_checks)) {
  
  current <- key_checks[[name]]
  
  duplicate_count <- sum(
    duplicated(current$data[[current$key]])
  )
  
  cat(
    name,
    "- Duplicate IDs:",
    duplicate_count,
    "\n"
  )
}

# ==========================================
# CHECK 3: FOREIGN KEY VALIDATION
# ==========================================

# Fields must reference existing farms

invalid_field_farms <- setdiff(
  fields$farm_id,
  farms$farm_id
)

# Crop cycles must reference existing fields

invalid_crop_fields <- setdiff(
  crop_cycles$field_id,
  fields$field_id
)

# Crop cycles must reference existing crops

invalid_crop_ids <- setdiff(
  crop_cycles$crop_id,
  crops$crop_id
)

# Soil data must reference existing fields

invalid_soil_fields <- setdiff(
  soil_data$field_id,
  fields$field_id
)

# Weather data must reference existing farms

invalid_weather_farms <- setdiff(
  weather_data$farm_id,
  farms$farm_id
)

# Crop monitoring must reference existing fields

invalid_monitoring_fields <- setdiff(
  crop_monitoring$field_id,
  fields$field_id
)

# Display results

cat("Invalid farm references in fields:",
    length(invalid_field_farms), "\n")

cat("Invalid field references in crop cycles:",
    length(invalid_crop_fields), "\n")

cat("Invalid crop references in crop cycles:",
    length(invalid_crop_ids), "\n")

cat("Invalid field references in soil data:",
    length(invalid_soil_fields), "\n")

cat("Invalid farm references in weather data:",
    length(invalid_weather_farms), "\n")

cat("Invalid field references in crop monitoring:",
    length(invalid_monitoring_fields), "\n")

# ==========================================
# CHECK 4: MEASUREMENT RANGE VALIDATION
# ==========================================

cat("\n--- RANGE VALIDATION ---\n")

cat("Invalid farm areas:",
    sum(farms$total_area_acres <= 0 |
          !is.finite(farms$total_area_acres)), "\n")

cat("Invalid field areas:",
    sum(fields$area_acres <= 0 |
          !is.finite(fields$area_acres)), "\n")

cat("Invalid soil moisture:",
    sum(soil_data$moisture_percent < 0 |
          soil_data$moisture_percent > 100 |
          !is.finite(soil_data$moisture_percent)), "\n")

cat("Invalid soil pH:",
    sum(soil_data$pH < 0 |
          soil_data$pH > 14 |
          !is.finite(soil_data$pH)), "\n")

cat("Invalid soil temperature:",
    sum(soil_data$temperature_C < -10 |
          soil_data$temperature_C > 60 |
          !is.finite(soil_data$temperature_C)), "\n")

cat("Invalid rainfall:",
    sum(weather_data$rainfall_mm < 0 |
          !is.finite(weather_data$rainfall_mm)), "\n")

cat("Invalid humidity:",
    sum(weather_data$humidity_percent < 0 |
          weather_data$humidity_percent > 100 |
          !is.finite(weather_data$humidity_percent)), "\n")

cat("Invalid health index:",
    sum(crop_monitoring$health_index < 0 |
          crop_monitoring$health_index > 100 |
          !is.finite(crop_monitoring$health_index)), "\n")

# ==========================================
# CHECK 5: FARM-FIELD AREA CONSISTENCY
# ==========================================

field_totals <- aggregate(
  area_acres ~ farm_id,
  data = fields,
  FUN = sum
)

area_check <- merge(
  farms,
  field_totals,
  by = "farm_id",
  all.x = TRUE
)

area_check$area_acres[
  is.na(area_check$area_acres)
] <- 0

area_check$remaining_area <-
  area_check$total_area_acres -
  area_check$area_acres

print(
  area_check[
    c("farm_id", "total_area_acres",
      "area_acres", "remaining_area")
  ]
)

cat(
  "\nFarms exceeding registered area:",
  sum(area_check$remaining_area < 0),
  "\n"
)

