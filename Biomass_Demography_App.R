
#runApp("./Desktop/R_Shiny/App-2", display.mode = "showcase")
#install.packages("shiny","bslib")
  
library(shiny)
library(bslib)
library(ggplot2)
#These values form the basis of the allometric equations
#used by the USFS to estimate a tree's biomasss based solely
#on the diameter at breast height (DBH) of a tree. 
#Based on wood density, the values are grouped by "species type",
#and not on individual species specifically.
#These values are from Jennkins et al., 2003:
#https://www.fs.usda.gov/ne/newtown_square/publications/technical_reports/pdfs/2004/ne_gtr319.pdf
allometric_values <- data.frame(
  species_group = c(1,2,3,4,5,6,7,8,9,10),
  var_1 = c(-2.2094,-1.9123,-2.48,-2.0127,-2.0336,
            -2.2304,-2.5384,-2.5356, -2.0773,-0.7152),
  var_2 = c(2.3867, 2.3651,2.4835,2.4342,2.2592,
            2.4435,2.4814,2.4349,2.3323,1.7029))

#test the input dataframe
#input <- data.frame(species = 1, BRM = 27, ESA = 104, noise = 33, seedling_offset = 25)



ui <- page_sidebar(
  title = "Tree Demography and Biomass",
  # Sidebar panel for inputs ----
      sidebar = sidebar(
                #Select species group, based on wood density types from Jennkins et al., 2003
                selectInput(
                 "species",
                 "Select Species Type",
                  choices = list("Aspen/alder/ \n cottonwood/willow" = 1, 
                                 "Soft maple/birch" = 2, 
                                 "Mixed hardwood" = 3,
                                 "Hard maple/oak/hickory/beech" = 4,
                                 "Cedar/larch" = 5,
                                 "Douglas-fir" = 6,
                                 "True fir/hemlock" = 7,
                                 "Pine" = 8,
                                 "Spruce" = 9,
                                 "Juniper/oak/mesquite" = 10),
                  selected = 1
                  ),
                 #Select the BRM, which is effectlively how steep the cross-cohort stem/ha density declines
                 sliderInput(
                 "BRM",
                 "Baseline Relative Mortality \n (%)",
                  min = 0,
                  max = 100,
                  value = 50
                  ),
                 #Select ESA, the y-intercept, or recruitment values of stems entering the system
                 sliderInput(
                   "ESA",
                   "Estimated Sapling Abundance \n (stems/ha)",
                   min = 0,
                   max = 500,
                   value = 50
                 ),
                #Adjust noise around the regression. Shouldn't effect the slope/intercept, but will 
                #have an impact on biomass.
                sliderInput(
                  "noise",
                  "Noise Level (%)",
                  min = 0,
                  max =100,
                  step = 0.1,
                  value = 0
                ),
                #Increase/Decrease the number of saplings. This will not change the slope/intercept,
                #but will impact the biomass
                sliderInput(
                  "seedling_offset",
                  "Recruitemnt Offset \n(%)",
                  min = -100,
                  max =100,
                  step = 0.1,
                  value = 0
                )),
       textOutput("selected_species"),
       textOutput("selected_BRM"),
       textOutput("selected_ESA"),
        value_box(
        title = "Aboveground Biomass (mtu/ha)",
        value = textOutput("biomass"),
        theme = "teal"
        ),
  layout_columns(
    col_widths = c(6,6),
      card(card_header("log scale"), 
           plotOutput("log")),
     card(card_header("Modeled Biomass"),
     plotOutput("biomass_plot")))
)

server <- function(input, output) {
  
  forest_data <- reactive({
    slope_new <- log(1 - (input$BRM / 100)) / 5.08 #calculate slope from the BRM value
    intercept_new <- log(input$ESA) #calculate the y-intercept from the ESA
    
    #Our fake forest size class bins
    SizeClass_mdpt <- as.numeric(c("5.08","10.16","15.24","20.32","25.4","30.48","35.56",
                                   "40.64","45.72","50.8","55.88","60.96","66.04","71.12",
                                   "76.2","81.28","86.36","91.44","96.52","101.6","104.14"))
    
    log_numstem_new <- slope_new * SizeClass_mdpt + intercept_new #Assign log-transformed stem densities
    forest_new <- data.frame(SizeClass_mdpt, log_numstem_new)
    forest_new$numstem_new <- exp(forest_new$log_numstem_new) #Turn log-transformed stem densities into linear ones. Probably not necessary here.
    forest_new$log_numstem_new_noise = (forest_new$log_numstem_new + rnorm(nrow(forest_new), mean = 0, sd = (input$noise)/100)) #add noise, if desired
    forest_new$log_numstem_new_noise[1] =  forest_new$log_numstem_new_noise[1]*(1+input$seedling_offset/100) #Adjust the smallest cohort density
    forest_new$log_numstem_new_noise[2] =  forest_new$log_numstem_new_noise[2]*(1+input$seedling_offset/100) #Adjust the second-smallest cohort density
    forest_new$numstem_new_noise = exp(forest_new$log_numstem_new_noise) #Noise-altered linear densities, probably not needed
    forest_new
  })
  forest_model <- reactive({
    #Produce a regression based on the modeled data. Circular, yes, but it helps with visualization
    lm <- lm(log_numstem_new_noise ~ SizeClass_mdpt, 
             data = forest_data()[-c(1,2), ])
    lm
  })
  output$biomass <- renderText({
    #Use allometric equation to calculate the whole woody aboveground biomass for the stand (mtu/ha)
    values <- allometric_values[allometric_values$species_group == input$species,]
    biomass_df <- data.frame(forest_data())
    biomass_df$predicted_mtu_per_stem <- (exp(values$var_1+values$var_2*log(biomass_df$SizeClass_mdpt))/1000) #in mtus
    biomass_df$agbiomass <- biomass_df$numstem_new_noise*biomass_df$predicted_mtu_per_stem
    biomass <- sum(biomass_df$agbiomass)
    biomass
  })
  output$log <- renderPlot({
    #Plot data
    ggplot(forest_data(), aes(SizeClass_mdpt, log_numstem_new_noise))+
      ylim(-10,10)+
      labs(x = "Binned Size Class (cm, dbh)",
           y = "log(Stems/ha)") +
      geom_point(size = 3, alpha = 0.8, show.legend = FALSE) +
      geom_smooth(method = "lm",
                  color = "blue",
                  data = forest_data()[-c(1,2), ], 
                  aes(x = SizeClass_mdpt, y = log_numstem_new_noise),
                  se = ifelse(summary(forest_model())$coefficients[2, 4] > 0.05, FALSE, TRUE), 
                  linetype = ifelse(summary(forest_model())$coefficients[2, 4] > 0.05, "dashed", "solid"))+
      theme_minimal() 
  })
  biomass_df <- reactive({
    #Same biomass code as above, but I am keeping the dataframe here
    values <- allometric_values[allometric_values$species_group == input$species,]
    biomass_df <- data.frame(forest_data())
    biomass_df$predicted_mtu_per_stem <- (exp(values$var_1+values$var_2*log(biomass_df$SizeClass_mdpt))/1000) #in mtus
    biomass_df$agbiomass <- biomass_df$numstem_new_noise*biomass_df$predicted_mtu_per_stem
    biomass_df
  })
  output$biomass_plot <- renderPlot({
    ggplot(biomass_df(), aes(SizeClass_mdpt, agbiomass))+
      ylim(0,max(biomass_df()$agbiomass)+2) +
      labs(x = "Binned Size Class (cm, dbh)",
           y = "Aboveground Biomass (mtu/ha)") +
      geom_line() +
      geom_point(size = 3, alpha = 0.8, color = "firebrick", show.legend = FALSE) +
      theme_minimal() 
  })
}

shinyApp(ui = ui, server = server)
