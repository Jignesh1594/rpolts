install.packages("devtools")

devtools::install_github(
  "h-a-graham/rayvista",
  dependencies = T
)

devtools::install_github(
  "jhollist/elevatr"
)

install.packages("remotes")

remotes::install_github(
  "tylermorganwall/rayshader"
)

remotes::install_github(
  "tylermorganwall/rayrender"
)

remotes::install_github(
  "dmurdoch/rgl"
)



libs <- c(
  "rayvista", "elevatr",
  "rayshader", "sf")

#install_libs <- libs %in% rownames(install.packages())
#if (any(install_libs == F)){
#  install.packages(libs[!install_libs])
#}

# Here library is the default function of R not the manual function
invisible(lapply(libs, library, character.only = T))


durmitor_lat <- 43.100
durmitor_long <- 19.0167

# Define object for rayvista

durmitor <- rayvista::plot_3d_vista(
  lat = durmitor_lat,
  long = durmitor_long,
  radius = 3500,
  zscale = 5,
  zoom = 0.8, # if reduce it will zoom in more
  solid = F,
  elevation_detail = 13,
  overlay_detail = 15,
  theta = 0, # how much map is titled so 0 is map will be horizontal
  windowsize = 800
  
)

# render camera to adjust the scene view

rayshader::render_camera(
  zoom = 0.7, theta = 0, phi = 30
)


rayshader::render_highquality(
  filename = "C:/Users/shah0012/OneDrive - Universiteit Utrecht/ML and coding related stuff/milo_examplesdurmitor_highqual.png",
  preview = T,
  light = T, # turn on light in scene
  lightdirection = 225, # here light will come from south west
  lightintensity = 1200,
  lightaltitude = 60,
  interactive = F,
  width = 4000, # in pixels
  height = 4000
  
)


# 120.962563,13.969053,121.022301,14.045669 -- Got it from bboxfinder.com

crsLONGLAT <- "+proj=longlat +datum=WGS84 +no_defs"

# Below function will create bounding box for us
get_area_bbox <- function(){
  xmin <- 120.962563
  ymin <- 13.969053
  xmax <- 121.022301
  ymax <- 14.045669
  
  bbox <- sf::st_sfc(
    sf::st_polygon(
      list(
        cbind(
          c(xmin, xmax, xmax, xmin, xmin),
          c(ymin, ymin, ymax, ymax, ymin)
          
        )
      )
    ), crs = crsLONGLAT
    
  ) |> sf::st_as_sf() #convert to sf object
  
  
  
  return(bbox)
}


taal_box <- get_area_bbox()

# Close the scene of Durmitor
rgl::close3d()

rayvista::plot_3d_vista(
  req_area = taal_box, # because we are working on point but an area,
  phi = 80,
  theta = 0,
  elevation_detail = 13,
  overlay_detail = 16,
  zscale = 1,
  solid = F,
  outlier_filter = .001,
  zoom = 0.65,
  windowsize = c(800, 800)
)



# Try rendering with software rendering
rayshader::render_snapshot(
  filename = "C:/Users/shah0012/OneDrive - Universiteit Utrecht/ML and coding related stuff/milo_examples/taal.png",
  clear = FALSE,
  software_render = TRUE # if it is false then it will GPU rendering, while it is fast but it is depend on graphics driver
)

install.packages("giscoR")

# To get boundaries of country using sf package
get_ireland_sf <- function(){
  ireland_sf <-  giscoR::gisco_get_countries(
    country = "IE",
    resolution = "1"
  ) |> 
    sf::st_transform(crs = crsLONGLAT)
  
  return(ireland_sf)
}
  


ireland_sf <- get_ireland_sf()

get_elevation_data <- function(){
  country_elevation <- elevatr::get_elev_raster(
    locations = ireland_sf,
    z = 7, 
    clip =  "locations"
  )
  return(country_elevation)
}

country_elevation <- get_elevation_data()

names(country_elevation) <- "elevation"

rayvista::plot_3d_vista(
  dem = country_elevation$elevation,
  overlay_detail = 11,
  zscale = 10,
  zoom =  0.8,
  theta = 0,
  phi = 85,
  solid = F,
  windowsize = c(800, 800)
)

rayshader::render_highquality(
  filename = "C:/Users/shah0012/OneDrive - Universiteit Utrecht/ML and coding related stuff/milo_examples/ireland-dem.png",
  preview = T,
  light = T,
  lightdirection = 225,
  lightintensity = 1200,
  lightaltitude = 60,
  parallel = T,
  interactive = F,
  width = 4000,
  height = 4000
)
