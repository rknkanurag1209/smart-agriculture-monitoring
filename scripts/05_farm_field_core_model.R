# PROJECT: SMART AGRICULTURE AND CROP MONITORING
# TASK 2: FARM AND FIELD CORE-DATA REPRESENTATION
# SCRIPT: CORE DATA MODEL IMPLEMENTATION

# 1. Load farm and field datasets

farms <- read.csv("data/farms.csv",
                  stringsAsFactors = FALSE)

fields <- read.csv("data/fields.csv",
                   stringsAsFactors = FALSE)

# 2. Verify required columns

required_farm_columns <- c(
  "farm_id", "farm_name", "location", "total_area_acres"
)

required_field_columns <- c(
  "field_id", "farm_id", "field_name",
  "area_acres", "soil_type"
)

stopifnot(all(required_farm_columns %in% names(farms)))
stopifnot(all(required_field_columns %in% names(fields)))

# 3. Primary key validation

farm_id_valid <- !anyNA(farms$farm_id) &&
  !anyDuplicated(farms$farm_id)

field_id_valid <- !anyNA(fields$field_id) &&
  !anyDuplicated(fields$field_id)

# 4. Foreign key validation

foreign_key_valid <- !anyNA(fields$farm_id) &&
  all(fields$farm_id %in% farms$farm_id)

# 5. Area validation

farm_area_valid <- all(
  is.finite(farms$total_area_acres) &
    farms$total_area_acres > 0
)

field_area_valid <- all(
  is.finite(fields$area_acres) &
    fields$area_acres > 0
)

# 6. Check total allocated field area

allocated_area <- aggregate(
  area_acres ~ farm_id,
  data = fields,
  FUN = sum
)

area_check <- merge(
  farms[, c("farm_id", "total_area_acres")],
  allocated_area,
  by = "farm_id",
  all.x = TRUE
)

area_check$area_acres[is.na(area_check$area_acres)] <- 0

area_allocation_valid <- all(
  area_check$area_acres <= area_check$total_area_acres
)

# 7. Create farm-field relationship

farm_field_model <- merge(
  farms,
  fields,
  by = "farm_id"
)

# 8. Generate validation results

validation_results <- data.frame(
  Check = c(
    "Farm Primary Key",
    "Field Primary Key",
    "Foreign Key Relationship",
    "Farm Area Constraint",
    "Field Area Constraint",
    "Farm-Field Area Allocation"
  ),
  Status = c(
    farm_id_valid,
    field_id_valid,
    foreign_key_valid,
    farm_area_valid,
    field_area_valid,
    area_allocation_valid
  )
)

validation_results$Status <- ifelse(
  validation_results$Status,
  "PASS",
  "FAIL"
)

# 9. Save outputs

write.csv(
  farm_field_model,
  "outputs/farm_field_relationship.csv",
  row.names = FALSE
)

write.csv(
  validation_results,
  "outputs/task2_validation_results.csv",
  row.names = FALSE
)

write.csv(
  area_check,
  "outputs/farm_area_allocation.csv",
  row.names = FALSE
)

# 10. Display results

print(validation_results)
print(area_check)

if (all(validation_results$Status == "PASS")) {
  cat("\nTask 2 core-data model implemented successfully!\n")
} else {
  stop("Some validation checks failed. Review the results.")
}