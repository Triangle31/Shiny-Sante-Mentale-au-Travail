source("Pretraitement.R")



ui1 <- dashboardPage(
  skin = "black",
  
  dashboardHeader(title = "Tableau de bord"),
  
  dashboardSidebar(
    sidebarMenu(
      id = "tabs",
      # Description générale
      menuItem("Description générale", tabName = "general", icon = icon("list"),startExpanded = TRUE,
               menuSubItem("Graphiques", tabName = "graph_g", icon = icon("chart-line")),
               menuSubItem("Carte du monde", tabName = "monde", icon = icon("globe-americas"))
      ),
      
      # Santé
      menuItem("Santé", icon = icon("heart"), startExpanded = FALSE,
               menuSubItem("Santé dans le monde", tabName = "sante"),
               menuSubItem("Santé aux USA", tabName = "sante_us")
      ),
      
      # Mental vs Physique
      menuItem("Mental vs Physique", icon = icon("brain"), startExpanded = FALSE,
               menuSubItem("Barres Groupées", tabName = "mental_physique_1"),
               menuSubItem("Scatter Point", tabName = "mental_physique_2")
      ),
      
      # Données brutes (menu principal avec un sous-menu)
      menuItem("Données brutes", icon = icon("table"), startExpanded = FALSE,
               menuSubItem("Table", tabName = "donnees_table"),
               menuSubItem("Qualité des données", tabName = "donnees_qualite")
      ),
      
      # Commentaires
      menuItem("Commentaires", icon = icon("comments"), startExpanded = FALSE,
               menuSubItem("Liste des commentaires", tabName = "commentaires_liste"),
               menuSubItem("Nuage de mots", tabName = "commentaires_nuage")
      ),
      menuItem("Références", tabName = "references", icon = icon("book")
      )
    )
  ), 
  dashboardBody(
    tabItems(
      #Page 1 : Description générale
      
      tabItem(tabName = "graph_g",
              
              # Sélecteur de variable + Diagramme
              box(width = 12, title = "Distribution selon la variable choisie",
                  status = "success", solidHeader = TRUE,
                  
                  # Menu de sélection
                  selectInput("choix_variable", 
                              label = "Choisir une variable à afficher :", 
                              choices = c("Genre" = "Gender",
                                          "Âge" = "Age",
                                          "Statut d'emploi" = "self_employed",
                                          "Télétravailleurs" = "remote_work",
                                          "Taille de l'entreprise en nombre d'employés" = "no_employees",
                                          "Entreprise technologique" = "tech_company",
                                          "Programme de bien-être au travail" = "wellness_program",
                                          "Santé mentale" = "treatment",
                                          "Antécédent familial" = "family_history")),
                  
                  # Graphique dynamique
                  plotlyOutput("graphique_dynamique", height = "500px"))
              
      ),
      
      # Page 1 : Par pays
      tabItem(tabName = "monde",
              box(width = 12, title = "Répartition des répondants dans le monde", 
                  status = "success", solidHeader = TRUE,
                  leafletOutput("world_map", height = "70vh"))
      ),
      
      
      # Page 2 : Santé mentale et physique
      tabItem(tabName = "sante",
              tags$h3("Environnement de travail"),
              fluidRow(
                valueBoxOutput("vb_coworker"),
                valueBoxOutput("vb_supervisor"),
                valueBoxOutput("vb_MH_interv")
              ),
              
              # LIGNE 2 — ENVIRONNEMENT
              tags$h3("Effets de la santé mentale sur le travail"),
              fluidRow(
                valueBoxOutput("vb_MH_consequence"),
                valueBoxOutput("vb_phys_consequence"),
                valueBoxOutput("vb_interfere")
              ),
              
              # LIGNE 3 — ENTREPRISES
              tags$h3("Implication de l'employeur dans la santé mentale ou physique"),
              fluidRow(
                valueBoxOutput("vb_benefits"),
                valueBoxOutput("vb_mental_physical"),
                valueBoxOutput("vb_seek_help")
              ),
              sidebarLayout(
                sidebarPanel(
                  selectInput(
                    "metric", "Mesure à cartographier",
                    choices = c(
                      "Prise de traitement"                      = "pct_treatment",
                      "Interférence du travail"                  = "pct_interfere",
                      "Accès aux avantages santé mentale"        = "pct_benefits",
                      "Connaissance des options"                 = "pct_care_option",
                      "Accès aux programmes de bien être"        = "pct_wellness_program",
                      "Accès à de l'aide"                        = "pct_seek_help",
                      "Conséquences négatives - santé mentale"   = "pct_MH_consequence",
                      "Conséquences négatives - santé physique"  = "pct_SP_consequence",
                      "Ouverture des collègues"                  = "pct_coworker",
                      "Ouverture du supérieur"                   = "pct_superior",
                      "Entretien - santé mentale"                = "pct_MH_interv",
                      "Entretien - santé physique"               = "pct_SP_interv",
                      "Santé mentale vs santé physique"          = "pct_mental_physical",
                      "Consequences négatives pour les collègues"= "pct_obs_consequence"
                      
                    )
                  ),
                  checkboxInput("minN", "Masquer les pays avec un nombre de répondant < 5", value = FALSE)
                ),
                mainPanel(uiOutput("map_title"),
                          plotlyOutput("map_plot", height = "540px"),
                          br(),
                          h4("Classement des pays (selon la mesure sélectionnée)"),
                          htmlOutput("clicked_country_info"),
                          DT::dataTableOutput("classement_table")
                )
              )
              
      ),
      
      tabItem(tabName = "sante_us",
              box(width = 12, title = "Santé mentale et physique aux États-Unis par État",
                  status = "primary", solidHeader = TRUE,
                  fluidRow(
                    column(4,
                           selectInput("metric_state", "Mesure (USA)", choices = c(
                             "Avantages santé mentale"         = "pct_benefits",
                             "Interférence du travail"         = "pct_interfere",
                             "Prise de traitement"             = "pct_treatment",
                             "Ouverture des collègues"         = "pct_coworker",
                             "Ouverture du supérieur"          = "pct_superior",
                             "Connaissance des options"        = "pct_care_option",
                             "Programme de bien-être"          = "pct_wellness_program",
                             "Demander de l'aide"              = "pct_seek_help",
                             "Entretien — santé mentale"       = "pct_MH_interv",
                             "Entretien — santé physique"      = "pct_SP_interv",
                             "Conséquences — santé mentale"    = "pct_MH_consequence",
                             "Conséquences — santé physique"   = "pct_SP_consequence",
                             "Équité SM vs SP"                 = "pct_mental_physical",
                             "Conséquences observées collègues"= "pct_obs_consequence"
                           ), selected = "pct_benefits")
                    ),
                    checkboxInput("minN", "Masquer les États avec un nombre de répondant < 5", value = FALSE)
                  ),  
                  mainPanel(uiOutput("map_us_title"),
                            plotlyOutput("map_us", height = "550px"),
                            br(),
                            h4("Classement des États (selon la mesure sélectionnée)"),
                            htmlOutput("clicked_state_info"),
                            DT::dataTableOutput("classement_state_table")
                  )
              )
              
      ),
      
      # Page 3 : 
      
      tabItem(tabName = "mental_physique_1",
              fluidRow(
                box(width = 4, title = "Barres Groupées", status = "warning", solidHeader = TRUE,
                    helpText("Laisse Pays/Genre vides pour ne pas filtrer. Ajuste l'âge et le seuil min si besoin."),
                    selectInput("mp1_country", "Pays (filtre, multiple)",
                                choices = sort(unique(na.omit(as.character(survey$Country)))),
                                selected = character(0), multiple = TRUE),
                    selectInput("mp1_gender", "Genre (filtre, multiple)",
                                choices = sort(unique(na.omit(as.character(survey$Gender)))),
                                selected = character(0), multiple = TRUE),
                    sliderInput("mp1_age", "Âge (intervalle)", min = 16, max = 100, value = c(18, 60)),
                    checkboxInput("mp1_remote_only", "Afficher seulement télétravailleurs (remote = Yes)", value = FALSE),
                    selectInput("mp1_group", "Regrouper par (cat.)",
                                choices = c("Tranche d'âge" = "age_group",
                                            "Taille entreprise (cat.)" = "no_employees",
                                            "Entreprise technologique" = "tech_company",
                                            "Bénéfices fournis" = "benefits"),
                                selected = "age_group"),
                    numericInput("mp1_minN", "Seuil min d'observations par groupe (n ≥)", value = 5, min = 1)
                ),
                box(width = 8, title = "Comparaison 1 — Proportions : Mental vs Physique (barres groupées)", status = "primary", solidHeader = TRUE,
                    plotlyOutput("plot_mp_1", height = "540px"),
                    p(class = "text-muted", "Barres côte-à-côte : proportion de 'conséquences mentales' vs 'conséquences physiques' par groupe.")
                )
              )
      ),
      
      tabItem(tabName = "mental_physique_2",
              fluidRow(
                box(width = 4, title = "Scatter : Mental vs Physique", status = "warning", solidHeader = TRUE,
                    helpText("Laisse Pays/Genre vides pour ne pas filtrer. Télétravail = FALSE par défaut."),
                    selectInput("mp2_country", "Pays (filtre, multiple)",
                                choices = sort(unique(na.omit(as.character(survey$Country)))),
                                selected = character(0), multiple = TRUE),
                    selectInput("mp2_gender", "Genre (filtre, multiple)",
                                choices = sort(unique(na.omit(as.character(survey$Gender)))),
                                selected = character(0), multiple = TRUE),
                    sliderInput("mp2_age", "Âge (intervalle)", min = 16, max = 100, value = c(18, 60)),
                    checkboxInput("mp2_remote_only", "Afficher seulement télétravailleurs (remote = Yes)", value = FALSE),
                    selectInput("mp2_group", "Regrouper par (cat.)",
                                choices = c("Genre" = "Gender",
                                            "Tranche d'âge" = "age_group",
                                            "Taille entreprise (cat.)" = "no_employees",
                                            "Bénéfices fournis" = "benefits"),
                                selected = "Gender"),
                    numericInput("mp2_minN", "Seuil min d'observations par groupe (n ≥)", value = 5, min = 1)
                ),
                box(width = 8, title = "Scatter Plot — Mental vs Physique par groupe", status = "primary", solidHeader = TRUE,
                    plotlyOutput("plot_mp_2_scatter", height = "540px"),
                    p(class = "text-muted", "Chaque point représente un groupe : axe X = proportion mentale, axe Y = proportion physique.")
                )
              )
      ),
      
      # Page 4: Données brutes
      tabItem(tabName = "donnees_table",
              box(width = 12, title = "Données brutes", 
                  status = "success", solidHeader = TRUE,
                  DTOutput("donnees_table"))
      ),
      tabItem(tabName = "donnees_qualite",
              fluidRow(
                box(width = 6, title = "Taux de valeurs manquantes par colonne", status = "warning", solidHeader = TRUE,
                    DTOutput("dq_na")),
                box(width = 6, title = "Cardinalité (niveaux uniques)", status = "warning", solidHeader = TRUE,
                    DTOutput("dq_card"))
              ),
              #box(width = 12, title = "Colonnes suspectes", status = "info", solidHeader = TRUE,
              #    verbatimTextOutput("dq_flags"))
      ),
      #Page 6 et sous page: Commentaires: Tous les commentaires seront affichés
      tabItem(tabName = "commentaires_liste",
              box(width = 12, title = "Commentaires des répondants", status = "info", solidHeader = TRUE,
                  selectInput("treatment_comment", "Filtrer selon la condition mentale",
                              choices = c("Tous", sort(unique(survey$treatment))),
                              selected = "Tous"),
                  DT::DTOutput("comms")
              )
      ),
      
      #Sous page de la page principale commentaires
      tabItem(tabName = "commentaires_nuage",
              fluidRow(
                box(width = 4, title = "Paramètres", status = "warning", solidHeader = TRUE,
                    sliderInput("minfreq",  "Fréquence d'apparition des mots", min = 1, max = 20, value = 3),
                    numericInput("maxwords", "Mots max", value = 100, min = 20, max = 1000),
                    checkboxInput("bigrams", "Afficher les bigrams (2-grammes)", TRUE)
                ),
                box(width = 8, title = "Nuage de mots — comments", status = "info", solidHeader = TRUE,
                    plotOutput("wc_comments", height = "400px"),
                    conditionalPanel(
                      condition = "input.bigrams == true",
                      tags$hr(),
                      h4("Bigrams les plus fréquents"),
                      plotOutput("plot_bigrams", height = "400px")
                    )
                )
              )
      ),
      tabItem(tabName = "references",
              fluidRow(
                box(width = 12, title = "Sources de données", status = "info", solidHeader = TRUE,
                    fluidRow(
                      column(6,
                             tags$h4(icon("database"), "Dataset principal"),
                             tags$p(HTML('<b>Kaggle:</b> 
                   <a href="https://www.kaggle.com/datasets/osmi/mental-health-in-tech-survey" target="_blank">
                   Mental Health in Tech Survey</a>')),
                             tags$p("Données sur la santé mentale des employés du secteur technologique."),
                             tags$br(),
                             tags$p("Code pays — Package R ", tags$code("countrycode")),
                             tags$p("Cartes — Packages ", tags$code("plotly"), " et ", tags$code("leaflet"))
                      )
                    )
                ),
                box(width = 12, title = "Crédits et contexte", status = "primary", solidHeader = TRUE,
                    tags$p("Application Shiny — Université Laval."),
                    tags$p("Auteurs : Samuel Forcier, Samira Amani, Taous Sifouane et Amaury Guérif."),
                    tags$p(
                      "Code complet disponible sur GitHub : ",
                      tags$a(
                        href = "https://github.com/Triangle31/Shiny-Sante-Mentale-au-Travail",
                        target = "_blank",
                        "https://github.com/Triangle31/Shiny-Sante-Mentale-au-Travail"
                      )
                    )
                )
              )
      )
    )      
  )
)
poids <- function(p, n) {
  if (all(is.na(n))) return(p) 
  w <- n / max(n, na.rm = TRUE)
  p * w
}
server1 <- function(input, output) {
  # Page 1 : Graphique dynamique selon la variable choisie
  output$graphique_dynamique <- renderPlotly({
    var <- input$choix_variable
    
    # Labels pour titres et axes
    etiquettes_lab_titre <- c(
      "Gender" = "des répondants selon leur genre",
      "Age" = "des répondants selon leur âge",
      "self_employed" = "des répondants selon leur statut d’emploi",
      "family_history" = "des répondants selon leurs antécédents familiaux en matière de santé mentale",
      "treatment" = "des répondants selon la présence d’un problème de santé mentale passé ou présent",
      "no_employees" = "des répondants selon la taille de leur entreprise",
      "country" = "des répondants selon leur pays actuel",
      "remote_work" = "des répondants selon leur mode de travail (télétravail ou non)",
      "tech_company" = "des répondants selon le type de leur entreprise (technologique ou non)",
      "wellness_program" = "des répondants selon la présence d’un programme de bien-être dans leur entreprise"
    )
    
    etiquettes_lab_var <- c(
      "Gender" = "Genre",
      "Age" = "Âge",
      "self_employed" = "Statut d’emploi",
      "family_history" = "Antécédent familial",
      "treatment" = "Présence d'un problème de santé mentale passé ou présent",
      "no_employees" = "Nombre d'employés dans l'entreprise",
      "country" = "Pays",
      "remote_work" = "Télétravailleur",
      "tech_company" = "Entreprise technologique",
      "wellness_program" = "Présence d'un programme de bien-être dans l'entreprise"
    )
    
    etiquette_var <- etiquettes_lab_var[[var]]
    etiquette_titre <- etiquettes_lab_titre[[var]]
    
    if (var == "Age") {
      bins <- ggplot_build(
        ggplot(survey, aes(x = Age)) +
          geom_histogram(binwidth = 1)
      )$data[[1]]
      
      # Calculer le centre de chaque bin
      bins$mid <- (bins$xmin + bins$xmax) / 2
      
      # Normaliser pour obtenir la densité (proportion)
      bins$density <- bins$y / sum(bins$y, na.rm = TRUE)
      
      # Créer le graphique
      p <- ggplot(bins, aes(x = mid, y = density,
                            text = paste0(
                              "<b>Âge:</b> ", round(mid, 1), "<br>",
                              "<b>Fréquence :</b> ", y, "<br>",
                              "<b>Pourcentage :</b> ", round(density * 100, 1), "%"
                            ))) +
        geom_col(fill = "purple", color = "black", alpha = 0.9) +
        
        # Courbe de densité
        geom_density(
          data = survey,
          inherit.aes = FALSE,
          aes(x = Age, y = ..density..),
          size = 1,
          color = "black",
          alpha = 0.7
        ) +
        
        labs(
          x = etiquette_var,
          y = "Densité",
          title = paste("Distribution ", etiquette_titre)
        ) +
        scale_y_continuous(labels = scales::percent_format(accuracy = 1)) +
        theme_minimal() +
        theme(
          plot.title = element_text(hjust = 0.25, face = "bold", size = 16)
        )
      
    } else {
      data_plot <- survey %>%
        filter(!is.na(.data[[var]])) %>%
        count(.data[[var]]) %>%
        mutate(pourcentage = n / sum(n) * 100)
      
      p <- ggplot(data_plot, aes(x = .data[[var]], y = n,
                                 text = paste0(
                                   "<b>", .data[[var]], "</b><br>",
                                   "Fréquence : ", n, "<br>",
                                   "Pourcentage : ", round(pourcentage, 1), "%"))) +
        geom_col(fill = "purple", color = "black") +
        labs(x = etiquette_var,
             y = "Fréquence",
             title = paste("Distribution ", etiquette_titre)) +
        theme_minimal() +
        theme(plot.title = element_text(hjust = 0.5, face = "bold", size = 16),
              axis.title.y = element_text(vjust = 2)) +
        expand_limits(y = max(data_plot$n) * 1.2)
      
      if (var != "self_employed") {
        p <- p + coord_flip()
      }
      if (var == "wellness_program") { 
        p <- p + theme(plot.title = element_text(hjust = 0.5, face = "bold", size = 14))
      }
    }
    
    ggplotly(p, tooltip = "text") %>%
      config(displayModeBar = FALSE)
  })
  # Données réactives
  rv <- reactiveValues(data = survey)
  #observe({ if (is.null(rv$survey)) rv$survey <- prep_data(raw, TRUE, TRUE, TRUE) })
  
  
  # Page 1.2 : Carte
  output$world_map <- renderLeaflet({
    carte_states %>% 
      addProviderTiles(providers$CartoDB.Positron) %>%  
      setView(lng = 0, lat = 20, zoom = 3)
  })
  
  
  #Page 3
  # Fonction de filtrage simple (même logique que le reste du code)
  mp_filter_data <- function(country_in = NULL, gender_in = NULL, age_rng = c(18,60), remote_only = FALSE) {
    d <- survey
    
    # pays
    if (!is.null(country_in) && length(country_in) > 0 && "Country" %in% names(d)) {
      d <- d %>% filter(Country %in% country_in)
    }
    # genre (attention au nom exact 'Gender' utilisé dans le reste du code)
    if (!is.null(gender_in) && length(gender_in) > 0 && "Gender" %in% names(d)) {
      d <- d %>% filter(Gender %in% gender_in)
    }
    # âge (protection si non numérique)
    if ("Age" %in% names(d)) {
      if (!is.numeric(d$Age)) d$Age <- suppressWarnings(as.numeric(as.character(d$Age)))
      if (!all(is.na(d$Age))) d <- d %>% filter(between(Age, age_rng[1], age_rng[2]))
    }
    # télétravail (remote_work colonne utilisée dans le reste du code)
    if (remote_only && "remote_work" %in% names(d)) {
      d <- d %>% filter(remote_work %in% c("Yes","Oui","yes","OUI"))
    }
    d
  }
  
  # Comparaison 1 : barres groupées
  output$plot_mp_1 <- renderPlotly({
    req(input$mp1_group)
    d <- mp_filter_data(country_in = input$mp1_country,
                        gender_in  = input$mp1_gender,
                        age_rng    = input$mp1_age,
                        remote_only= input$mp1_remote_only)
    validate(need(nrow(d) > 0, "Aucune donnée après application des filtres."))
    
    mental_col <- "mental_health_consequence"
    phys_col   <- "phys_health_consequence"
    validate(need(mental_col %in% names(d) && phys_col %in% names(d),
                  "Colonnes de conséquence (mental/physique) introuvables."))
    
    grp_var <- input$mp1_group
    
    if (grp_var == "age_group") {
      d <- d %>% mutate(age_group = cut(as.numeric(Age),
                                        breaks = c(-Inf, 25, 35, 45, 55, Inf),
                                        labels = c("<25","25-34","35-44","45-54","55+"),
                                        right = FALSE))
    }
    
    summary_tab <- d %>%
      filter(!is.na(.data[[grp_var]])) %>%
      group_by(grp_label = .data[[grp_var]]) %>%
      summarise(
        n = n(),
        pct_mental = mean(.data[[mental_col]] %in% c("Oui","Yes","yes","YES"), na.rm = TRUE),
        pct_phys   = mean(.data[[phys_col]]   %in% c("Oui","Yes","yes","YES"), na.rm = TRUE),
        .groups = "drop"
      ) %>%
      filter(n >= input$mp1_minN)
    
    validate(need(nrow(summary_tab) > 0, "Aucun groupe après application du seuil minimal."))
    
    # pivot pour barres côte-à-côte
    df_plot <- summary_tab %>%
      tidyr::pivot_longer(cols = c(pct_mental, pct_phys), names_to = "type", values_to = "pct") %>%
      mutate(type = ifelse(type == "pct_mental", "Conséquence mentale", "Conséquence physique"),
             text = paste0("Groupe: ", as.character(grp_label),
                           "<br>Type: ", type,
                           "<br>Prop: ", scales::percent(pct, 0.1),
                           "<br>N: ", n))
    
    p <- ggplot(df_plot, aes(x = forcats::fct_reorder(as.character(grp_label), pct, .fun = median), y = pct, fill = type, text = text)) +
      geom_col(position = position_dodge(width = 0.8), width = 0.7) +
      scale_y_continuous(labels = scales::percent_format(accuracy = 1), limits = c(0,1)) +
      labs(x = NULL, y = "Proportion", fill = "", title = paste0("Mental vs Physique — groupé par : ", grp_var)) +
      theme_minimal() +
      theme(axis.text.x = element_text(angle = 45, hjust = 1), plot.title = element_text(face = "bold"))
    
    ggplotly(p, tooltip = "text") %>% config(displayModeBar = FALSE)
  })
  
  # Comparaison 2 : scatter plot
  output$plot_mp_2_scatter <- renderPlotly({
    req(input$mp2_group)
    
    d <- mp_filter_data(country_in = input$mp2_country,
                        gender_in  = input$mp2_gender,
                        age_rng    = input$mp2_age,
                        remote_only= input$mp2_remote_only)
    validate(need(nrow(d) > 0, "Aucune donnée après application des filtres."))
    
    mental_col <- "mental_health_consequence"
    phys_col   <- "phys_health_consequence"
    grp_var <- input$mp2_group
    
    if (grp_var == "age_group") {
      d <- d %>% mutate(age_group = cut(as.numeric(Age),
                                        breaks = c(-Inf, 25, 35, 45, 55, Inf),
                                        labels = c("<25","25-34","35-44","45-54","55+"),
                                        right = FALSE))
    }
    
    grp_tab <- d %>%
      filter(!is.na(.data[[grp_var]])) %>%
      group_by(grp_label = .data[[grp_var]]) %>%
      summarise(
        n = n(),
        pct_mental = mean(.data[[mental_col]] %in% c("Oui","Yes","yes","YES"), na.rm = TRUE),
        pct_phys   = mean(.data[[phys_col]]   %in% c("Oui","Yes","yes","YES"), na.rm = TRUE),
        .groups = "drop"
      ) %>%
      filter(n >= input$mp2_minN)
    
    validate(need(nrow(grp_tab) > 0, "Aucun groupe après application du seuil minimal."))
    
    grp_tab <- grp_tab %>%
      mutate(text = paste0("Groupe: ", grp_label,
                           "<br>Proportion mentale: ", scales::percent(pct_mental, 0.1),
                           "<br>Proportion physique: ", scales::percent(pct_phys, 0.1),
                           "<br>N: ", n))
    
    p <- ggplot(grp_tab, aes(x = pct_mental, y = pct_phys, color = grp_label, text = text)) +
      geom_point(size = 4, alpha = 0.8) +
      geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "gray50") +
      scale_x_continuous(labels = scales::percent_format(accuracy = 1), limits = c(0,1)) +
      scale_y_continuous(labels = scales::percent_format(accuracy = 1), limits = c(0,1)) +
      labs(x = "Proportion conséquences mentales", y = "Proportion conséquences physiques",
           title = paste0("Scatter : Mental vs Physique — groupé par ", grp_var),
           color = "Groupe") +
      theme_minimal() +
      theme(plot.title = element_text(face = "bold"))
    
    ggplotly(p, tooltip = "text") %>% config(displayModeBar = FALSE)
  })
  
  # Page 4
  N <- nrow(survey)
  pct <- function(x) paste0(round(100 * x, 1), "%")
  
  # Ligne 1 
  pct_coworker   <- mean(survey$coworkers %in% c("Oui", "Certains"), na.rm = TRUE)
  pct_superior  <- mean(survey$supervisor %in% c("Oui", "Certains"), na.rm = TRUE)
  pct_MH_interv  <- mean(survey$mental_health_interview == "Oui", na.rm = TRUE)
  
  # Ligne 2 
  pct_MH_consequence  <- mean(survey$mental_health_consequence == "Oui", na.rm = TRUE)
  pct_SP_consequence  <- mean(survey$phys_health_consequence == "Oui", na.rm = TRUE)
  pct_mental_physical <- mean(survey$mental_vs_physical == "Oui", na.rm = TRUE)
  
  # Ligne 3
  pct_benefits     <- mean(survey$benefits == "Oui", na.rm = TRUE)
  pct_interfere <- mean(survey$work_interfere %in% c("Des fois", "Souvent"), na.rm = TRUE)
  pct_seek_help <- mean(survey$seek_help == "Non", na.rm = TRUE)
  
  #Autres
  pct_treatement            <- mean(survey$treatement == "Oui",     na.rm = TRUE)
  pct_care_option      <- mean(survey$care_option == "Oui", na.rm = TRUE)
  pct_wellness_program <- mean(survey$wellness_program == "Oui", na.rm = TRUE)
  pct_seek_help        <- mean(survey$seek_help == "Oui", na.rm = TRUE)
  pct_SP_interv      <- mean(survey$phys_health_interv == "Oui" , na.rm = TRUE)
  pct_obs_consequence  <- mean(survey$obs_consequence == "Oui", na.rm = TRUE)
  pct_leave            <- mean(survey$leave == "Oui", na.rm = TRUE)
  pct_family_history   <- mean(survey$family_history == "Oui", na.rm = TRUE)
  
  
  # 3) valueBoxes
  output$vb_coworker <- renderValueBox({
    valueBox(value = pct(pct_coworker),
             subtitle = "peuvent discuter de leur santé mentale avec leur collègue",
             icon = icon("users"),
             color = "aqua")
  })
  output$vb_supervisor <- renderValueBox({
    valueBox(value = pct(pct_superior),
             subtitle = "peuvent discuter de leur santé mentale avec leur supérieur",
             icon = icon("users"),
             color = "aqua")
  })
  output$vb_MH_interv <- renderValueBox({
    valueBox(value = pct(pct_MH_interv),
             subtitle = "peuvent parler de leur santé mentale à leur entretient",
             icon = icon("briefcase"),
             color = "aqua")
  })
  
  output$vb_MH_consequence <- renderValueBox({
    valueBox(value = pct(pct_MH_consequence),
             subtitle = "pensent que parler de leur santé mentale peut avoir des répercussions négatives",
             icon = icon("hand-holding-heart"),
             color = "yellow")
  })
  output$vb_phys_consequence <- renderValueBox({
    valueBox(value = pct(pct_SP_consequence),
             subtitle = "pensent que parler de leur santé physique peut avoir des répercussions négatives",
             icon = icon("hand-holding-heart"),
             color = "yellow")
  })
  output$vb_interfere <- renderValueBox({
    valueBox(value = pct(pct_interfere),
             subtitle = "sentent que leur travail interfère avec leur condition mentale",
             icon = icon("shield"),
             color = "yellow")
  })
  
  
  output$vb_benefits <- renderValueBox({
    valueBox(value = pct(pct_benefits),
             subtitle = "ont un employeur qui leur fournit des programmes d'aide",
             icon = icon("medkit"),
             color = "purple")
  })
  
  
  output$vb_mental_physical <- renderValueBox({
    valueBox(value = pct(pct_mental_physical),
             subtitle = "pensent que leur employeur prend autant au sérieux la santé mentale que la santé physique",
             icon = icon("scale-balanced"),
             color = "purple")
  })
  
  output$vb_seek_help <- renderValueBox({
    valueBox(value = pct(pct_seek_help),
             subtitle = "des employeurs ne fournissent aucune ressource pour des problèmes de santé mentale et comment demander de l'aide",
             icon = icon("medkit"),
             color = "purple")
  })
  
  ###Pour la carte du monde
  #Définit un seuil n>=5
  df_country_all <- survey  %>%
    mutate(code_pays      = countrycode(Country, "country.name", "iso3c"),
           coworkers_ok   = coworkers  %in% c("Oui","Certains"),
           supervisor_ok  = supervisor %in% c("Oui","Certains"),
           MH_interv_ok   = mental_health_interview == "Oui",
           MH_cons_ok     = mental_health_consequence == "Oui",
           SP_cons_ok     = phys_health_consequence   == "Oui",
           mental_phys_ok = mental_vs_physical        == "Oui",
           benefits_ok    = benefits == "Oui",
           interfer_ok    = work_interfere %in% c("Des fois","Souvent"),
           seek_help_ok   = seek_help == "Oui",
           treat_ok       = treatment == "Oui",
           care_opt_ok    = care_options == "Oui",
           well_prog_ok   = wellness_program == "Oui",
           SP_interv_ok   = phys_health_interview == "Oui",
           obs_cons_ok    = obs_consequence == "Oui",
           leave_ok       = leave == "Oui",
           fam_hist_ok    = family_history == "Oui"
    ) %>%
    filter(!is.na(code_pays)) %>%
    group_by(code_pays) %>%
    summarise(
      n                    = n(),
      pct_coworker         = mean(coworkers_ok,   na.rm = TRUE),
      pct_superior         = mean(supervisor_ok,  na.rm = TRUE),
      pct_MH_interv        = mean(MH_interv_ok,   na.rm = TRUE),
      pct_MH_consequence   = mean(MH_cons_ok,     na.rm = TRUE),
      pct_SP_consequence   = mean(SP_cons_ok,     na.rm = TRUE),
      pct_mental_physical  = mean(mental_phys_ok, na.rm = TRUE),
      pct_benefits         = mean(benefits_ok,    na.rm = TRUE),
      pct_interfere        = mean(interfer_ok,    na.rm = TRUE),
      pct_seek_help        = mean(seek_help_ok,   na.rm = TRUE),
      pct_treatment        = mean(treat_ok,       na.rm = TRUE),
      pct_care_option      = mean(care_opt_ok,    na.rm = TRUE),
      pct_wellness_program = mean(well_prog_ok,   na.rm = TRUE),
      pct_SP_interv        = mean(SP_interv_ok,   na.rm = TRUE),
      pct_obs_consequence  = mean(obs_cons_ok,    na.rm = TRUE),
      pct_leave            = mean(leave_ok,       na.rm = TRUE),
      pct_family_history   = mean(fam_hist_ok,    na.rm = TRUE),
      .groups = "drop"
    )  %>%
    mutate(
      nom_pays = countrycode(code_pays, "iso3c", "country.name")
    )    
  
  df_country <- reactive({
    if (isTRUE(input$minN)) {
      dplyr::filter(df_country_all, n >= 5)
    } else df_country_all
  })
  
  # 4) Titre dynamique selon la métrique
  metric_title <- reactive({
    switch(input$metric,
           pct_treatment  = "la prise en charge ",
           pct_interfere = "l’interférence du travail avec la santé mentale",
           pct_benefits  = "le fait que l'employeur offre des avantages pour la santé mentale",
           pct_care_option = "la connaissance des options de soins en santé mentale",
           pct_wellness_program = "l’accès à un programme de bien-être au travail",
           pct_seek_help = "la facilité d’obtenir de l’aide en santé mentale",
           pct_MH_consequence = "la crainte de conséquences négatives liées à la santé mentale",
           pct_SP_consequence = "la crainte de conséquences négatives liées à la santé physique",
           pct_coworker = "l’ouverture des collègues à en discuter",
           pct_superior = "l’ouverture du supérieur à en discuter",
           pct_MH_interv = "le confort à aborder la santé mentale en entretien",
           pct_SP_interv = "le confort à aborder la santé physique en entretien",
           pct_mental_physical = "la perception d’équité santé mentale vs santé physique pour l’employeur",
           pct_obs_consequence = "les conséquences observées chez des collègues",
           pct_family_history = "les antécédents familiaux en santé mentale",
           pct_leave = "la facilité d’obtenir un congé pour raison de santé mentale"
           
    )
  })
  output$map_title <- renderUI({
    h3(paste("Santé mentale par pays selon ", metric_title()))
  })
  
  # Afficher le Graphique
  output$map_plot <- renderPlotly({
    d <- df_country()
    zbrut <- d[[input$metric]]
    zpond <- poids(zbrut, d$n)
    plot_ly(
      type = "choropleth",
      locations   = d$code_pays,
      z           = zpond,
      locationmode= "ISO-3",
      colorscale  = "Viridis",
      marker = list(line = list(color = "white", width = 0.7)),
      zmin = 0, zmax = 1,
      colorbar = list(title = "Proportion",
                      tickformat = ".0%" ),
      text = paste0(
        d$code_pays, "<br>",
        "Proportion: ", pct(zpond), "<br>",
 #      "Proportion brute: ", pct(zbrut), "<br>",
        "Population = ", scales::comma(d$n)
      ),
      hoverinfo = "text",
      key = d$code_pays,          
      source = "map_world_click" 
    
    ) 
  })
  #Pour lier le clic aux données
  clicked_iso3 <- reactive({
    ev <- plotly::event_data("plotly_click", source = "map_world_click")
    if (is.null(ev) || is.null(ev$key)) return(NULL)
    as.character(ev$key[1])
  })
  #Pour effectuer un classement des pays
  classement_df <- reactive({
    d <- df_country()
    req(nrow(d) > 0, input$metric %in% names(d))
    val_brute <- d[[ input$metric ]]
    val_pond  <- poids(val_brute, d$n)
    
    d %>%
      mutate(
        valeur_brute    = val_brute,
        valeur_pond = val_pond
      ) %>%
      arrange(desc(valeur_pond)) %>%
      mutate(Rang = row_number())
  })
  
  output$clicked_country_info <- renderUI({
    iso3 <- clicked_iso3()
    d <- classement_df()
    if (is.null(iso3) || !(iso3 %in% d$code_pays)) {
      return(HTML("<em>Cliquez un pays sur la carte pour le surligner dans le classement.</em>"))
    }
    ligne <- d[d$code_pays == iso3, , drop = FALSE]
    HTML(sprintf(
      "<b>Pays cliqué :</b> %s (%s) — <b>Rang :</b> %d / %d — <b>Valeur :</b> %s — <b>N :</b> %s",
      ligne$nom_pays, ligne$code_pays, ligne$Rang, nrow(d),
      scales::percent(ligne$value, accuracy = 0.1),
      scales::comma(ligne$n)
    ))
  })
  output$classement_table <- DT::renderDataTable({
    d <- classement_df()
    iso3 <- clicked_iso3()
    
    d_aff <- d %>%
      dplyr::mutate(
        `Pays`    = nom_pays,
#        `Valeur brute`  = scales::percent(valeur_brute, accuracy = 0.1),
        `Valeur`  = scales::percent(valeur_pond, accuracy = 0.1),
        `N`       = scales::comma(n)
      ) %>%
      dplyr::select(Rang, `Pays`, `Valeur`, `N`)
    
  dt <- DT::datatable(
    d_aff,
    options = list(
      pageLength = 10,
      order = list(list(0, "asc")),
      dom = 'tp'
    ),
    rownames = FALSE,
    selection = "none",
    escape = FALSE
  )
  # surbrillance (si clic)
  if (!is.null(iso3) && iso3 %in% d$code_pays) {
    rang_clicked <- d$Rang[d$code_pays == iso3]
    dt <- DT::formatStyle(
      dt, "Rang",
      target = "row",
      backgroundColor = DT::styleEqual(rang_clicked, "rgba(255, 235, 59, 0.35)"),
      fontWeight = DT::styleEqual(rang_clicked, "bold")
    )
  }
  dt
  })
  
  #######Si on regarde par État
  state_name_map <- setNames(state.name, state.abb)
  state_name_map <- c(state_name_map, "DC" = "District of Columbia")  # DC en plus
  
  survey_us <- survey %>%
    mutate(
      Country = trimws(Country),
      is_us = grepl("United", Country, ignore.case = TRUE) ,
    ) %>%
    filter(is_us, !is.na(state))
  
  survey_us <- survey_us %>%
    mutate(
      flag_benefits     = benefits == "Oui",
      flag_interf    = work_interfere %in% c("Souvent","Des fois"),
      flag_treatment     = treatment == "Oui",
      flag_cow       = coworkers %in% c("Oui","Certains"),
      flag_sup       = supervisor %in% c("Oui","Certains"),
      flag_care      = care_options == "Oui",
      flag_well      = wellness_program == "Oui",
      flag_seek      = seek_help == "Oui",
      flag_mh_int    = mental_health_interview == "Oui",
      flag_sp_int    = phys_health_interview == "Oui",
      flag_mh_cons   = mental_health_consequence == "Oui",
      flag_sp_cons   = phys_health_consequence   == "Oui",
      flag_mvsp      = mental_vs_physical        == "Oui",
      flag_obs_cons  = obs_consequence           == "Oui"
    )
  df_state_all <- survey_us %>%
    group_by(state) %>%
    summarise(
      n                    = n(),
      pct_benefits         = mean(flag_benefits,   na.rm = TRUE),
      pct_interfere        = mean(flag_interf,  na.rm = TRUE),
      pct_treatment        = mean(flag_treatment,   na.rm = TRUE),
      pct_coworker         = mean(flag_cow,     na.rm = TRUE),
      pct_superior         = mean(flag_sup,     na.rm = TRUE),
      pct_care_option      = mean(flag_care,    na.rm = TRUE),
      pct_wellness_program = mean(flag_well,    na.rm = TRUE),
      pct_seek_help        = mean(flag_seek,    na.rm = TRUE),
      pct_MH_interv        = mean(flag_mh_int,  na.rm = TRUE),
      pct_SP_interv        = mean(flag_sp_int,  na.rm = TRUE),
      pct_MH_consequence   = mean(flag_mh_cons, na.rm = TRUE),
      pct_SP_consequence   = mean(flag_sp_cons, na.rm = TRUE),
      pct_mental_physical  = mean(flag_mvsp,    na.rm = TRUE),
      pct_obs_consequence  = mean(flag_obs_cons,na.rm = TRUE),
      .groups = "drop"
    )%>%
    mutate(state_name = state_name_map[state])
  
  df_state <- reactive({
    if (isTRUE(input$minN)) dplyr::filter(df_state_all, n >= 5) else df_state_all
  })
  metric_state_title <- reactive({
    switch(input$metric_state,
           pct_treatment  = "la prise en charge ",
           pct_interfere = "l’interférence du travail avec la santé mentale",
           pct_benefits  = "le fait que l'employeur offre des avantages pour la santé mentale",
           pct_care_option = "la connaissance des options de soins en santé mentale",
           pct_wellness_program = "l’accès à un programme de bien-être au travail",
           pct_seek_help = "la facilité d’obtenir de l’aide en santé mentale",
           pct_MH_consequence = "la crainte de conséquences négatives liées à la santé mentale",
           pct_SP_consequence = "la crainte de conséquences négatives liées à la santé physique",
           pct_coworker = "l’ouverture des collègues à en discuter",
           pct_superior = "l’ouverture du supérieur à en discuter",
           pct_MH_interv = "le confort à aborder la santé mentale en entretien",
           pct_SP_interv = "le confort à aborder la santé physique en entretien",
           pct_mental_physical = "la perception d’équité santé mentale vs santé physique pour l’employeur",
           pct_obs_consequence = "les conséquences observées chez des collègues",
           pct_family_history = "les antécédents familiaux en santé mentale",
           pct_leave = "la facilité d’obtenir un congé pour raison de santé mentale"
           
    )
  }) 
  #On affiche le graphique
  output$map_us_title <- renderUI({
    h3(paste("Santé mentale par État selon ", metric_state_title()))
  })
  
  output$map_us <- renderPlotly({
    d <- df_state(); 
    req(nrow(d) > 0, input$metric_state %in% names(d))
    
    z_brut <- d[[ input$metric_state ]]
    z_pond <- poids(z_brut, d$n)

        plot_ly(
      type = "choropleth",
      locations   = d$state,
      z           = z_pond,
      locationmode= "USA-states",
      colorscale  = "Cividis",
      marker = list(line = list(color = "white", width = 0.7)),
      zmin = 0, zmax = 1,
      colorbar = list(title = "Proportion",
                      tickformat = ".0%" ),
      text = paste0(
        "État: ", d$state_name, "<br>",
        "Proportion: ", pct(z_pond), "<br>",
#        "Proportion brute: ", pct(z_brut), "<br>",
        "Population = ", scales::comma(d$n)
      ),
      hoverinfo = "text",
      key = d$state,          
      source = "map_us_click"
    )  %>%
      layout(
        geo = list(scope = "usa", projection = list(type = "albers usa"),
                   margin = list(l=0, r=0, t=60, b=0)
        )
      )
  })
  #Lors du clic de l'État
  clicked_state <- reactive({
    ev <- plotly::event_data("plotly_click", source = "map_us_click")
    if (is.null(ev) || is.null(ev$key)) return(NULL)
    as.character(ev$key[1])   # abréviation (ex: "CA")
  })
  #Tableau de classement par État
  classement_state_df <- reactive({
    d <- df_state()
    req(nrow(d) > 0, input$metric_state %in% names(d))
    val_brute <- d[[ input$metric_state ]]
    val_pond  <- poids(val_brute, d$n)
    
    d %>%
      mutate(
 #       valeur_brute    = val_brute,
        valeur_pond = val_pond
      ) %>%
      arrange(desc(valeur_pond)) %>%
      mutate(Rang = row_number())
  })
  #Affichage
  output$clicked_state_info <- renderUI({
    st <- clicked_state()
    d  <- classement_state_df()
    if (is.null(st) || !(st %in% d$state)) {
      return(HTML("<em>Cliquez un État sur la carte pour le surligner dans le classement.</em>"))
    }
    ligne <- d[d$state == st, , drop = FALSE]
    HTML(sprintf(
      "<b>État cliqué :</b> %s (%s) — <b>Rang :</b> %d / %d — <b>Valeur :</b> %s — <b>N :</b> %s",
      ligne$state_name, ligne$state, ligne$Rang, nrow(d),
      scales::percent(ligne$value, accuracy = 0.1),
      scales::comma(ligne$n)
    ))
  })
  output$classement_state_table <- DT::renderDataTable({
    d  <- classement_state_df()
    st <- clicked_state()
    
    d_aff <- d %>%
      dplyr::mutate(
        `État`   = state_name,
        `Valeur` = scales::percent(valeur_pond, accuracy = 0.1),
#        `Valeur brute` = scales::percent(valeur_brute, accuracy = 0.1),
        `N`      = scales::comma(n)
      ) %>%
      dplyr::select(Rang, `État`, `Valeur`,  `N`)
    
    dt <- DT::datatable(
      d_aff,
      options = list(
        pageLength = 10,
        order = list(list(0, "asc")),
        dom = 'tp'
      ),
      rownames = FALSE,
      selection = "none",
      escape = FALSE
    )
    
    # Surligne la ligne correspondant à l'État cliqué
    if (!is.null(st) && st %in% classement_state_df()$state) {
      rang_clicked <- classement_state_df()$Rang[classement_state_df()$state == st]
      dt <- DT::formatStyle(
        dt, "Rang",
        target = "row",
        backgroundColor = DT::styleEqual(rang_clicked, "rgba(255, 235, 59, 0.35)"),
        fontWeight      = DT::styleEqual(rang_clicked, "bold")
      )
    }
    dt
  })
  
  
  # Page 5 : Données brutes
  #Revoir le fichier des données pour afficher les bonnes colonnes et non celles qui ne sont pas corrigées
  output$donnees_table <- DT::renderDT({
    DT::datatable(
      survey,                          
      filter   = "top",
      rownames = FALSE,
      options  = list(
        pageLength = 15,
        scrollX    = TRUE,
        lengthMenu = c(10, 25, 50, 100)
      )
    )
  })
  #Pour la 2e sous page
  output$dq_na <- renderDT({
    d <- rv$data
    req(is.data.frame(d), nrow(d) > 0, ncol(d) > 0)  # s'assure que d est prêt
    m <- as.data.frame(d)                            # force 2D data.frame
    out <- tibble::tibble(
      var    = names(m),
      pct_na = round(colMeans(is.na(m)) * 100, 1)    # <-- on garde colMeans
    ) %>%
      dplyr::arrange(dplyr::desc(pct_na))
    datatable(out, options = list(pageLength = 10), rownames = FALSE)
  })
  
  output$dq_card <- renderDT({
    d <- rv$data
    req(is.data.frame(d), nrow(d) > 0, ncol(d) > 0)
    m <- as.data.frame(d)
    out <- tibble::tibble(
      var  = names(m),
      card = vapply(m, function(x) length(unique(stats::na.omit(x))), integer(1))
    ) %>%
      dplyr::arrange(dplyr::desc(card))
    datatable(out, options = list(pageLength = 10), rownames = FALSE)
  })
  
  # output$dq_flags <- renderPrint({
  #   d <- rv$data
  #   req(is.data.frame(d), nrow(d) > 0, ncol(d) > 0)
  #   m <- as.data.frame(d)
  #   card  <- vapply(m, function(x) length(unique(stats::na.omit(x))), integer(1))
  #  pctNa <- colMeans(is.na(m))                      # <-- on garde colMeans
  #   sus <- names(m)[ (card > 100) | (pctNa > 0.50) ]
  #   if (length(sus) == 0) cat("Rien de critique détecté ✅")
  #   else cat("À surveiller :", paste(sus, collapse = ", "))
  # })
  
  
  #Page 6 - Commentaires à afficher                                              
  output$comms <- DT::renderDT({
    
    comments <- survey %>% dplyr::filter(!is.na(comments) & comments != "") #Pour garder seulement les commentaires non vides
    
    if (!is.null(input$treatment_comment) && input$treatment_comment != "Tous"){ #Applique le filtre si on ne sélectionne pas le choix "Tous"
      comments<-comments[comments$treatment == input$treatment_comment, , drop = FALSE]
    }
    
    # Génère une liste
    DT::datatable(
      comments[,"comments", drop = FALSE],      
      colnames = "Commentaires des employés",
      rownames = FALSE,
      options = list(
        pageLength = 15,                 
        lengthMenu = c(20,50,100),      
        autoWidth = FALSE,
        scrollX = FALSE
      )
    )
  })
  
  #Pour afficher une boîte contenant le nombre de commentaires. 
  output$nb_commentaires <- renderInfoBox({
    if (!is.null(input$treatment_comment) && input$treatment_comment != "Tous"){ #Applique le filtre si on ne sélectionne pas le choix "Tous"
      comments<-comments[comments$treatment == input$treatment_comment, , drop = FALSE]
    }
    nb_comm <-sum(!is.na(survey$comments) & survey$comments != "")
    infoBox(title="Nombre total de commentaires",
            value=nb_comm,
            icon = icon("comments"),
            color = "navy",
            fill = TRUE)
  })
  output$nuage_mot <- renderPlot({
    nuage_plot
  })
  
  make_tokens <- function(txt){
    txt <- tolower(gsub("[^a-zàâäçéèêëîïôöùûüÿñ\\s]", " ", txt))
    w <- unlist(strsplit(txt, "\\s+"))
    sw_en <- tidytext::stop_words$word
    sw_fr <- c("de","la","le","les","des","du","un","une","et","ou","au","aux","d","l","à",
               "en","dans","pour","par","sur","avec","sans","ne","pas","plus","que","qui",
               "se","ce","cette","ces","son","sa","ses","leur","leurs","est","sont","été",
               "où","qu","j","je","tu","il","elle","on","nous","vous","ils","elles")
    w[ !(w %in% c(sw_en, sw_fr, "", NA)) ]
  }
  
  output$wc_comments <- renderPlot({
    req("comments" %in% names(rv$data))
    txt <- paste(na.omit(rv$data$comments), collapse = " ")
    words <- table(make_tokens(txt))
    words <- sort(words[words >= input$minfreq], decreasing = TRUE)
    validate(need(length(words) > 0, "Pas assez de mots pour générer le nuage — baisse la fréquence minimale."))
    set.seed(42)
    suppressWarnings(
      wordcloud(names(words), as.numeric(words),
                max.words = input$maxwords, random.order = FALSE)
    )
  })%>% bindCache(rv$data, input$minfreq, input$maxwords)
  
  #Bigrams
  output$plot_bigrams <- renderPlot({
    req("comments" %in% names(rv$data), isTRUE(input$bigrams))
    d <- rv$data %>% select(comments) %>% filter(!is.na(comments))
    if (nrow(d)==0) return(NULL)
    big <- d %>%
      unnest_tokens(bigram, comments, token = "ngrams", n = 2) %>%
      separate(bigram, c("w1","w2"), sep = " ", remove = FALSE) %>%
      filter(!w1 %in% tidytext::stop_words$word,
             !w2 %in% tidytext::stop_words$word) %>%
      count(bigram, sort = TRUE) %>% slice_head(n = 20)
    if (nrow(big)==0) return(NULL)
    ggplot(big, aes(reorder(bigram, n), n)) +
      geom_col() + coord_flip() + theme_minimal() +
      labs(x = NULL, y = "Fréquence", title = "Top bigrams (comments)")
  })
  
}

shinyApp(ui = ui1, server = server1)
