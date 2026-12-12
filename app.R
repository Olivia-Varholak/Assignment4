#Set working directory
#setwd("~/Desktop/BHDS2010/Assignment4")

#Install all necessary packages for project. shiny will create the interactive
#application. ggplot2 will generate visualizations. dplyr will manage data and 
#calculate the summary statistics. DT will create interactive data tables. broom 
#organizes logistic regression results.
#Once installed you can comment out the installation code to help the program run 
#more smoothly
#install.packages("shiny")
#install.packages("ggplot2")
#install.packages("dplyr")
#install.packages("DT")
#install.packages("broom")
#install.packages("bslib")


#Load all the packages
library(shiny)
library(ggplot2)
library(dplyr)
library(DT)
library(broom)
library(bslib)

#Import data set and set it to an object called heart_data
heart_data <- read.table("SAheart.data",
                         sep=",",head=T,row.names=1)

#Ensuring that the data loaded into the object correctly
#View(heart_data)

#Determining the number of observations in the data set
nrow(heart_data)
#The output shows that there are a total of 462 observations in the data set

#Determining the names of the variables in the data set
str(heart_data)
#The output shows that there are 10 variables in this data set. The names of those
#variables are as follows: sbp, tobacco, ldl, adiposity, famhist, typea, obesity,
#alcohol, age, and chd.

#Checking to see if any values are missing from the data 
colSums(is.na(heart_data))
#The output shows that there are no missing values anywhere in the data

#Determine if the family history variable is a factor
is.factor(heart_data$famhist)
#The output shows FALSE, meaning that the family history variable is not a factor

#Convert the family history variable into a factor
heart_data$famhist <- as.factor(heart_data$famhist)

#Confirm that the family history variable is now a factor
is.factor(heart_data$famhist)
#The output shows that the code above did turn the family history variable into 
#a factor 

#Determine if the CHD variable is a factor
is.factor(heart_data$chd)
#The output shows FALSE, meaning the CHD variable is not a factor

#Create a categorical variable for CHD status while keeping the original numerical
#variable for logistic regression
heart_data$chd_status <- factor(heart_data$chd, levels=c(0,1),labels=c("No CHD", "CHD"))

#Confirm that the CHD variable is now a factor
is.factor(heart_data$chd_status)
#The output shows that the code above did turn the CHD variable into a factor

#Determine the number of individuals with and without CHD
table(heart_data$chd_status)
#The output shows that there are 302 individuals with no CHD and 160 individuals 
#with CHD

#Determine the percentage of individuals with and without CHD
prop.table(table(heart_data$chd_status))*100
#The output shows that the percentage of individuals without CHD in this data set 
#is 65.36797. The percentage of individuals with CHD in this data set is 34.63203.



# Define UI for application that draws a histogram
ui <- fluidPage(
  #Adding a customized color theme for the app
  theme = bs_theme(
    version = 5,
    bg = "#FFFFFF",
    fg = "#343A40",
    primary = "#788CC5",
    secondary = "#AFA5D6",
    base_font = "Arial"
  ),
  #Incorporating CSS styling to refine theme for the app
  tags$head(
    tags$style(HTML("

      body {
        background-color: #FFFFFF;
      }

      .well {
        background-color: #F3F5FB;
        border: 1px solid #E6E9F3;
        border-radius: 12px;
        box-shadow: none;
      }

      h2, h3 {
        color: #596B9B;
        font-weight: 600;
      }

      .btn-primary {
        background-color: #788CC5;
        border-color: #788CC5;
        border-radius: 7px;
      }

      .btn-primary:hover {
        background-color: #596B9B;
        border-color: #596B9B;
      }

      .form-control {
        border-radius: 7px;
        border-color: #E0E4EF;
      }

      hr {
        border-color: #E8EAF2;
      }

      .shiny-text-output {
        color: #596B9B;
        font-size: 22px;
        font-weight: bold;
      }

      /* Rounded sidebar */
      .well {
        border-radius: 16px;
      }

      /* Rounded graph area */
      #riskPlot {
        width: 100%;
        max-width: 100%;
        box-sizing: border-box;
        background-color: white;
}

      #riskPlot img {
        max-width: 100%;
        height: auto;
        display: block;
}

      /* Rounded input dropdown */
      .selectize-input {
        border-radius: 9px !important;
      }

      /* Rounded buttons */
      .btn {
        border-radius: 9px;
      }

      /* Rounded data tables */
      .dataTables_wrapper {
        border-radius: 12px;
        overflow-x: auto; 
      }
      
       /* Softer overall dashboard spacing */
      .container-fluid {
        padding-left: 22px;
        padding-right: 22px;
      }

      /* More rounded sidebar */
      .well {
        border-radius: 18px;
        padding: 20px;
        border: 1px solid #E6E9F3;
        box-shadow: 0 3px 12px rgba(90, 105, 150, 0.06);
      }

      /* Softer section headings */
      h2, h3, h4 {
        letter-spacing: 0.2px;
      }

      /* Rounded graph container */
      #riskPlot {
        width: 100%;
        max-width: 100%;
        border-radius: 16px;
        background-color: #FFFFFF;
      }

      #riskPlot img {
        max-width: 100%;
        height: auto;
        border-radius: 12px;
      }

      /* Rounded data tables */
      .dataTables_wrapper {
        border-radius: 14px;
        overflow-x: auto;
      }

      /* Softer table appearance */
      table.dataTable {
        border-radius: 10px;
        overflow: hidden;
      }

      /* Rounded buttons */
      .btn {
        border-radius: 10px;
        padding: 8px 16px;
        transition: background-color 0.2s ease;
      }

      /* Rounded dropdowns */
      .selectize-input {
        border-radius: 10px !important;
      }

      /* Softer section dividers */
      hr {
        border-color: #E9ECF5;
        margin-top: 25px;
        margin-bottom: 25px;
      }
      
      /* Rounded dashboard sections */
      .dashboard-section {
        background-color: #FFFFFF;
        border: 1px solid #E7EAF3;
        border-radius: 18px;
        padding: 22px;
        margin-bottom: 25px;
        box-shadow: 0 3px 12px rgba(90, 105, 150, 0.05);
      }

      /* Rounded section headings */
      .dashboard-section h3 {
        color: #596B9B;
        margin-top: 0;
        margin-bottom: 18px;
      }

      /* Keep graphs within rounded sections */
      .dashboard-section .shiny-plot-output {
        max-width: 100%;
      }

      /* Keep tables responsive without clipping */
      .dashboard-section .dataTables_wrapper {
        width: 100%;
        overflow-x: auto;
      }

      /* Section descriptions */
      .section-description {
        color: #7A8193;
        font-size: 13px;
        line-height: 1.6;
        margin-top: -5px;
        margin-bottom: 16px;
      }

      /* Smaller Variable B heading */
      .variable-b-heading {
        font-size: 16px;
        color: #596B9B;
        font-weight: 600;
        margin-top: 15px;
        margin-bottom: 5px;
      }
      /* Rounded summary statistic cards */
      .stat-card {
        background-color: #FFFFFF;
        border: 1px solid #E7EAF3;
        border-radius: 18px;
        padding: 18px 20px;
        margin-bottom: 15px;
        box-shadow: 0 3px 12px rgba(90, 105, 150, 0.05);
        min-height: 105px;
      }

      /* Statistic headings */
      .stat-card h4 {
        color: #596B9B;
        font-size: 17px;
        font-weight: 500;
        margin-top: 0;
        margin-bottom: 10px;
      }

      /* Statistic values */
      .stat-card .shiny-text-output {
        color: #596B9B;
        font-size: 25px;
        font-weight: 700;
}
    "))
    
  ),
  
  
  #Creating the title of the Shiny App dashboard
  titlePanel("South African Heart Disease Dashboard"),
  
  #Provide an introduction explaining the purpose of the dashboard
  #and the statistical tools available to the user.
  p("This interactive dashboard investigates the association between 
   cardiovascular risk factors and coronary heart disease (CHD). 
   Users can explore interactive visualizations, descriptive statistics, 
   and logistic regression results to better understand how individual 
   cardiovascular risk factors are associated with CHD."),
  
  #Create a layout with a sidebar and a main panel
  sidebarLayout(
    #Create a sidebar that allows for user inputs
    sidebarPanel(
      #The h3 function has to do with the sizing of the headings within the app
      h3("User Inputs"),
      p("Select a cardiovascular risk factor to investigate its relationship
   with coronary heart disease. Click Analyze to update the results.",
        class = "section-description"
      ),
      #Creating a dropdown menu that allows for users to select Variable A
      selectInput(
        inputId="variableA",
        label="Select a Cardiovascular Risk Factor",
        choices=c("Systolic Blood Pressure"="sbp", "Tobacco Consumption"="tobacco",
                  "LDL Cholesterol"="ldl", "Adiposity"="adiposity", "Family History"="famhist",
                  "Type A Behavior"="typea", "Obesity"="obesity", "Alcohol Consumption"="alcohol",
                  "Age"="age")
      ),
      
      #Display the fixed outcome variable used in the analysis.
      #Coronary heart disease status is the dependent variable
      #for all visualizations and logistic regression analyses.
      h6("Outcome Variable:"),
      p("Coronary Heart Disease (CHD) Status"),
      
      #Create the Analyze button using the actionButton function
      actionButton(inputId="analyze", label="Analyze")
    ),
    
    #Create a main panel
    mainPanel(
      #Display general statistics about the data set
      #The fluidRow function allows the outputs to be on the same row
      fluidRow(
        
        #Display the total number of individuals
        #The h4 function creates the heading
        column(4,
               div( class = "stat-card",
               #The h4 function is creating a smaller font heading 
               h4("Total Participants"),
               p("Total number of individuals included in the dataset.",
                 class = "section-description"),
               #The textOutput function is creating a place in the UI to display
               #the results
               textOutput("totalParticipants"))),
        
        #Display the number of individuals with CHD
        column(4,
               div( class = "stat-card",
               #The h4 function is creating a smaller font heading 
               h4("CHD Cases"),
               p("Number of participants diagnosed with coronary heart disease (CHD).",
                 class = "section-description"),
               #The textOutput function is creating a place in the UI to display
               #the results
               textOutput("chdCases"))),
        
        #Display the percentage of individuals with CHD
        column(4,
               div( class = "stat-card",
               #The h4 function is creating a smaller font heading
               h4("CHD Percentage"),
               p("Percentage of participants diagnosed with coronary heart disease (CHD).",
                 class = "section-description"),
               #The textOutput function is creating a place in the UI to display
               #the results
               textOutput("chdPercentage")))
      ),
      
      #Create a horizontal line to separate sections using the hr function
      hr(),
      
      #Display interactive visualizations
      div(
        class = "dashboard-section",
        #The h3 function is creating a heading
        h3("Interactive Visualization"),
        p(
          "Explore how the selected cardiovascular risk factor differs
   between participants with and without CHD.",
          class = "section-description"
        ),
        #The plotOutput function is creating a place in the UI to display the plot
        #that is created in the server section
        plotOutput(
          "riskPlot",
          width = "100%",
          height = "400px"
        )
      ),
      
      #Create a horizontal line to separate sections using the hr function
      hr(),
      
      #Display the summary statistics
      div(
        class = "dashboard-section",
        #The h3 function is creating a heading
        h3("Summary Statistics"),
        p(
          "Descriptive statistics summarize the selected risk factor
   by CHD status.",
          class = "section-description"
        ),
        #The DTOutput function creates a place in the UI to display the logistic 
        #regression results calculated in the server section.
        DTOutput("summaryStats"),
        #The downloadButton will allow users to download the summary statistics
        downloadButton(
          "downloadSummary",
          "Download Summary Statistics"
        )
      ),
      
      #Create a horizontal line to separate sections using the hr function
      hr(),
      
      #Display logistic regression results
      div(
        class = "dashboard-section",
        #The h3 function is creating a heading
        h3("Logistic Regression Results"),
        p(
          "Logistic regression evaluates the association between the
   selected cardiovascular risk factor and CHD using odds ratios,
   95% confidence intervals, and p-values.",
          class = "section-description"
        ),
        #The plotOutput function is creating a place in the UI to display the plot
        #that is created in the server section
        DTOutput("regressionResults"),
        
        #Create a heading for the interpretation of the selected risk factor
        h4("Interpretation of Selected Risk Factor"),
        
        #The uiOutput function creates a place in the application
        #to display the interpretation generated in the server section.
        #The interpretation will change based on the selected risk factor.
        uiOutput("regressionInterpretation"),
        
        #Create a horizontal line to separate the interpretation
        #from the general explanation of logistic regression.
        hr(),
        
        #Create a heading for the general explanation of logistic regression
        h4("Understanding the Logistic Regression Results"),
        
        p("Logistic regression evaluates the association between 
   the selected cardiovascular risk factor and the odds 
   of having coronary heart disease (CHD)."),
        
        #Explain what an odds ratio represents.
        h5("Odds Ratio (OR)"),
        
        p("An odds ratio measures how the odds of having CHD change 
   with a one-unit increase in a numerical risk factor or 
   compared to a reference category for a categorical 
   risk factor."),
        
        #Explain how to interpret the different odds ratio values.
        tags$ul(
          tags$li("OR greater than 1: Associated with higher odds of CHD."),
          tags$li("OR equal to 1: No estimated association with CHD."),
          tags$li("OR less than 1: Associated with lower odds of CHD.")
        ),
        
        #Provide an example to help users interpret odds ratios.
        p("For example, an odds ratio of 1.20 represents 20% higher 
   odds of CHD, while an odds ratio of 0.80 represents 
   20% lower odds of CHD."),
        
        #Clarify that odds and probabilities are not equivalent.
        p("Odds ratios describe changes in odds, not changes in 
   probability. An association does not necessarily 
   indicate causation.",
          class = "section-description"),
        
        #Create a heading for the confidence interval explanation
        h5("95% Confidence Interval (CI)"),
        
        #Explain to the user what a confidence interval means
        p("A 95% confidence interval provides a range of plausible 
   values for the true odds ratio and helps users understand 
   the uncertainty associated with the estimated odds ratio."),
        
        #Create a bulleted list to help users understand how to 
        #interpret their confidence interval results
        tags$ul(
          tags$li("An interval entirely above 1 suggests higher odds of CHD."),
          tags$li("An interval entirely below 1 suggests lower odds of CHD."),
          tags$li("An interval that includes 1 indicates that no association 
          remains a plausible explanation.")
        ),
        
        #Explain the difference between narrow and wide confidence intervals
        p("Narrower confidence intervals generally indicate more 
   precise estimates, while wider confidence intervals 
   indicate greater uncertainty."),
        
        #Create a heading for the p-value explanation
        h5("P-Value"),
        
        #Explain to the user what a p-value means
        p("A p-value measures how compatible the observed results 
   are with the null hypothesis of no association between 
   the selected cardiovascular risk factor and CHD."),
        
        #Create a bulleted list to help users determine if their 
        #results are statistically significant
        tags$ul(
          tags$li("P-value less than 0.05: Statistically significant association."),
          tags$li("P-value greater than or equal to 0.05: Not statistically significant.")
        ),
        
        #Help users understand what statistical significance does 
        #and does not tell them about their results
        p("Statistical significance does not necessarily indicate 
   clinical importance. A result that is not statistically 
   significant does not prove that no association exists.",
          class = "section-description"),
        
        #The downloadButton will allow used to download the logistic regression results
        downloadButton(
          "downloadRegression",
          "Download Logistic Regression Results"
        )
      ),
      

    )
  )
)




# Define server logic required to draw a histogram
server <- function(input, output) {
  #Data management
  #The reactive function below allows the Shiny application to access data and
  #then respond to changes that have been made in that data
  Data <- reactive({
    heart_data
  })
  
  #Determine the total number of participants
  #The renderText function converts the calculated results and turn it into a 
  #displayable text for the Shiny app
  #The output$totalParticipants assigns the output to a object that can be accessed
  #in the UI
  output$totalParticipants <- renderText({
    nrow(Data())
  })
  
  #Determine the number of participants with CHD
  #The renderText function converts the calculated results and turn it into a 
  #displayable text for the Shiny app
  #The output$chdCases assigns the output to a object that can be accessed
  #in the UI
  output$chdCases <- renderText({
    #The table function counts the number of individuals with CHD and without CHD
    table(Data()$chd_status)["CHD"]
  })
  
  #Determine the percentage of participants with CHD
  #The renderText() function converts the results into displayable text
  output$chdPercentage <- renderText({
    #The table function counts the number of individuals with CHD and without CHD
    #The prop.table() function converts the counts into proportions which are then 
    #multiplied by 100 to make into a percentage 
    percentage <- prop.table(table(Data()$chd_status))*100
    #The percentage is rounded to 2 decimal places. The paste0 function allows
    #for the percent symbol to be added to the end of the result
    paste0(round(percentage["CHD"],2),"%")
  })
  
  #Determine which cardiovascular risk factor the user selected
  #when the Analyze button is clicked
  selectedVariable <- eventReactive(input$analyze, {
    #The following code will retrieve the variable that the user selected from the 
    #dropdown menu
    input$variableA
  }, ignoreNULL = FALSE)
  
  #Create an interactive plot for the Shiny app
  #the rederPlot function creates the plot that will be displayed in the UI
  output$riskPlot <- renderPlot({
    
    #Identify which cardiovascular risk factor the user selected
    variable <- selectedVariable()
    
    #Determine if the selected variable is numerical
    if (is.numeric(Data()[[variable]])) {
      
      #Create a boxplot to compare the selected cardiovascular risk factor between
      #individuals with and without CHD. The .data[[variable]] section of the code 
      #allows the y-axis to change based on the user input. The fill section changes
      #the color of the boxes based on the CHD group(with CHD and without CHD)
      ggplot(Data(), aes(x=chd_status, y=.data[[variable]],
                         fill=chd_status)) +
        geom_boxplot() +
        
        #Adding, variable labels, a title and axis labels to the boxplot
        labs(title=paste(switch(variable,
                                sbp="Systolic Blood Pressure",
                                tobacco="Tobacco Consumption",
                                ldl="LDL Cholesterol",
                                adiposity="Adiposity",
                                typea="Type A Behavior",
                                obesity="Obesity",
                                alcohol="Alcohol Consumption",
                                age="Age"),
                         "by CHD Status"),
             x="Coronary Heart Disease Status",
             y=switch(variable,
                      sbp="Systolic Blood Pressure",
                      tobacco="Tobacco Consumption",
                      ldl="LDL Cholesterol",
                      adiposity="Adiposity",
                      typea="Type A Behavior",
                      obesity="Obesity",
                      alcohol="Alcohol Consumption",
                      age="Age"),
             fill="CHD Status") +
       
         #Adding in a color scheme for the boxplot
        scale_fill_manual(
          values = c(
            "No CHD" = "#A9B9E8",
            "CHD" = "#AFA5D6"
          )
        ) +
        
        #Removing gray default layer and clearing up visual of boxplot
        theme_minimal() +
        theme(
          plot.title = element_text(
            color = "#596B9B",
            face = "bold"
          ),
          panel.background = element_rect(fill = "white"),
          plot.background = element_rect(fill = "white"),
          panel.grid.minor = element_blank(),
          panel.grid.major = element_line(color = "#E9ECF4"),
          legend.position = "bottom"
        )
    } else {
      
      #Create a bar chart if the selected cardiovascular risk factor is categorical
      ggplot(Data(), aes(x=.data[[variable]], fill=chd_status)) +
        #Setting dodge as the position allows the bars to placed next to each other
        geom_bar(position="dodge") + 
        
        #Add a title and axis labels to the bar chart
        labs(title="Family History by CHD Status",
             x="Family History",
             y="Frequency",
             fill="CHD Status") +
      
          #Adding in a color scheme for the bar chart
        scale_fill_manual(
          values = c(
            "No CHD" = "#A9B9E8",
            "CHD" = "#AFA5D6"
          )
        ) +
        
        #Removing gray default layer and clearing up visual of bar chart
        theme_minimal() +
        theme(
          plot.title = element_text(
            color = "#596B9B",
            face = "bold"
          ),
          panel.background = element_rect(fill = "white"),
          plot.background = element_rect(fill = "white"),
          panel.grid.minor = element_blank(),
          panel.grid.major = element_line(color = "#E9ECF4"),
          legend.position = "bottom"
        )
    }
  })
  
  #Calculate the summary statistics. The renderDt function allows the data table
  #to be shown in the UI
  output$summaryStats <- renderDT({
    #Need to identify which risk factor that the user selected
    variable <- selectedVariable()
    
    #Determine if the selected variable is numerical
    if (is.numeric(Data()[[variable]])) {
      
      #Calculate summary statistics by CHD status. %>%, also known as the pipe
      #operator allows the results of this function to be passed directly into
      #the next function
      Data() %>%
        #The group_by function groups based on the CHD status of the individuals 
        #in the data set (without CHD and with CHD)
        group_by(chd_status) %>%
        #The summaries function will calculate the summary statistics based on the 
        #groups summarized above. 
        summarise(
          Sample_Size = n(),
          Mean = round(mean(.data[[variable]]),2),
          Median = round(median(.data[[variable]]),2),
          SD = round(sd(.data[[variable]]),2),
          Minimum = round(min(.data[[variable]]),2),
          Maximum = round(max(.data[[variable]]),2)
        )
    } else {
      
      #Calculate summary statistics for categorical variables
      Data() %>%
        #The group_by function will group based on CHD status as well as family history
        group_by(chd_status, famhist) %>%
        #The frequency is calculated based on the groups listed above.
        #.groups="drop_last" allows for the CHD grouping to stay
        summarise(Frequency = n(), .groups="drop_last") %>%
        #The mutate function creates a new column called Percentage
        mutate(Percentage = round(Frequency/sum(Frequency)*100,2)) %>%
        #The ungroup function removes the remaining grouping
        ungroup()
    }
  })
  
  #Perform logistic regression
  output$regressionResults <- renderDT({
    
    #Identify which cardiovascular risk factor the user selected
    variable <- selectedVariable()
    
    #Create a dynamic logistic regression formula
    #The as.formula function converts the text into a statistical formula
    formula <- as.formula(paste("chd ~", variable))
    
    #Perform binary logistic regression
    #The glm function fits a generalized linear model
    #The family=binomial specifies binary logistic regression
    model <- glm(formula, data=Data(), family=binomial)
    
    #Calculate odds ratios and 95% confidence intervals
    #The tidy function organizes the regression results into a table
    tidy(model, exponentiate=TRUE, conf.int=TRUE, conf.level=0.95) %>%
      
      #Remove the intercept from the table
      filter(term != "(Intercept)") %>%
      
      #Select and rename the columns of interest
      select(
        Risk_Factor = term,
        Odds_Ratio = estimate,
        Lower_CI = conf.low,
        Upper_CI = conf.high,
        P_Value = p.value
      ) %>%
      
      #Determine statistical significance and round the regression results
      #The mutate function creates or modifies columns
      mutate(
        #Replace abbreviated variable names with full risk factor names
        #to make the regression table easier for users to understand.
        Risk_Factor = recode(
          Risk_Factor,
          sbp = "Systolic Blood Pressure",
          tobacco = "Tobacco Consumption",
          ldl = "LDL Cholesterol",
          adiposity = "Adiposity",
          famhistPresent = "Family History (Present vs. Absent)",
          typea = "Type A Behavior",
          obesity = "Obesity",
          alcohol = "Alcohol Consumption",
          age = "Age"
        ),
        
        #The ifelse function determines statistical significance by comparing 
        #the p-value to a significance level of 0.05
        Significance = ifelse(P_Value < 0.05,
                              "Statistically Significant",
                              "Not Statistically Significant"),
        #Round the following to 3 decimal places
        Odds_Ratio = round(Odds_Ratio,3),
        Lower_CI = round(Lower_CI,3),
        Upper_CI = round(Upper_CI,3),
        #The signif function rounds the p-value to three significant figures 
        #rather than three decimal places
        P_Value = signif(P_Value,3)
        
      ) %>%
      
      #Rename the column headings to make the regression table
      #easier for users to read and understand.
      rename(
        "Risk Factor" = Risk_Factor,
        "Odds Ratio" = Odds_Ratio,
        "Lower 95% CI" = Lower_CI,
        "Upper 95% CI" = Upper_CI,
        "P-Value" = P_Value
      )
  })
  
  #Create an automatic interpretation of the logistic regression results.
  #The renderUI function allows the interpretation to change based
  #on the cardiovascular risk factor selected by the user.
  output$regressionInterpretation <- renderUI({
    
    #Identify which cardiovascular risk factor the user selected.
    variable <- selectedVariable()
    
    #Create the logistic regression formula using the selected risk factor.
    formula <- as.formula(paste("chd ~", variable))
    
    #Perform logistic regression using the selected risk factor.
    model <- glm(formula, data = Data(), family = binomial)
    
    #Calculate the odds ratio and p-value.
    #Remove the intercept because we only want to interpret the risk factor.
    results <- tidy(model, exponentiate = TRUE) %>%
      filter(term != "(Intercept)")
    
    #Save the odds ratio and p-value so they can be used
    #to create the interpretation.
    oddsRatio <- results$estimate[1]
    pValue <- results$p.value[1]
    
    #Calculate the percentage change in the odds of having CHD.
    #The abs function ensures the percentage is nonnegative.
    percentChange <- round(abs(oddsRatio - 1) * 100, 2)
    
    #Determine if the estimated odds of CHD increase or decrease.
    direction <- ifelse(oddsRatio > 1, "higher", "lower")
    
    #Convert the variable names from the dataset into names
    #that are easier for the user to understand.
    variableName <- switch(
      variable,
      sbp = "systolic blood pressure",
      tobacco = "tobacco consumption",
      ldl = "LDL cholesterol",
      adiposity = "adiposity",
      famhist = "family history",
      typea = "Type A behavior score",
      obesity = "obesity",
      alcohol = "alcohol consumption",
      age = "age"
    )
    
    #Create an interpretation based on the type of risk factor.
    #Family history is categorical, so it must be interpreted
    #differently from the numerical risk factors.
    if (variable == "famhist") {
      
      #Identify the reference category and comparison category.
      reference <- levels(Data()$famhist)[1]
      comparison <- levels(Data()$famhist)[2]
      
      #Compare the odds of CHD between the two family history groups.
      interpretation <- paste0(
        "Participants with family history classified as ", comparison,
        " have an estimated ", percentChange, "% ", direction,
        " odds of having CHD compared to participants classified as ",
        reference, "."
      )
      
    } else {
      
      #Interpret the odds ratio for a one-unit increase
      #in the selected numerical risk factor.
      interpretation <- paste0(
        "For every one-unit increase in ", variableName,
        ", the estimated odds of having CHD are ",
        percentChange, "% ", direction, "."
      )
    }
    
    #If the odds ratio is exactly 1, there is no estimated
    #change in the odds of having CHD.
    if (oddsRatio == 1) {
      interpretation <- paste0(
        "The estimated odds ratio for ", variableName,
        " is 1, indicating no estimated change in the odds of CHD."
      )
    }
    
    #Use the p-value to determine whether the association
    #is statistically significant at the 0.05 significance level.
    if (pValue < 0.05) {
      significance <- paste0(
        "This association is statistically significant ",
        "at the 0.05 significance level."
      )
    } else {
      significance <- paste0(
        "This association is not statistically significant ",
        "at the 0.05 significance level. There is insufficient ",
        "evidence to conclude that an association exists."
      )
    }
    
    #Display the interpretation and statistical significance
    #in the UI section of the application.
    tagList(
      p(interpretation),
      p(significance),
      p("These results are not adjusted for other cardiovascular 
       risk factors. An association does not necessarily 
       indicate causation.",
        class = "section-description")
    )
  })
  
  #Allow users to download the summary statistics
  output$downloadSummary <- downloadHandler(
    
    #Name the downloaded file
    filename = function() {
      "Summary_Statistics.csv"
    },
    
    #Create the downloadable CSV file
    content = function(file) {
      
      #Identify the selected cardiovascular risk factor
      variable <- selectedVariable()
      
      #Calculate summary statistics for numerical variables
      if (is.numeric(Data()[[variable]])) {
        
        summaryData <- Data() %>%
          group_by(chd_status) %>%
          summarise(
            Sample_Size = n(),
            Mean = round(mean(.data[[variable]]),2),
            Median = round(median(.data[[variable]]),2),
            SD = round(sd(.data[[variable]]),2),
            Minimum = round(min(.data[[variable]]),2),
            Maximum = round(max(.data[[variable]]),2)
          )
        
      } else {
        
        #Calculate frequencies and percentages for categorical variables
        summaryData <- Data() %>%
          group_by(chd_status, famhist) %>%
          summarise(Frequency = n(), .groups="drop_last") %>%
          mutate(Percentage = round(Frequency/sum(Frequency)*100,2)) %>%
          ungroup()
      }
      
      #Write the results into a CSV file
      write.csv(summaryData, file, row.names=FALSE)
    }
  )
  
  #Allow users to download the logistic regression results
  output$downloadRegression <- downloadHandler(
    
    #Name the downloaded file
    filename = function() {
      "Logistic_Regression_Results.csv"
    },
    
    #Create the downloadable CSV file
    content = function(file) {
      
      #Identify the selected cardiovascular risk factor
      variable <- selectedVariable()
      
      #Create the logistic regression formula
      formula <- as.formula(paste("chd ~", variable))
      
      #Perform binary logistic regression
      model <- glm(formula, data=Data(), family=binomial)
      
      #Calculate odds ratios and 95% confidence intervals
      regressionData <- tidy(model, exponentiate=TRUE,
                             conf.int=TRUE, conf.level=0.95) %>%
        
        #Remove the intercept
        filter(term != "(Intercept)") %>%
        
        #Select and rename the columns
        select(
          Risk_Factor = term,
          Odds_Ratio = estimate,
          Lower_CI = conf.low,
          Upper_CI = conf.high,
          P_Value = p.value
        ) %>%
        
        #Determine statistical significance and round results
        mutate(
          Significance = ifelse(P_Value < 0.05,
                                "Statistically Significant",
                                "Not Statistically Significant"),
          Odds_Ratio = round(Odds_Ratio,3),
          Lower_CI = round(Lower_CI,3),
          Upper_CI = round(Upper_CI,3),
          P_Value = signif(P_Value,3)
        )
      
      #Write the results into a CSV file
      write.csv(regressionData, file, row.names=FALSE)
    }
  )
}

#Run the application 
shinyApp(ui = ui, server = server)