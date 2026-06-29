#install.packages(c("tidytext","dplyr","stringr","wordcloud","RColorBrewer"))
library(dplyr)
library(stringr)
library(tidytext)
library(wordcloud)
library(RColorBrewer)
library(readr)
library(stringr)
library(plotly)
library(tidytext)
library(stopwords)       
library(wordcloud)
library(RColorBrewer)
library(tidyr)
library(shinydashboard)
library(leaflet)
library(DT)
library(bslib)
library(wordcloud)
library(shiny)
library(countrycode)



survey <- read.csv("data/survey.csv")
head(survey)
summary(survey)

#PRÉTRAITEMENT DES DONNÉES

#Age
  #Il y a des données incohérentes : exemple 999999, 329, 5, 8, 11, -1, -29, -1726. Il faut les retirer
  survey <- survey %>% filter(18<=survey$Age & survey$Age<=90)

#Pays
  #Vérifions qu'il n'y a pas des doublons pour les noms des pays
  unique(survey$Country); unique(survey$state)

#Sexe
  unique(survey$Gender)

  survey$Gender <- ifelse(grepl("woman|she|female|^F", survey$Gender, ignore.case = TRUE), "Femme",
                          ifelse(grepl("man|guy|male|^M", survey$Gender, ignore.case = TRUE), "Homme","Autre"))
  table(survey$Gender)

#NO_employe
  survey$no_employees <- ifelse(survey$no_employees == "1-5", "Moins de 5 employés",
                                 ifelse(survey$no_employees == "6-25", "De 6 à 25 employés",
                                        ifelse(survey$no_employees == "26-100", "De 26 à 100 employés",
                                               ifelse(survey$no_employees == "100-500", "De 100 à 500 employés",
                                                      ifelse(survey$no_employees == "500-1000", "De 500 à 1000 employés",
                                                             ifelse(survey$no_employees == "More than 1000", "Plus de 1000 employés", NA))))))

  survey$no_employees <- factor(survey$no_employees,levels = c("Moins de 5 employés", "De 6 à 25 employés", 
                                                               "De 26 à 100 employés", "De 100 à 500 employés", 
                                                               "De 500 à 1000 employés", "Plus de 1000 employés"), ordered = TRUE)
  
  survey <- survey %>% mutate(
    self_employed = recode(self_employed, "Yes" = "Travailleur autonome", "No" = "Salarié"),
    family_history = recode(family_history, "Yes" = "Oui", "No" = "Non"),
    treatment = recode(treatment, "Yes" = "Oui", "No" = "Non"),
    work_interfere = recode(work_interfere, "Never" = "Jamais", "Sometimes" = "Des fois", "Rarely" = "Rarement", "Often" = "Souvent"),
    remote_work = recode(remote_work, "Yes" = "Oui", "No" = "Non"),
    tech_company = recode(tech_company, "Yes" = "Oui", "No" = "Non"),
    benefits = recode(benefits, "Yes" = "Oui", "No" = "Non", "Don't know" = "Ne sait pas"),
    care_options = recode(care_options, "Yes" = "Oui", "No" = "Non", "Not sure" = "N'est pas sûr"),
    wellness_program = recode(wellness_program, "Yes" = "Oui", "No" = "Non", "Don't know" = "Ne sait pas"),
    seek_help = recode(seek_help, "Yes" = "Oui", "No" = "Non", "Don't know" = "Ne sait pas"),
    leave = recode(leave, "Somewhat difficult" = "Plutôt difficile", "Somewhat easy" = "Plutôt facile", "Very difficult"= "Très difficile", "Very easy"= "Très facile", "Don't know" = "Ne sait pas"),
    mental_health_consequence = recode(mental_health_consequence, "Yes" = "Oui", "No" = "Non", "Maybe" = "Peut-être"),
    phys_health_consequence = recode(phys_health_consequence,"Yes" = "Oui", "No" = "Non", "Maybe" = "Peut-être"),
    coworkers = recode(coworkers, "Yes"="Oui", "No"="Non", "Some of them"="Certains"),
    supervisor = recode(supervisor, "Yes"="Oui", "No"="Non", "Some of them"="Certains"),
    mental_health_interview = recode(mental_health_interview,"Yes" = "Oui", "No" = "Non", "Maybe" = "Peut-être"),
    phys_health_interview = recode(phys_health_interview,"Yes" = "Oui", "No" = "Non", "Maybe" = "Peut-être"),
    mental_vs_physical = recode(mental_vs_physical,"Yes" = "Oui", "No" = "Non", "Don't know" = "Ne sait pas"),
    obs_consequence = recode(obs_consequence,"Yes" = "Oui", "No" = "Non"),
    anonymity = recode(anonymity,"Yes" = "Oui", "No" = "Non", "Don't know" = "Ne sait pas")
) 
  
 table(survey$Country)
  survey %>%
    filter(!is.na(Country)) %>%
    count(Country) %>%
    filter(n > 8) %>%
    nrow()    
  
#### Il faudra créer un autre programme pour les données qui seront utilisées dans le Shiny (tout ce qui est en dessous)

  app_theme <- bs_theme(
    version  = 5,
    bootswatch = "flatly",
    base_font   = font_google("Inter"),
    heading_font= font_google("Poppins")
  )
  
#Pour rajouter la longitude et latitude des pays et states
  carte_monde<-read.csv("data/world_country_values.csv")
  
  donnees_usa<-carte_monde %>% select(-c(country_code, latitude, longitude, country))
  donnees_monde <-carte_monde %>% select(c(country_code, latitude, longitude, country))
  
  survey<-left_join(survey, donnees_monde, by=c("Country" = "country"))
  survey<-left_join(survey, donnees_usa, by=c("state" = "usa_state_code"))

#Pour corriger certaines données qui ont été mal jointes parce qu'elles ont le meme code que ceux des states
  vrais_states <- c("United States")
  survey <- survey %>% 
    mutate(state = if_else(!Country %in% vrais_states, NA_character_, state) )
  
  repondants_monde <- survey %>%
    group_by(Country) %>%
    summarise(Nb_rep = n()) %>%
    arrange(desc(Nb_rep))
  
  repondant_usa <- survey %>%
    group_by(Country,state) %>%
    summarise(Nb_rep_usa = n()) %>%
    arrange(desc(Nb_rep_usa))
  repondants <- full_join(repondants_monde,repondant_usa, by=("Country"))
  
  repondants<-left_join(repondants,donnees_monde, by=c("Country" = "country"))
  repondants<-left_join(repondants,donnees_usa, by=c("state" = "usa_state_code"))
  repondants <- repondants %>%
    mutate(
      latitude  = if_else(Country == "United States", NA_real_, latitude),
      longitude = if_else(Country == "United States", NA_real_, longitude)
    )
  #Affichage de la carte du monde ainsi que les données par répondants 
    carte_repondants <- leaflet()
    carte_repondants <- addTiles(carte_repondants)
    #taille <- pmax(4, repondants$Nb_rep / max(repondants$Nb_rep, na.rm=TRUE) * 20)
    
    carte_repondants <- addMarkers(
      map = carte_repondants,
      lng = repondants$longitude,
      lat = repondants$latitude,
      popup = paste0(repondants$Nb_rep, " répondants dans ce pays:", "\n", repondants$Country),
      clusterOptions = markerClusterOptions()
    )
  #Pour rajouter le nombre de répondants par État
    carte_states <- addMarkers(
      map = carte_repondants,
      lng = repondants$usa_state_longitude,
      lat = repondants$usa_state_latitude,
      popup = paste(repondants$Nb_rep_usa, " répondants dans cet État:","\n", repondants$usa_state),
      clusterOptions = markerClusterOptions())

  #############
