# ==================================================
# PROJECT: SMART AGRICULTURE AND CROP MONITORING
# COURSE: STATISTICS WITH R PROGRAMMING
# TASK 1: PLATFORM ENQUIRY AND DATA ARCHITECTURE
# SCRIPT: SAMPLE DATASET CREATION
# ==================================================

# Project: Smart Agriculture and Crop Monitoring System
# Purpose: To create structured agricultural datasets
# Language: R Programming

# ==========================================
# 1. FARM DATASET
# ==========================================

farms <- data.frame(
  farm_id = c("F001", "F002"),
  farm_name = c("Green Valley Farm", "Sunrise Farm"),
  location = c("Chennai", "Kanchipuram"),
  total_area_acres = c(15, 20)
)

# Display farm records
print(farms)

# Save as CSV
write.csv(
  farms,
  "data/farms.csv",
  row.names = FALSE
)

cat("Farm dataset created successfully!\n")

# ==========================================
# 2. FIELD DATASET
# ==========================================

fields <- data.frame(
  field_id = c("FLD001", "FLD002", "FLD003", "FLD004"),
  
  farm_id = c("F001", "F001", "F002", "F002"),
  
  field_name = c(
    "North Field",
    "South Field",
    "East Field",
    "West Field"
  ),
  
  area_acres = c(5, 10, 8, 12),
  
  soil_type = c(
    "Loamy",
    "Clay",
    "Sandy",
    "Loamy"
  )
)

# Display field records
print(fields)

# Save as CSV
write.csv(
  fields,
  "data/fields.csv",
  row.names = FALSE
)

cat("Field dataset created successfully!\n")

# ==========================================
# 3. CROP DATASET
# ==========================================

crops <- data.frame(
  crop_id = c("C001", "C002", "C003", "C004"),
  
  crop_name = c(
    "Rice",
    "Wheat",
    "Tomato",
    "Groundnut"
  ),
  
  crop_type = c(
    "Cereal",
    "Cereal",
    "Vegetable",
    "Oilseed"
  )
)

# Display crop records
print(crops)

# Save as CSV
write.csv(
  crops,
  "data/crops.csv",
  row.names = FALSE
)

cat("Crop dataset created successfully!\n")

# ==========================================
# 4. CROP CYCLES DATASET
# ==========================================

crop_cycles <- data.frame(
  
  cycle_id = c("CY001", "CY002", "CY003", "CY004"),
  
  field_id = c("FLD001", "FLD002", "FLD003", "FLD004"),
  
  crop_id = c("C001", "C003", "C004", "C001"),
  
  planting_date = as.Date(c(
    "2026-12-01",
    "2026-12-05",
    "2026-12-08",
    "2026-12-10"
  ))
)

# Display records
print(crop_cycles)

# Save dataset
write.csv(
  crop_cycles,
  "data/crop_cycles.csv",
  row.names = FALSE
)

cat("Crop cycles dataset created successfully!\n")

# ==========================================
# 5. SOIL DATASET
# ==========================================

soil_data <- data.frame(
  
  reading_id = c("S001", "S002", "S003", "S004"),
  
  field_id = c("FLD001", "FLD002", "FLD003", "FLD004"),
  
  date = as.Date(rep("2026-12-20", 4)),
  
  moisture_percent = c(35, 42, 25, 38),
  
  temperature_C = c(26, 28, 29, 27),
  
  pH = c(6.5, 7.0, 6.2, 6.8)
)

# Display records
print(soil_data)

# Save dataset
write.csv(
  soil_data,
  "data/soil_data.csv",
  row.names = FALSE
)

cat("Soil dataset created successfully!\n")

# ==========================================
# 6. WEATHER DATASET
# ==========================================

weather_data <- data.frame(
  
  weather_id = c("W001", "W002", "W003", "W004"),
  
  farm_id = c("F001", "F001", "F002", "F002"),
  
  date = as.Date(c(
    "2026-12-20",
    "2026-12-21",
    "2026-12-20",
    "2026-12-21"
  )),
  
  temperature_C = c(29, 30, 28, 31),
  
  rainfall_mm = c(5, 0, 8, 2),
  
  humidity_percent = c(75, 70, 80, 72)
)

# Display records
print(weather_data)

# Save dataset
write.csv(
  weather_data,
  "data/weather_data.csv",
  row.names = FALSE
)

cat("Weather dataset created successfully!\n")

# ==========================================
# 7. CROP MONITORING DATASET
# ==========================================

crop_monitoring <- data.frame(
  
  observation_id = c("O001", "O002", "O003", "O004"),
  
  field_id = c("FLD001", "FLD002", "FLD003", "FLD004"),
  
  date = as.Date(rep("2026-12-20", 4)),
  
  growth_stage = c(
    "Vegetative",
    "Seedling",
    "Vegetative",
    "Seedling"
  ),
  
  health_index = c(85, 90, 80, 88)
)

# Display records
print(crop_monitoring)

# Save dataset
write.csv(
  crop_monitoring,
  "data/crop_monitoring.csv",
  row.names = FALSE
)

cat("Crop monitoring dataset created successfully!\n")

