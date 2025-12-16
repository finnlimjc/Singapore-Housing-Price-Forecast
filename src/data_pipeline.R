library(tidyverse)

## Data Pipeline
### Dates
create_dates <- function(df){
  df$month_num <- factor(df$month_num, levels = sort(unique(df$month_num)))
  df$quarter <- as.factor(ceiling(as.integer(df$month_num) / 3))
  return(df)
}

### Locations
map_mature_estate <- function(df){
  # Map towns to maturity
  maturity_map <- c(
    "ANG MO KIO"     = "Mature",
    "BEDOK"          = "Mature",
    "BISHAN"         = "Mature",
    "BUKIT BATOK"    = "Mature",
    "BUKIT MERAH"    = "Mature",
    "BUKIT PANJANG"  = "Non-mature",
    "BUKIT TIMAH"    = "Mature",
    "CENTRAL AREA"   = "Mature",
    "CHOA CHU KANG"  = "Non-mature",
    "GEYLANG"        = "Mature",
    "CLEMENTI"       = "Mature",
    "HOUGANG"        = "Non-mature",
    "JURONG EAST"    = "Non-mature",
    "JURONG WEST"    = "Non-mature",
    "KALLANG/WHAMPOA"= "Mature",
    "MARINE PARADE"  = "Mature",
    "PASIR RIS"      = "Mature",
    "PUNGGOL"        = "Non-mature",
    "QUEENSTOWN"     = "Mature",
    "SEMBAWANG"      = "Non-mature",
    "SENGKANG"       = "Non-mature",
    "SERANGOON"      = "Mature",
    "TAMPINES"       = "Mature",
    "TOA PAYOH"      = "Mature",
    "WOODLANDS"      = "Non-mature",
    "YISHUN"         = "Non-mature"
  )
  
  df$maturity <- as.factor(maturity_map[df$town])
  return(df)
}

map_regions <- function(df){
  #Map towns to regions
  df <- df %>%
    mutate(region = case_when(
      town %in% c("ANG MO KIO", "BISHAN", "BUKIT MERAH", "BUKIT TIMAH",
                  "CENTRAL AREA", "GEYLANG", "KALLANG/WHAMPOA", 
                  "MARINE PARADE", "QUEENSTOWN", "TOA PAYOH")~"Central",
      
      town %in% c("BEDOK", "PASIR RIS", "TAMPINES")~"East",
      
      town %in% c("SEMBAWANG", "WOODLANDS", "YISHUN")~"North",
      
      town %in% c("HOUGANG", "PUNGGOL", 
                  "SENGKANG","SERANGOON")~"North-East",
      
      town %in% c("BUKIT BATOK", "BUKIT PANJANG", "CHOA CHU KANG",
                  "CLEMENTI", "JURONG EAST", "JURONG WEST")~"West Region"
    ))
  
  df$region <- as.factor(df$region)
  return(df)
}

### Storeys
convert_storey <- function(df){
  #Extract list of numbers and get the average
  df$storey_mid <- str_extract_all(df$storey_range, "\\d+") |>
    lapply(as.numeric) |>
    sapply(mean)
  
  df$storey_group <- cut(df$storey_mid,
                         breaks = c(0, 4, 8, 14, Inf),
                         labels = c("Low", "Mid", "High", "Very High"),
                         right = TRUE)
  
  df$storey_group <- factor(df$storey_group,
                            levels = c("Low", "Mid", "High", "Very High"),
                            ordered = TRUE)
  
  return(df)
}

### Lease
lease_to_years_decimal <- function(df) {
  x <- df$remaining_lease
  years <- as.numeric(str_extract(x, "\\d+")) #First sequence of digits
  
  #Find digits preceded by a space and followed by "month"
  months <- as.numeric(str_extract(x, "(?<= )\\d+(?= month)"))
  
  months[is.na(months)] <- 0
  df$remaining_lease <- years+months/12
  return(df)
}

### Flat Type
convert_flat_type <- function(df){
  df$flat_type <- factor(df$flat_type,
                         levels = c("1 ROOM", "2 ROOM", "3 ROOM", 
                                    "4 ROOM", "5 ROOM", "EXECUTIVE",
                                    "MULTI-GENERATION"),
                         ordered = TRUE)
  return(df)
}

### Flat Model
group_flat_model <- function(df){
  df$flat_model[df$flat_model %in% c(
    "Maisonette", "Improved-Maisonette"
  )] <- "Maisonette"
  
  df$flat_model[df$flat_model %in% c(
    "Premium Apartment", "Premium Apartment Loft", "Premium Maisonette"
  )] <- "Premium"
  
  df$flat_model[df$flat_model %in% c(
    "2-room", "3Gen", "DBSS", "Type S1", "Type S2"
  )] <- "Special"
  
  df$flat_model[df$flat_model %in% c(
    "Model A", "Model A-Maisonette", "Model A2"
  )] <- "Model A"
  
  df$flat_model[df$flat_model %in% c(
    "Multi Generation", "New Generation")] <- "Generation"
  
  df$flat_model <- as.factor(df$flat_model)
  return(df)
}

### Pipeline
data_pipeline <- function(df){
  df_new <- df |>
    create_dates() |>
    map_mature_estate() |>
    map_regions() |>
    convert_storey() |>
    lease_to_years_decimal() |>
    convert_flat_type() |>
    group_flat_model()
  
  return(df_new)
}

scale_df <- function(df){
  scaled_df <- df %>%
    mutate(
      floor_area_sqm = log(floor_area_sqm),
      remaining_lease = (remaining_lease - 0)/(99 - 0),
      resale_price = log(resale_price)
    )
  
  return(scaled_df)
}