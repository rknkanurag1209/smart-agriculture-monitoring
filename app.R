# ============================================================
# SMART AGRICULTURE AND CROP MONITORING SYSTEM
# ============================================================

library(shiny)

# 1. DATA LOADING

load_data <- function(file_name) {
  path <- file.path("data", file_name)
  
  if (!file.exists(path)) {
    stop(paste("Dataset not found:", path))
  }
  
  read.csv(path, stringsAsFactors = FALSE)
}

# 2. AUTOMATIC ID GENERATION

generate_id <- function(existing_ids, prefix) {
  numbers <- suppressWarnings(
    as.integer(sub(paste0("^", prefix), "", trimws(as.character(existing_ids))))
  )
  
  numbers <- numbers[!is.na(numbers)]
  
  next_number <- if (length(numbers) == 0) {
    1
  } else {
    max(numbers) + 1
  }
  
  paste0(prefix, sprintf("%03d", next_number))
}

# Helper to render a data.frame with a subtle bin icon on the last cell (no Action column)
render_deletable_table <- function(df, id_col, entity_type) {
  if (is.null(df) || nrow(df) == 0) {
    return(p(class = "text-muted", "No records found."))
  }
  
  header_row <- tags$tr(
    lapply(names(df), function(h) tags$th(h))
  )
  
  n_cols <- ncol(df)
  
  body_rows <- lapply(seq_len(nrow(df)), function(i) {
    row_id <- trimws(as.character(df[[id_col]][i]))
    
    del_icon <- tags$button(
      type = "button",
      title = "Delete",
      class = "row-bin-btn",
      `data-entity-type` = entity_type,
      `data-entity-id` = row_id,
      onclick = paste0(
        "Shiny.setInputValue('delete_record', {",
        "type: this.getAttribute('data-entity-type'), ",
        "id: this.getAttribute('data-entity-id'), ",
        "nonce: Date.now() + Math.random()",
        "}, {priority: 'event'});"
      ),
      icon("trash-can")
    )
    
    cells <- lapply(seq_len(n_cols), function(j) {
      val <- as.character(df[i, j])
      if (is.na(val)) val <- ""
      if (j == n_cols) {
        tags$td(
          class = "bin-cell",
          tags$div(
            class = "bin-cell-inner",
            tags$span(val),
            del_icon
          )
        )
      } else {
        tags$td(val)
      }
    })
    
    tags$tr(cells)
  })
  
  tags$table(
    class = "table table-striped",
    tags$thead(header_row),
    tags$tbody(body_rows)
  )
}

# 3. USER INTERFACE

ui <- fluidPage(
  
  tags$head(
    tags$style(HTML("
      html {
        font-size: 110%;
      }

      body {
        background-color: #ffffff;
        color: #26332b;
        font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif;
      }

      .container-fluid {
        zoom: 1.1;
      }

      input, select, textarea, button {
        font-family: inherit;
      }

      .app-header {
        background: transparent;
        color: #214b35;
        padding: 12px 0 16px 0;
        margin: 0 0 22px 0;
        border-bottom: 1px solid #d8e2da;
      }

      .app-header h2 {
        margin: 0;
        color: #214b35;
        font-weight: 650;
      }

      .app-header p {
        margin: 6px 0 0 0;
        color: #68766d;
        font-size: 15px;
        text-align: justify;
      }

      /* ChatGPT-style Sidebar Container */
      .well {
        background: #f7f9f8;
        border: 1px solid #d8e2da;
        border-radius: 12px;
        padding: 12px;
        box-shadow: none;
      }

      .well h4 {
        color: #68766d;
        font-size: 11px;
        font-weight: 700;
        text-transform: uppercase;
        letter-spacing: 0.8px;
        margin: 4px 10px 10px 10px;
        padding-bottom: 0;
        border-bottom: none;
      }

      #page .shiny-options-group {
        display: flex;
        flex-direction: column;
        gap: 4px;
      }

      .radio {
        margin: 0 !important;
      }

      #page input[type=\"radio\"] {
        position: absolute;
        opacity: 0;
        pointer-events: none;
      }

      #page .radio label {
        display: flex;
        align-items: center;
        width: 100%;
        padding: 10px 12px;
        border-radius: 8px;
        font-size: 14px;
        font-weight: 500;
        color: #3a4a40;
        cursor: pointer;
        transition: background-color 0.15s ease, color 0.15s ease;
        margin: 0;
      }

      #page .radio label:hover {
        background-color: #e9f0ec;
        color: #214b35;
      }

      #page .radio label:has(input[type=\"radio\"]:checked) {
        background-color: #dfebe4;
        color: #214b35;
        font-weight: 600;
      }

      .main-panel {
        padding: 0 0 24px 16px;
      }

      .page-heading {
        color: #214b35;
        font-weight: 650;
        margin-top: 0;
        margin-bottom: 6px;
      }

      .page-description {
        color: #68766d;
        margin-bottom: 20px;
        text-align: justify;
      }

      .text-muted {
        text-align: justify;
      }

      .section-heading {
        color: #214b35;
        font-weight: 650;
        margin-top: 0;
        margin-bottom: 16px;
        font-size: 18px;
      }

      .content-box {
        background: #ffffff;
        border: 1px solid #d8e2da;
        border-radius: 10px;
        padding: 20px;
        margin-bottom: 20px;
        box-shadow: 0 2px 8px rgba(30, 60, 40, 0.04);
      }

      .content-box p {
        text-align: justify;
      }

      .metric-card {
        background: #ffffff;
        border: 1px solid #d8e2da;
        border-radius: 10px;
        padding: 20px;
        margin-bottom: 20px;
        min-height: 112px;
        box-shadow: 0 2px 8px rgba(30, 60, 40, 0.04);
      }

      .metric-label {
        color: #68766d;
        font-size: 13px;
        font-weight: 600;
        letter-spacing: 0.3px;
        margin-bottom: 10px;
      }

      .metric-value {
        color: #214b35;
        font-size: 30px;
        font-weight: 700;
        line-height: 1.1;
      }

      .btn-success {
        background: #2f7048;
        border-color: #2f7048;
        margin-top: 4px;
      }

      .btn-success:hover {
        background: #245b39;
        border-color: #245b39;
      }

      .form-group {
        margin-bottom: 15px;
      }

      .shiny-html-output table, .table {
        width: 100% !important;
        background: #ffffff;
        border: 1px solid #d8e2da;
        border-collapse: collapse;
        margin-bottom: 0 !important;
      }

      .table thead th {
        background: #ffffff;
        color: #214b35;
        border-bottom: 2px solid #d8e2da;
        border-right: 1px solid #d8e2da;
        padding: 10px 12px;
      }

      .table thead th:last-child {
        border-right: none;
      }

      .table tbody td {
        padding: 10px 12px;
        border-top: 1px solid #d8e2da;
        border-right: 1px solid #d8e2da;
        vertical-align: middle;
      }

      .table tbody td:last-child {
        border-right: none;
      }

      .bin-cell-inner {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 10px;
      }

      .row-bin-btn {
        background: transparent !important;
        border: none !important;
        box-shadow: none !important;
        color: #8a9990;
        padding: 2px 4px !important;
        font-size: 13px;
        line-height: 1;
        opacity: 0.7;
        transition: color 0.15s ease, opacity 0.15s ease;
      }

      .table tbody tr:hover .row-bin-btn {
        opacity: 1;
      }

      .row-bin-btn:hover,
      .row-bin-btn:focus {
        color: #b43b3b !important;
        outline: none !important;
      }

      .table-striped > tbody > tr:nth-of-type(odd) {
        background-color: #ffffff;
      }

      hr {
        border-top: 1px solid #d8e2da;
        margin: 26px 0;
      }

      @media (max-width: 767px) {
        .main-panel {
          padding: 16px 0 0 0;
        }
      }
    "))
  ),
  
  div(
    class = "app-header",
    h2("Smart Agriculture and Crop Monitoring System"),
    p("Manage your agricultural information in one place")
  ),
  
  sidebarLayout(
    
    sidebarPanel(
      
      radioButtons(
        "page",
        label = NULL,
        choiceNames = list(
          tagList(icon("chart-pie", class = "fa-fw"), span("Overview", style = "margin-left: 10px;")),
          tagList(icon("tractor", class = "fa-fw"), span("Farm Management", style = "margin-left: 10px;")),
          tagList(icon("vector-square", class = "fa-fw"), span("Field Management", style = "margin-left: 10px;")),
          tagList(icon("seedling", class = "fa-fw"), span("Crop Management", style = "margin-left: 10px;")),
          tagList(icon("layer-group", class = "fa-fw"), span("Soil Records", style = "margin-left: 10px;")),
          tagList(icon("cloud-sun", class = "fa-fw"), span("Weather Records", style = "margin-left: 10px;")),
          tagList(icon("chart-line", class = "fa-fw"), span("Crop Growth Records", style = "margin-left: 10px;"))
        ),
        choiceValues = list(
          "Dashboard",
          "Farm Management",
          "Field Management",
          "Crop Management",
          "Soil Records",
          "Weather Records",
          "Crop Monitoring"
        )
      ),
      
      width = 3
    ),
    
    mainPanel(
      class = "main-panel",
      uiOutput("page_title"),
      uiOutput("page_content"),
      width = 9
    )
  )
)

# 4. SERVER LOGIC

server <- function(input, output, session) {
  
  # Load datasets
  farms_data <- reactiveVal(load_data("farms.csv"))
  fields_data <- reactiveVal(load_data("fields.csv"))
  crops_data <- reactiveVal(load_data("crops.csv"))
  cycles_data <- reactiveVal(load_data("crop_cycles.csv"))
  soil_data <- reactiveVal(load_data("soil_data.csv"))
  weather_data <- reactiveVal(load_data("weather_data.csv"))
  monitoring_data <- reactiveVal(load_data("crop_monitoring.csv"))
  
  # Pending deletion state for confirmation modal
  pending_delete <- reactiveVal(NULL)
  
  observeEvent(input$delete_record, {
    req(input$delete_record$type, input$delete_record$id)
    target_type <- as.character(input$delete_record$type)
    target_id <- trimws(as.character(input$delete_record$id))
    pending_delete(list(type = target_type, id = target_id))
    showModal(
      modalDialog(
        title = "Confirm Deletion",
        paste0("Delete ", target_type, " record ", target_id, "?"),
        footer = tagList(
          modalButton("Cancel"),
          actionButton("confirm_delete", "Delete", class = "btn-danger")
        ),
        easyClose = TRUE
      )
    )
  }, ignoreInit = TRUE)
  
  # 5. PAGE TITLE
  
  output$page_title <- renderUI({
    page_names <- c(
      "Dashboard" = "Overview",
      "Farm Management" = "Farm Management",
      "Field Management" = "Field Management",
      "Crop Management" = "Crop Management",
      "Soil Records" = "Soil Records",
      "Weather Records" = "Weather Records",
      "Crop Monitoring" = "Crop Growth Records"
    )
    
    page_descriptions <- c(
      "Farm Management" = "Create, review, and manage farms included in your workspace.",
      "Field Management" = "Organise fields under their respective farms and record field details.",
      "Crop Management" = "Maintain the crop list and record crop cultivation by field.",
      "Soil Records" = "Add and review soil observations associated with each field.",
      "Weather Records" = "Add and review weather observations for each registered farm.",
      "Crop Monitoring" = "Record and review crop growth observations for each field."
    )
    
    if (input$page == "Dashboard") {
      h2(class = "page-heading", unname(page_names[input$page]))
    } else {
      tagList(
        h2(class = "page-heading", unname(page_names[input$page])),
        p(class = "page-description", unname(page_descriptions[input$page]))
      )
    }
  })
  
  # 6. PAGE CONTENT (passes current choices directly on tab switch)
  
  output$page_content <- renderUI({
    current_farms <- farms_data()
    farm_choices <- if (nrow(current_farms) == 0) {
      c("No farms registered yet" = "")
    } else {
      setNames(current_farms$farm_id, paste(current_farms$farm_name, current_farms$farm_id))
    }
    
    current_fields <- fields_data()
    field_choices <- if (nrow(current_fields) == 0) {
      c("No fields registered yet" = "")
    } else {
      setNames(current_fields$field_id, paste(current_fields$field_name, current_fields$field_id))
    }
    
    current_crops <- crops_data()
    crop_choices <- if (nrow(current_crops) == 0) {
      c("No crops registered yet" = "")
    } else {
      setNames(current_crops$crop_id, paste(current_crops$crop_name, current_crops$crop_id))
    }
    
    if (input$page == "Dashboard") {
      tagList(
        fluidRow(
          column(4, div(class = "metric-card", div(class = "metric-label", "FARM RECORDS"), div(class = "metric-value", nrow(farms_data())))),
          column(4, div(class = "metric-card", div(class = "metric-label", "FIELD RECORDS"), div(class = "metric-value", nrow(fields_data())))),
          column(4, div(class = "metric-card", div(class = "metric-label", "CROP CULTIVATION RECORDS"), div(class = "metric-value", nrow(cycles_data()))))
        ),
        fluidRow(
          column(4, div(class = "metric-card", div(class = "metric-label", "SOIL RECORDS"), div(class = "metric-value", nrow(soil_data())))),
          column(4, div(class = "metric-card", div(class = "metric-label", "WEATHER RECORDS"), div(class = "metric-value", nrow(weather_data())))),
          column(4, div(class = "metric-card", div(class = "metric-label", "CROP GROWTH RECORDS"), div(class = "metric-value", nrow(monitoring_data()))))
        )
      )
    } else if (input$page == "Farm Management") {
      tagList(
        div(
          class = "content-box",
          h3(class = "section-heading", "Add Farm Details"),
          fluidRow(
            column(4, textInput("farm_name", "Farm Name", width = "100%")),
            column(4, textInput("location", "Farm Location", width = "100%")),
            column(4, numericInput("farm_area", "Total Farm Area (Acres)", value = 1, min = 0.01, width = "100%"))
          ),
          actionButton("save_farm", "Add Farm", class = "btn-success")
        ),
        div(
          class = "content-box",
          h3(class = "section-heading", "Farm Directory"),
          uiOutput("farm_table")
        )
      )
    } else if (input$page == "Field Management") {
      tagList(
        div(
          class = "content-box",
          h3(class = "section-heading", "Add Field Details"),
          fluidRow(
            column(3, selectInput("field_farm_id", "Farm", choices = farm_choices, width = "100%")),
            column(3, textInput("field_name", "Field Name", width = "100%")),
            column(3, numericInput("field_area", "Field Area (acres)", value = 1, min = 0.01, width = "100%")),
            column(3, selectInput("soil_type", "Soil Type", choices = c("Loamy", "Clay", "Sandy", "Silty", "Other"), width = "100%"))
          ),
          actionButton("save_field", "Add Field", class = "btn-success")
        ),
        div(
          class = "content-box",
          h3(class = "section-heading", "Field Directory"),
          uiOutput("field_table")
        )
      )
    } else if (input$page == "Crop Management") {
      tagList(
        div(
          class = "content-box",
          h3(class = "section-heading", "Add Crop Details"),
          fluidRow(
            column(6, textInput("crop_name", "Crop Name", width = "100%")),
            column(6, selectInput("crop_category", "Crop Category", choices = c("Cereal", "Vegetable", "Fruit", "Oilseed", "Pulse", "Other"), width = "100%"))
          ),
          actionButton("save_crop", "Add Crop", class = "btn-success")
        ),
        div(
          class = "content-box",
          h3(class = "section-heading", "Crop Catalogue"),
          uiOutput("crop_table")
        ),
        div(
          class = "content-box",
          h3(class = "section-heading", "Add Cultivation Details"),
          fluidRow(
            column(4, selectInput("cycle_field_id", "Field", choices = field_choices, width = "100%")),
            column(4, selectInput("cycle_crop_id", "Crop", choices = crop_choices, width = "100%")),
            column(4, dateInput("planting_date", "Planting Date", value = Sys.Date(), width = "100%"))
          ),
          actionButton("save_cycle", "Save Cultivation Details", class = "btn-success")
        ),
        div(
          class = "content-box",
          h3(class = "section-heading", "Cultivation History"),
          uiOutput("cycle_table")
        )
      )
    } else if (input$page == "Soil Records") {
      tagList(
        div(
          class = "content-box",
          h3(class = "section-heading", "Add Soil Observation"),
          fluidRow(
            column(6, selectInput("soil_field_id", "Field", choices = field_choices, width = "100%")),
            column(6, dateInput("reading_date", "Observation Date", value = Sys.Date(), width = "100%"))
          ),
          fluidRow(
            column(4, numericInput("moisture", "Soil Moisture (%)", value = 35, min = 0, max = 100, width = "100%")),
            column(4, numericInput("temperature", "Soil Temperature (°C)", value = 25, min = -10, max = 60, width = "100%")),
            column(4, numericInput("soil_ph", "Soil pH", value = 6.5, min = 0, max = 14, width = "100%"))
          ),
          actionButton("save_soil", "Save Soil Observation", class = "btn-success")
        ),
        div(
          class = "content-box",
          h3(class = "section-heading", "Soil Observation History"),
          uiOutput("soil_table")
        )
      )
    } else if (input$page == "Weather Records") {
      tagList(
        div(
          class = "content-box",
          h3(class = "section-heading", "Add Weather Observation"),
          p(class = "text-muted", "Enter the weather conditions recorded for a farm."),
          fluidRow(
            column(6, selectInput("weather_farm_id", "Farm", choices = farm_choices, width = "100%")),
            column(6, dateInput("weather_date", "Observation Date", value = Sys.Date(), width = "100%"))
          ),
          fluidRow(
            column(4, numericInput("weather_temperature", "Air Temperature (°C)", value = 25, min = -50, max = 60, width = "100%")),
            column(4, numericInput("weather_rainfall", "Rainfall (mm)", value = 0, min = 0, width = "100%")),
            column(4, numericInput("weather_humidity", "Relative Humidity (%)", value = 70, min = 0, max = 100, width = "100%"))
          ),
          actionButton("save_weather", "Save Weather Observation", class = "btn-success")
        ),
        div(
          class = "content-box",
          h3(class = "section-heading", "Weather Observation History"),
          uiOutput("weather_table")
        )
      )
    } else if (input$page == "Crop Monitoring") {
      tagList(
        div(
          class = "content-box",
          h3(class = "section-heading", "Add Crop Growth Observation"),
          p(class = "text-muted", "Record the observed growth stage and project-defined health index for a field."),
          fluidRow(
            column(3, selectInput("monitoring_field_id", "Field", choices = field_choices, width = "100%")),
            column(3, dateInput("monitoring_date", "Observation Date", value = Sys.Date(), width = "100%")),
            column(3, selectInput("growth_stage", "Growth Stage", choices = c("Seedling", "Vegetative", "Flowering", "Fruiting", "Maturity", "Harvested"), width = "100%")),
            column(3, numericInput("health_index", "Health Index (0–100)", value = 80, min = 0, max = 100, width = "100%"))
          ),
          actionButton("save_monitoring", "Save Crop Observation", class = "btn-success")
        ),
        div(
          class = "content-box",
          h3(class = "section-heading", "Crop Growth Observation History"),
          uiOutput("monitoring_table")
        )
      )
    }
  })
  
  # 7. LIVE DROPDOWN SYNC (when staying on the same tab)
  
  observe({
    current <- farms_data()
    choices <- if (nrow(current) == 0) {
      c("No farms registered yet" = "")
    } else {
      setNames(current$farm_id, paste(current$farm_name, current$farm_id))
    }
    updateSelectInput(session, "field_farm_id", choices = choices)
    updateSelectInput(session, "weather_farm_id", choices = choices)
  })
  
  observe({
    current_fields <- fields_data()
    field_choices <- if (nrow(current_fields) == 0) {
      c("No fields registered yet" = "")
    } else {
      setNames(current_fields$field_id, paste(current_fields$field_name, current_fields$field_id))
    }
    updateSelectInput(session, "cycle_field_id", choices = field_choices)
    updateSelectInput(session, "soil_field_id", choices = field_choices)
    updateSelectInput(session, "monitoring_field_id", choices = field_choices)
    
    current_crops <- crops_data()
    crop_choices <- if (nrow(current_crops) == 0) {
      c("No crops registered yet" = "")
    } else {
      setNames(current_crops$crop_id, paste(current_crops$crop_name, current_crops$crop_id))
    }
    updateSelectInput(session, "cycle_crop_id", choices = crop_choices)
  })
  
  # 9. REGISTER FARM
  
  observeEvent(input$save_farm, {
    farm_name <- trimws(input$farm_name)
    location <- trimws(input$location)
    farm_area <- input$farm_area
    
    if (farm_name == "" || location == "") {
      showNotification("Enter farm name and location.", type = "error")
      return()
    }
    if (length(farm_area) != 1 || !is.finite(farm_area) || farm_area <= 0) {
      showNotification("Enter a valid positive farm area.", type = "error")
      return()
    }
    
    current <- farms_data()
    new_farm <- data.frame(
      farm_id = generate_id(current$farm_id, "F"),
      farm_name = farm_name,
      location = location,
      total_area_acres = farm_area
    )
    updated <- rbind(current, new_farm)
    write.csv(updated, "data/farms.csv", row.names = FALSE)
    farms_data(updated)
    
    updateTextInput(session, "farm_name", value = "")
    updateTextInput(session, "location", value = "")
    updateNumericInput(session, "farm_area", value = 1)
    showNotification(paste("Farm registered! ID:", new_farm$farm_id), type = "message")
  })
  
  # 10. REGISTER FIELD
  
  observeEvent(input$save_field, {
    farm_id <- input$field_farm_id
    field_name <- trimws(input$field_name)
    field_area <- input$field_area
    current_farms <- farms_data()
    current_fields <- fields_data()
    
    if (is.null(farm_id) || !nzchar(farm_id) || !farm_id %in% current_farms$farm_id) {
      showNotification("Add a farm first, then select a valid farm.", type = "error")
      return()
    }
    if (field_name == "") {
      showNotification("Enter a field name.", type = "error")
      return()
    }
    if (length(field_area) != 1 || !is.finite(field_area) || field_area <= 0) {
      showNotification("Enter a valid field area.", type = "error")
      return()
    }
    
    farm_record <- current_farms[current_farms$farm_id == farm_id, ]
    allocated <- sum(current_fields$area_acres[current_fields$farm_id == farm_id])
    if (allocated + field_area > farm_record$total_area_acres[1]) {
      showNotification("Field area exceeds the remaining farm area.", type = "error")
      return()
    }
    
    new_field <- data.frame(
      field_id = generate_id(current_fields$field_id, "FLD"),
      farm_id = farm_id,
      field_name = field_name,
      area_acres = field_area,
      soil_type = input$soil_type
    )
    updated <- rbind(current_fields, new_field)
    write.csv(updated, "data/fields.csv", row.names = FALSE)
    fields_data(updated)
    
    updateTextInput(session, "field_name", value = "")
    updateNumericInput(session, "field_area", value = 1)
    showNotification(paste("Field registered! ID:", new_field$field_id), type = "message")
  })
  
  # 11. REGISTER CROP
  
  observeEvent(input$save_crop, {
    crop_name <- trimws(input$crop_name)
    if (crop_name == "") {
      showNotification("Please enter a crop name.", type = "error")
      return()
    }
    current <- crops_data()
    if (any(tolower(current$crop_name) == tolower(crop_name))) {
      showNotification("This crop is already registered.", type = "error")
      return()
    }
    new_crop <- data.frame(
      crop_id = generate_id(current$crop_id, "C"),
      crop_name = crop_name,
      crop_category = input$crop_category
    )
    updated <- rbind(current, new_crop)
    write.csv(updated, "data/crops.csv", row.names = FALSE)
    crops_data(updated)
    updateTextInput(session, "crop_name", value = "")
    showNotification(paste("Crop registered! ID:", new_crop$crop_id), type = "message")
  })
  
  # 12. SAVE CULTIVATION RECORD
  
  observeEvent(input$save_cycle, {
    field_id <- input$cycle_field_id
    crop_id <- input$cycle_crop_id
    planting_date <- input$planting_date
    
    if (is.null(field_id) || !nzchar(field_id) || !field_id %in% fields_data()$field_id) {
      showNotification("Select a valid field.", type = "error")
      return()
    }
    if (is.null(crop_id) || !nzchar(crop_id) || !crop_id %in% crops_data()$crop_id) {
      showNotification("Select a valid crop.", type = "error")
      return()
    }
    if (is.null(planting_date) || is.na(planting_date)) {
      showNotification("Select a planting date.", type = "error")
      return()
    }
    
    current <- cycles_data()
    new_cycle <- data.frame(
      cycle_id = generate_id(current$cycle_id, "CY"),
      field_id = field_id,
      crop_id = crop_id,
      planting_date = format(planting_date, "%Y-%m-%d")
    )
    updated <- rbind(current, new_cycle)
    write.csv(updated, "data/crop_cycles.csv", row.names = FALSE)
    cycles_data(updated)
    showNotification(paste("Cultivation record saved! ID:", new_cycle$cycle_id), type = "message")
  })
  
  # 13. SAVE SOIL OBSERVATION
  
  observeEvent(input$save_soil, {
    field_id <- input$soil_field_id
    reading_date <- input$reading_date
    moisture <- input$moisture
    temperature <- input$temperature
    ph <- input$soil_ph
    
    if (is.null(field_id) || !nzchar(field_id) || !field_id %in% fields_data()$field_id) {
      showNotification("Please select a valid field.", type = "error")
      return()
    }
    if (is.null(reading_date) || is.na(reading_date)) {
      showNotification("Please select an observation date.", type = "error")
      return()
    }
    if (length(moisture) != 1 || !is.finite(moisture) || moisture < 0 || moisture > 100) {
      showNotification("Moisture must be between 0 and 100.", type = "error")
      return()
    }
    if (length(temperature) != 1 || !is.finite(temperature) || temperature < -10 || temperature > 60) {
      showNotification("Enter a temperature within the configured range.", type = "error")
      return()
    }
    if (length(ph) != 1 || !is.finite(ph) || ph < 0 || ph > 14) {
      showNotification("Soil pH must be between 0 and 14.", type = "error")
      return()
    }
    
    current <- soil_data()
    new_record <- data.frame(
      reading_id = generate_id(current$reading_id, "S"),
      field_id = field_id,
      reading_date = format(reading_date, "%Y-%m-%d"),
      moisture_percent = moisture,
      temperature_C = temperature,
      pH = ph
    )
    updated <- rbind(current, new_record)
    write.csv(updated, "data/soil_data.csv", row.names = FALSE)
    soil_data(updated)
    
    updateNumericInput(session, "moisture", value = 35)
    updateNumericInput(session, "temperature", value = 25)
    updateNumericInput(session, "soil_ph", value = 6.5)
    showNotification(paste("Soil record successfully saved! Reading ID:", new_record$reading_id), type = "message")
  })
  
  # 14. SAVE WEATHER OBSERVATION
  
  observeEvent(input$save_weather, {
    farm_id <- input$weather_farm_id
    observation_date <- input$weather_date
    temperature <- input$weather_temperature
    rainfall <- input$weather_rainfall
    humidity <- input$weather_humidity
    
    if (is.null(farm_id) || !nzchar(farm_id) || !farm_id %in% farms_data()$farm_id) {
      showNotification("Add a farm first, then select a valid farm.", type = "error")
      return()
    }
    if (is.null(observation_date) || is.na(observation_date)) {
      showNotification("Please select an observation date.", type = "error")
      return()
    }
    if (length(temperature) != 1 || !is.finite(temperature) || temperature < -50 || temperature > 60) {
      showNotification("Enter an air temperature between -50 and 60 °C.", type = "error")
      return()
    }
    if (length(rainfall) != 1 || !is.finite(rainfall) || rainfall < 0) {
      showNotification("Rainfall must be zero or a positive number.", type = "error")
      return()
    }
    if (length(humidity) != 1 || !is.finite(humidity) || humidity < 0 || humidity > 100) {
      showNotification("Relative humidity must be between 0 and 100%.", type = "error")
      return()
    }
    
    current <- weather_data()
    new_record <- data.frame(
      weather_id = generate_id(current$weather_id, "W"),
      farm_id = farm_id,
      observation_date = format(observation_date, "%Y-%m-%d"),
      temperature_C = temperature,
      rainfall_mm = rainfall,
      humidity_percent = humidity
    )
    updated <- rbind(current, new_record)
    write.csv(updated, "data/weather_data.csv", row.names = FALSE)
    weather_data(updated)
    
    updateNumericInput(session, "weather_temperature", value = 25)
    updateNumericInput(session, "weather_rainfall", value = 0)
    updateNumericInput(session, "weather_humidity", value = 70)
    showNotification(paste("Weather observation saved! ID:", new_record$weather_id), type = "message")
  })
  
  # 15. SAVE CROP GROWTH OBSERVATION
  
  observeEvent(input$save_monitoring, {
    field_id <- input$monitoring_field_id
    observation_date <- input$monitoring_date
    growth_stage_value <- input$growth_stage
    health <- input$health_index
    
    if (is.null(field_id) || !nzchar(field_id) || !field_id %in% fields_data()$field_id) {
      showNotification("Please select a valid field.", type = "error")
      return()
    }
    if (is.null(observation_date) || is.na(observation_date)) {
      showNotification("Please select an observation date.", type = "error")
      return()
    }
    if (is.null(growth_stage_value) || !nzchar(growth_stage_value)) {
      showNotification("Please select a crop growth stage.", type = "error")
      return()
    }
    if (length(health) != 1 || !is.finite(health) || health < 0 || health > 100) {
      showNotification("Health index must be between 0 and 100.", type = "error")
      return()
    }
    
    current <- monitoring_data()
    id_col <- if ("observation_id" %in% names(current)) "observation_id" else "monitoring_id"
    date_col <- if ("date" %in% names(current)) "date" else "observation_date"
    prefix <- if (id_col == "observation_id") "O" else "M"
    
    new_record <- data.frame(
      id_val = generate_id(current[[id_col]], prefix),
      field_id = field_id,
      date_val = format(observation_date, "%Y-%m-%d"),
      growth_stage = growth_stage_value,
      health_index = health,
      stringsAsFactors = FALSE
    )
    names(new_record)[c(1, 3)] <- c(id_col, date_col)
    
    updated <- rbind(current, new_record)
    write.csv(updated, "data/crop_monitoring.csv", row.names = FALSE)
    monitoring_data(updated)
    
    updateNumericInput(session, "health_index", value = 80)
    showNotification(paste("Crop growth observation saved! ID:", new_record[[id_col]]), type = "message")
  })
  
  # 15b. EXECUTE CONFIRMED DELETION (UNRESTRICTED)
  
  observeEvent(input$confirm_delete, {
    target <- pending_delete()
    removeModal()
    if (is.null(target)) return()
    
    target_id <- trimws(as.character(target$id))
    
    save_and_set <- function(df, id_col, file_path, setter) {
      keep <- trimws(as.character(df[[id_col]])) != target_id
      updated <- df[keep, , drop = FALSE]
      res <- tryCatch({
        write.csv(updated, file_path, row.names = FALSE)
        TRUE
      }, error = function(e) {
        showNotification(paste("Save failed:", e$message), type = "error")
        FALSE
      })
      if (res) {
        setter(updated)
        showNotification(paste("Deleted", target$type, target_id), type = "message")
      }
    }
    
    if (target$type == "farm") {
      save_and_set(farms_data(), "farm_id", "data/farms.csv", farms_data)
    } else if (target$type == "field") {
      save_and_set(fields_data(), "field_id", "data/fields.csv", fields_data)
    } else if (target$type == "crop") {
      save_and_set(crops_data(), "crop_id", "data/crops.csv", crops_data)
    } else if (target$type == "cycle") {
      save_and_set(cycles_data(), "cycle_id", "data/crop_cycles.csv", cycles_data)
    } else if (target$type == "soil") {
      save_and_set(soil_data(), "reading_id", "data/soil_data.csv", soil_data)
    } else if (target$type == "weather") {
      save_and_set(weather_data(), "weather_id", "data/weather_data.csv", weather_data)
    } else if (target$type == "monitoring") {
      df <- monitoring_data()
      id_col <- if ("observation_id" %in% names(df)) "observation_id" else "monitoring_id"
      save_and_set(df, id_col, "data/crop_monitoring.csv", monitoring_data)
    }
    
    pending_delete(NULL)
  })
  
  # 16. RENDER DATA TABLES WITH INLINE BIN ICON
  
  output$farm_table <- renderUI({
    render_deletable_table(farms_data(), "farm_id", "farm")
  })
  
  output$field_table <- renderUI({
    render_deletable_table(fields_data(), "field_id", "field")
  })
  
  output$crop_table <- renderUI({
    render_deletable_table(crops_data(), "crop_id", "crop")
  })
  
  output$cycle_table <- renderUI({
    render_deletable_table(cycles_data(), "cycle_id", "cycle")
  })
  
  output$soil_table <- renderUI({
    render_deletable_table(soil_data(), "reading_id", "soil")
  })
  
  output$weather_table <- renderUI({
    render_deletable_table(weather_data(), "weather_id", "weather")
  })
  
  output$monitoring_table <- renderUI({
    df <- monitoring_data()
    id_col <- if ("observation_id" %in% names(df)) "observation_id" else "monitoring_id"
    render_deletable_table(df, id_col, "monitoring")
  })
}

# 17. RUN APPLICATION

shinyApp(ui = ui, server = server)