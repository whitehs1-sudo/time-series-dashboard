library(shiny)
library(ggplot2)
library(dplyr)
library(readxl)
library(randomForest)
library(nnet)
library(tidyr)

# -----------------------------
# Load Data
# -----------------------------
data <- read_excel("final_data.xlsx")

series_list <- list(
  "Enrollment" = data$Enrollment,
  "Retention Rate" = data$`Retention Rate`,
  "Graduation Rate" = data$`Graduation Rate`
)

years <- data$Year

# -----------------------------
# Safe Forecast Plot Function
# -----------------------------
plot_forecast <- function(ts_data, fc, title) {
  years_all <- c(time(ts_data), max(time(ts_data)) + 1:length(fc))
  values <- c(as.numeric(ts_data), as.numeric(fc))
  type <- c(rep("Actual", length(ts_data)), rep("Forecast", length(fc)))
  
  df_plot <- data.frame(Year = years_all, Value = values, Type = type)
  
  ggplot(df_plot, aes(Year, Value, color = Type)) +
    geom_line(linewidth = 1.2) +
    geom_point(size = 2) +
    scale_color_manual(values = c("Actual" = "black", "Forecast" = "blue")) +
    theme_minimal() +
    ggtitle(title)
}

# -----------------------------
# UI
# -----------------------------
ui <- fluidPage(
  titlePanel("Time Series Forecasting Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
      selectInput("series", "Select Series:",
                  choices = c("Enrollment", "Retention Rate", "Graduation Rate")),
      sliderInput("horizon", "Forecast Horizon:", min = 1, max = 5, value = 3)
    ),
    
    mainPanel(
      tabsetPanel(
        tabPanel("Forecast Plot", plotOutput("forecastPlot")),
        tabPanel("Residual Diagnostics", plotOutput("residPlot"), plotOutput("acfPlot")),
        tabPanel("Accuracy Table", tableOutput("accTable"))
      )
    )
  )
)

# -----------------------------
# Server
# -----------------------------
server <- function(input, output) {
  
  ts_data <- reactive({
    ts(series_list[[input$series]], start = 2015, frequency = 1)
  })
  
  model_results <- reactive({
    ts_obj <- ts_data()
    h <- input$horizon
    
    # SES
    ses <- HoltWinters(ts_obj, beta = FALSE, gamma = FALSE)
    fc_ses <- predict(ses, n.ahead = h)
    
    # Holt
    holt <- HoltWinters(ts_obj, gamma = FALSE)
    fc_holt <- predict(holt, n.ahead = h)
    
    # ARIMA
    ar <- arima(ts_obj, order = c(1,1,1))
    fc_arima <- predict(ar, n.ahead = h)$pred
    
    # ML (lagged)
    df_ml <- data.frame(
      y = as.numeric(ts_obj),
      lag = dplyr::lag(as.numeric(ts_obj))
    ) %>% drop_na()
    
    train <- df_ml[1:(nrow(df_ml)-h), ]
    test  <- df_ml[(nrow(df_ml)-h+1):nrow(df_ml), ]
    
    rf <- randomForest(y ~ lag, data = train)
    rf_pred <- predict(rf, newdata = test)
    
    nn <- nnet(y ~ lag, data = train, size = 3, linout = TRUE)
    nn_pred <- predict(nn, newdata = test)
    
    list(
      ses = fc_ses,
      holt = fc_holt,
      arima = fc_arima,
      rf = rf_pred,
      nn = nn_pred,
      arima_model = ar
    )
  })
  
  # -----------------------------
  # Forecast Plot
  # -----------------------------
  output$forecastPlot <- renderPlot({
    res <- model_results()
    plot_forecast(ts_data(), res$holt, paste("Forecast for", input$series))
  })
  
  # -----------------------------
  # Residual Diagnostics
  # -----------------------------
  output$residPlot <- renderPlot({
    res <- residuals(model_results()$arima_model)
    plot(res, type = "l", main = "ARIMA Residuals")
  })
  
  output$acfPlot <- renderPlot({
    res <- residuals(model_results()$arima_model)
    acf(res, main = "Residual ACF")
  })
  
  # -----------------------------
  # Accuracy Table
  # -----------------------------
  output$accTable <- renderTable({
    res <- model_results()
    h <- input$horizon
    actual <- tail(ts_data(), h)
    
    data.frame(
      Model = c("SES", "Holt", "ARIMA", "RF", "NN"),
      RMSE = c(
        sqrt(mean((actual - res$ses)^2)),
        sqrt(mean((actual - res$holt)^2)),
        sqrt(mean((actual - res$arima)^2)),
        sqrt(mean((actual - res$rf)^2)),
        sqrt(mean((actual - res$nn)^2))
      )
    )
  })
}

shinyApp(ui = ui, server = server)
