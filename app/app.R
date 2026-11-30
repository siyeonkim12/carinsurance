

library(shiny)
library(shinydashboard)
library(plotly)
library(readxl)
library(tidyverse)
library(formattable)

# 데이터 불러오기
car <- read_xls("car.xls")  # 데이터 파일은 저장소에 포함하지 않음
colnames(car)[1] <- 'Kilometers'
car$Kilometers <- as.factor(car$Kilometers)
car$Zone <- as.factor(car$Zone)
car$Make <- as.factor(car$Make)
car$Bonus <- as.factor(car$Bonus)
car$mu <- car$Payment/car$Claims

# Premium 계산 함수
premium <- function(data, deduct, lim, bon, kilo, zz, make){
  glm1 <- glm(
    Claims ~ offset(log(Insured + 1)) + Kilometers + Zone + Bonus + Make +
      Kilometers:Zone + Kilometers:Bonus + Kilometers:Make +
      Zone:Bonus + Zone:Make + Bonus:Make,
    data = car, family = poisson(link = "log")
  )
  
  lm_mod <- glm(
    Payment/Claims ~ Kilometers + Zone + Make + Bonus +
      Kilometers:Zone + Kilometers:Make + Kilometers:Bonus +
      Zone:Make + Zone:Bonus + Make:Bonus,
    data = car, family = Gamma(link = 'log'), weight = car$Claims
  )
  
  data <- data %>% mutate(
    poisson = predict(glm1, data, type = 'response'),
    gamma = predict(lm_mod, data, type = 'response')*150
  )
  
  A <- deduct
  B <- lim
  
  subset_data <- data[data$Bonus==bon & data$Kilometers==kilo & 
                        data$Zone==zz & data$Make==make,]
  
  lambda <- subset_data$poisson / (1 + subset_data$Insured)
  Mu <- min(max(subset_data$gamma - A, 0), B)
  prem <- lambda * Mu
  
  return(list(prem = prem, lambda = lambda, Mu = Mu))
}

# UI
ui <- dashboardPage(
  
  dashboardHeader(title = "Car Insurance Premium Calculator"),
  
  dashboardSidebar(
    width = 230,
    sidebarMenu(
      menuItem("보험료 계산", tabName = "calc_tab", icon = icon("car"))
    ),
    # 입력 박스
    box(
      title = "입력값 설정", width = NULL, solidHeader = TRUE,
      sliderInput("deduct", "Deductible(WON)", min = 0, max = 150000, value = 0, step = 1000),
      sliderInput("limit", "Limit(WON)", min = 150000, max = 1500000, value = 200000, step = 10000),
      selectInput("bonus", "무사고점수(무사고연도+1)",
                  choices = levels(car$Bonus), selected = levels(car$Bonus)[1]),
      selectInput("kilo", "연간주행거리(km)",
                  choices = c("1000km이하"=1, "1,000~15,000km"=2, "15,000~20,000km"=3,
                              "20,000~25,000km"=4, "30,000km"=5), selected = 1),
      selectInput("zone", "운전지역(Zone)",
                  choices = c("Seoul" = 1, "Gyeonggi" = 2, "Gyeonsang" = 3,
                              "Jeolla" = 4, "Chungcheong" = 5, "Gangwon" = 6, "Jeju" = 7), selected = 1),
      selectInput("make", "차종(Type of Car)", choices = c("VOLVO XC40"=1,"KIA NIRO"=2 , "VOLVO XC60"=3, "VOLVO S/V60"=4, 
                                                         "KIA CEED"=5, "VW ID.4"=6, "TESLA MODEL Y"=7, "TOYOTA RAV4"=8, "VOLVO S/V90N"=9)),
      actionButton("calc", "Calculate", icon = icon("calculator"), width = "80%")
    )
  ),
  
  dashboardBody(
    tags$head(tags$style(HTML("
    
      /* Pretendard Font Import */
      @import url('https://cdn.jsdelivr.net/gh/orioncactus/pretendard/dist/web/static/pretendard.css');
      
      body, .content-wrapper, .box, .value-box, .sidebar, .radio label {
        font-family: 'Pretendard', sans-serif !important;
      }
      
      
      body, .content-wrapper, .main-header .logo, .sidebar, .main-sidebar {
        font-family: 'Inter', sans-serif !important;
      }
      
      :root {
        --deep-green: #002B1F;
        --deep-green-mid: #004D00;
        --text-dark: #002B1F;
        --text-light: #FFFFFF;
        --bg-light: #FFFFFF;
        --border-light: #E8E8E8;
      }
      /* 전체 배경 및 텍스트 */
      body, .content-wrapper {
        background-color: #fafafa !important;
        color: #003300 !important;
      }
      
      /* 메뉴 좌측 라인 제거 */
      .main-sidebar .sidebar-menu > li > a {
        border-left: none !important;
      }
      
      /* active 상태에서도 제거 */
      .main-sidebar .sidebar-menu > li.active > a {
        border-left: none !important;
      }
      
      /* active 상태 hover에서도 제거 */
      .main-sidebar .sidebar-menu > li.active > a:hover {
        border-left: none !important;
      }

      
      /* Header */
      .main-header .navbar,
      .main-header .logo {
        background-color: var(--deep-green-mid) !important;
        color: var(--text-light) !important;
        font-weight: 700 !important;
      }

      /* Sidebar 전체 배경/글자 */
      .main-sidebar { background-color: #000 !important; color: #fff !important; }
      .main-sidebar .sidebar a { color: #fff !important; }
      .main-sidebar .sidebar a:hover { background-color: #003300 !important; }
      
      /* Radio */
      input[type='radio'] {
        accent-color: var(--deep-green-mid) !important;
      }
      .radio label {
        color: var(--deep-green) !important;
      }
      
      /* Slider */
      .irs-bar,
      .irs-single,
      .irs-from,
      .irs-to {
        background-color: var(--deep-green-mid) !important;
      }
      .irs-line {
        background: #E0E0E0 !important;
      }
      .irs-handle {
        border-top-color: var(--deep-green) !important;
        border-bottom-color: var(--deep-green) !important;
      }
      .irs {
        border: none !important;
      }
      
      /* 기본 + hover 동일 적용 */
      .sidebar-toggle,
      .sidebar-toggle:hover,
      .sidebar-toggle:focus,
      .sidebar-toggle:active {
        color: var(--text-light) !important;
        background-color: transparent !important;
        outline: none !important;
        box-shadow: none !important;
      }

      
      
      
      /* 사이드바 안 box 내부 input, select, label 색상 */
      .main-sidebar .box input,
      .main-sidebar .box select,
      .main-sidebar .box label,
      .main-sidebar .box .irs-grid-text {
      color: #003300 !important;          /* 글자 검정색(#003300) */
      
      
      .irs-bar {
      background: var(--deep-green-mid) !important;
      border-top: 3px solid var(--deep-green) !important;    /* 윗선 */
      border-bottom: 3px solid var(--deep-green) !important; /* 아랫선 */
      box-shadow: none !important; /* 혹시 모를 파란 그림자 제거 */
    }

      /* Box 전체 스타일 */
      .box, .box-header, .box-body {
      border: 3px solid #000 !important;      /* 테두리: 검정, 1px 얇게 */
      border-radius: 8px !important;          /* 모서리 둥글게 */
      box-shadow: 2px 2px 8px rgba(0,0,0,1) !important;  /* 얇은 그림자 */
      background-color: #fff !important;      /* 배경 흰색 */ 
      }
      
      /* Box header (제목) */ 
      .box-header { 
      background-color: #f2f2f2 !important;   /* 배경색 */
      color: #000 !important;                 /* 글자색 */
      font-weight: 600;
      font-size: 16px;
      border-bottom: 2px solid #000 !important; /* 아래쪽 테두리 검정 */
      border-top: 2px solid #000 !important;    /* 위쪽 테두리 검정, 원하면 추가 */
      border-left: 2px solid #000 !important;   /* 왼쪽 테두리 */
      border-right: 2px solid #000 !important;  /* 오른쪽 테두리 */}


      /* 버튼 통일 */
      .btn { background-color: #000 !important; color: #fff !important; border:none; }
      .btn:hover { background-color: #333 !important; }
    "))),
    
    tabItems(
      tabItem(tabName = "calc_tab",
              fluidRow(
                box(title = "내가 속한 운전자 그룹 정보", solidHeader = TRUE, width = 12,
                    verbatimTextOutput("premium_out")
                )
              ),
              fluidRow(
                box(title = "무사고점수에 따른 보험료 변화", solidHeader = TRUE, width = 6,
                    plotlyOutput("bonus_plot")
                ),
                box(title = "연간 주행거리별 보험료 변화", solidHeader = TRUE, width = 6,
                    plotlyOutput("kilo_plot")
                )
              )
      )
    )
  )
)

# Server
server <- function(input, output) {
  
  premium_value <- eventReactive(input$calc, {
    premium(car,
            deduct = input$deduct,
            lim = input$limit,
            bon = input$bonus,
            kilo = input$kilo,
            zz = input$zone,
            make = input$make)
  })
  
  output$premium_out <- renderText({
    val <- premium_value()
    paste0(
      "💰 예상 보험료: ", scales::comma(round(val$prem, 0)), " KRW\n",
      "📊 인당 평균 사고 건수 : ", round(val$lambda, 3), "건\n",
      "⚙️ 사고 건당 평균 피해 금액: ", scales::comma(round(val$Mu, 0)), " KRW"
    )
  })
  
  output$bonus_plot <- renderPlotly({
    bonus_levels <- levels(car$Bonus)
    bonus_df <- data.frame(Bonus = bonus_levels) %>%
      mutate(
        Bonus_num = as.numeric(Bonus),
        Premium = map_dbl(Bonus, ~ premium(car,
                                           deduct = input$deduct,
                                           lim = input$limit,
                                           bon = .x,
                                           kilo = input$kilo,
                                           zz = input$zone,
                                           make = input$make)$prem
        )
      )
    
    plot_ly(bonus_df,
            x = ~Bonus_num, y = ~Premium/10000,
            type = 'scatter', mode = 'lines+markers',
            line = list(color = 'darkgreen', width = 2),
            marker = list(size = 7, color = 'gray30'),
            text = ~paste0("<b>무사고 점수:</b> ", Bonus,
                           "<br><b>보험료:</b> ", round(Premium/10000,2), "만 원"),
            hoverinfo = 'text') %>%
      layout(
        xaxis = list(title = "무사고 점수", tickvals = as.numeric(bonus_levels), ticktext = bonus_levels),
        yaxis = list(title = "Premium (만 원)"),
        shapes = list(
          list(
            type = "line",
            x0 = as.numeric(input$bonus),
            x1 = as.numeric(input$bonus),
            y0 = 0,
            y1 = max(bonus_df$Premium / 10000),
            line = list(dash = "dash", color = "gray", width = 2)
          )
        )
      )      
  })
  
  output$kilo_plot <- renderPlotly({
    kilo_levels <- levels(car$Kilometers)
    kilo_df <- data.frame(Kilometers = kilo_levels) %>%
      mutate(
        Kilo_num = as.numeric(Kilometers),
        Premium = map_dbl(Kilometers, ~ premium(car,
                                                deduct = input$deduct,
                                                lim = input$limit,
                                                bon = input$bonus,
                                                kilo = .x,
                                                zz = input$zone,
                                                make = input$make)$prem
        )
      )
    
    plot_ly(kilo_df,
            x = ~Kilo_num, y = ~Premium/10000,
            type = 'scatter', mode = 'lines+markers',
            line = list(color = 'darkgreen', width = 2),
            marker = list(size = 7, color = 'gray40'),
            text = ~paste0("<b>주행거리:</b> ", Kilometers,
                           "<br><b>보험료:</b> ", round(Premium/10000,2), "만 원"),
            hoverinfo = 'text') %>%
      layout(
        xaxis = list(title = "연간 주행 거리(km)", tickvals = as.numeric(kilo_levels), ticktext = kilo_levels),
        yaxis = list(title = "Premium (만 원)"),
        shapes = list(
          list(
            type = "line",
            x0 = as.numeric(input$kilo),
            x1 = as.numeric(input$kilo),
            y0 = 0,
            y1 = max(kilo_df$Premium / 10000),
            line = list(dash = "dash", color = "gray", width = 2)
          )
        )
      )
  })
}

# 앱 실행
shinyApp(ui, server)