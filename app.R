# Installer les packages si nécessaire :
# install.packages(c("shiny", "bslib", "dplyr", "ggplot2", "scales", "readr"))

library(shiny)
library(bslib)
library(dplyr)
library(ggplot2)
library(scales)
library(readr)

# --- 1. Chargement et nettoyage des données ---
candidates <- c(
  "owid_co2.csv",
  "../owid_co2.csv",
  "C:/Cours/Année 3/DataViz/co2/owid_co2.csv"
)
existing <- candidates[file.exists(candidates)]

if (length(existing) == 0) {
  stop(
    "Fichier owid_co2.csv introuvable. Verifiez qu'il est bien present dans ",
    "C:/Cours/Année 3/DataViz/co2/owid_co2.csv"
  )
}

raw_df <- read_csv(existing[1], show_col_types = FALSE)

co2_countries <- raw_df %>%
  filter(!is.na(iso_code), iso_code != "") %>%
  mutate(
    year = as.integer(year),
    co2_gt = co2 / 1000,               # Mt -> Gt
    cum_gt = cumulative_co2 / 1000     # Mt -> Gt cumulées
  )

years_available <- sort(unique(co2_countries$year[!is.na(co2_countries$co2)]))
default_year <- ifelse(2024 %in% years_available, 2024, max(years_available))
default_compare <- c("China", "United States", "India", "Russia", "Japan", "Germany", "France")

# --- 2. Charte graphique Dark Mode ---
bg_main   <- "#0f141b"
bg_card   <- "#171e29"
bg_panel  <- "#1e2736"
txt_main  <- "#f1f5f9"
txt_muted <- "#94a3b8"
grid_col  <- "#273244"

col_cyan   <- "#38bdf8"  # Volume total (Okabe-Ito adapté dark)
col_blue   <- "#0ea5e9"
col_coral  <- "#fb7185"  # Par habitant / contraste
col_amber  <- "#fbbf24"
col_slate  <- "#64748b"

# Thème ggplot2 assorti au fond sombre
theme_dark_viz <- function(base_size = 13) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.background   = element_rect(fill = bg_card, color = NA),
      panel.background  = element_rect(fill = bg_card, color = NA),
      panel.grid.major.x = element_line(color = grid_col, linewidth = 0.4),
      panel.grid.major.y = element_blank(),
      panel.grid.minor   = element_blank(),
      text              = element_text(color = txt_main),
      axis.text         = element_text(color = txt_main, size = 11),
      axis.title        = element_text(color = txt_muted, size = 11),
      plot.title        = element_text(color = txt_main, face = "bold", size = 14, margin = margin(b = 4)),
      plot.subtitle     = element_text(color = txt_muted, size = 11, margin = margin(b = 12)),
      strip.text        = element_text(color = txt_main, face = "bold", size = 12),
      strip.background  = element_rect(fill = bg_panel, color = NA),
      legend.background = element_rect(fill = bg_card, color = NA),
      legend.key        = element_rect(fill = bg_card, color = NA),
      legend.text       = element_text(color = txt_main),
      legend.title      = element_text(color = txt_muted, face = "bold")
    )
}

# CSS personnalisé pour un rendu studio moderne
custom_css <- paste0("
  body { background-color: ", bg_main, "; color: ", txt_main, "; }
  .hero-banner {
    background: linear-gradient(135deg, #162235 0%, #0f172a 100%);
    border-bottom: 1px solid #263348;
    padding: 18px 28px;
    margin-bottom: 0;
  }
  .hero-badge {
    display: inline-block;
    background: rgba(56, 189, 248, 0.15);
    color: #38bdf8;
    border: 1px solid rgba(56, 189, 248, 0.35);
    border-radius: 999px;
    padding: 3px 12px;
    font-size: 0.78rem;
    font-weight: 600;
    letter-spacing: 0.04em;
    text-transform: uppercase;
    margin-bottom: 6px;
  }
  .hero-title {
    font-size: 1.55rem;
    font-weight: 700;
    color: #f8fafc;
    margin: 0 0 4px 0;
  }
  .hero-subtitle {
    font-size: 0.94rem;
    color: #94a3b8;
    margin: 0;
  }
  .navbar {
    background-color: #131a24 !important;
    border-bottom: 1px solid #263348;
  }
  .bslib-sidebar-layout > .sidebar {
    background-color: #141b26 !important;
    border-right: 1px solid #263348 !important;
  }
  .sidebar-section {
    background-color: #1b2433;
    border: 1px solid #293548;
    border-radius: 10px;
    padding: 12px 14px;
    margin-bottom: 12px;
  }
  .sidebar-section-title {
    font-size: 0.8rem;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.05em;
    color: #38bdf8;
    margin-bottom: 10px;
  }
  .card {
    background-color: ", bg_card, " !important;
    border: 1px solid #263348 !important;
    border-radius: 12px !important;
    box-shadow: 0 4px 20px rgba(0,0,0,0.25);
  }
  .card-header {
    background-color: rgba(255,255,255,0.02) !important;
    border-bottom: 1px solid #263348 !important;
    font-weight: 600;
    color: #f1f5f9 !important;
  }
  .card-footer {
    background-color: rgba(0,0,0,0.15) !important;
    border-top: 1px solid #263348 !important;
    color: #94a3b8 !important;
    font-size: 0.85rem;
  }
  .preset-btn {
    width: 100%;
    margin-bottom: 6px;
    text-align: left;
    font-size: 0.84rem;
  }
")

# --- 3. Interface utilisateur ---
ui <- tagList(
  tags$head(tags$style(HTML(custom_css))),
  
  # Bandeau d'en-tête explicatif
  div(
    class = "hero-banner",
    div(class = "hero-badge", "Cours Data Visualization • Exercice GoldenViz"),
    h1(class = "hero-title", "Émissions mondiales de CO₂ : une même donnée, plusieurs interprétations"),
    p(
      class = "hero-subtitle",
      "Comment le choix des indicateurs (volume total vs par habitant), des filtres démographiques et des périodes transforme notre lecture des responsabilités climatiques — Source : Our World in Data (1750–2025)."
    )
  ),
  
  page_navbar(
    title = NULL,
    bg = "#131a24",
    theme = bs_theme(
      version = 5,
      bg = bg_main,
      fg = txt_main,
      primary = col_cyan,
      secondary = col_slate,
      base_font = font_google("Inter")
    ),
    
    # --- ONGLET 1 : Deux lectures divergentes ---
    nav_panel(
      title = tagList(icon("scale-unbalanced"), " 1. Deux lectures divergentes"),
      layout_sidebar(
        sidebar = sidebar(
          width = 320,
          div(
            class = "sidebar-section",
            div(class = "sidebar-section-title", icon("calendar"), " Période & Classement"),
            sliderInput(
              "year_div", "Année d'observation :",
              min = 1950, max = max(years_available), value = default_year, step = 1, sep = ""
            ),
            sliderInput(
              "top_n", "Nombre de pays affichés (Top N) :",
              min = 5, max = 15, value = 10, step = 1
            )
          ),
          div(
            class = "sidebar-section",
            div(class = "sidebar-section-title", icon("users"), " Filtre démographique (Lecture B)"),
            sliderInput(
              "pop_filter", "Population minimale (en millions) :",
              min = 0, max = 50, value = 0, step = 5
            ),
            p(
              style = "font-size: 0.82rem; color: #94a3b8; margin-bottom: 0;",
              "Astuce : passez de 0 M à 10 M d'habitants pour voir comment l'exclusion des petits pays bouleverse le classement par habitant."
            )
          )
        ),
        
        # KPI en haut
        layout_columns(
          col_widths = c(4, 4, 4),
          value_box(
            title = "1er émetteur (Volume total)",
            value = textOutput("kpi_top_total_name"),
            p(textOutput("kpi_top_total_val"), style = "margin:0; font-size:0.85rem;"),
            showcase = icon("industry"),
            theme = value_box_theme(bg = "#172538", fg = col_cyan)
          ),
          value_box(
            title = "1er émetteur (Par habitant)",
            value = textOutput("kpi_top_pc_name"),
            p(textOutput("kpi_top_pc_val"), style = "margin:0; font-size:0.85rem;"),
            showcase = icon("person"),
            theme = value_box_theme(bg = "#2b1924", fg = col_coral)
          ),
          value_box(
            title = "Contraste démographique",
            value = textOutput("kpi_ratio"),
            p("Écart d'échelle entre les deux lectures", style = "margin:0; font-size:0.85rem; color:#94a3b8;"),
            showcase = icon("arrows-left-right"),
            theme = value_box_theme(bg = "#1c2432", fg = col_amber)
          )
        ),
        
        # Deux graphiques côte à côte
        layout_columns(
          col_widths = c(6, 6),
          card(
            card_header(tagList(icon("chart-bar"), " Lecture A : Les poids lourds en volume total (Mt CO₂)")),
            plotOutput("plot_total_div", height = "410px"),
            card_footer("Met en avant la masse globale émise. Biais : pénalise mécaniquement les pays très peuplés.")
          ),
          card(
            card_header(tagList(icon("user-group"), " Lecture B : L'intensité par habitant (t CO₂ / hab.)")),
            plotOutput("plot_pc_div", height = "410px"),
            card_footer("Met en avant l'empreinte individuelle. Biais : fait ressortir de petits pays producteurs d'hydrocarbures.")
          )
        )
      )
    ),
    
    # --- ONGLET 2 : Version améliorée (GoldenViz) ---
    nav_panel(
      title = tagList(icon("check-double"), " 2. Version améliorée (GoldenViz)"),
      layout_sidebar(
        sidebar = sidebar(
          width = 320,
          div(
            class = "sidebar-section",
            div(class = "sidebar-section-title", icon("sliders"), " Réglages de comparaison"),
            sliderInput(
              "year_gv", "Année d'observation :",
              min = 1950, max = max(years_available), value = default_year, step = 1, sep = ""
            ),
            selectizeInput(
              "countries_gv", "Sélection des pays :",
              choices = sort(unique(co2_countries$country)),
              selected = default_compare,
              multiple = TRUE,
              options = list(plugins = list("remove_button"))
            )
          ),
          div(
            class = "sidebar-section",
            div(class = "sidebar-section-title", icon("wand-magic-sparkles"), " Groupes prédéfinis"),
            actionButton("preset_top", "Top émetteurs + France", class = "btn btn-outline-info btn-sm preset-btn"),
            actionButton("preset_g7", "Pays du G7", class = "btn btn-outline-info btn-sm preset-btn"),
            actionButton("preset_gulf", "Pays du Golfe vs Europe", class = "btn btn-outline-info btn-sm preset-btn")
          )
        ),
        card(
          card_header("Comparaison symétrique sans biais d'échelle (Application des règles GoldenViz)"),
          plotOutput("plot_goldenviz", height = "490px"),
          card_footer("Règles appliquées : base strictement à 0 (R17), barres horizontales triées (R18), palette accessible (R19), séparation des unités sans double axe (R20).")
        )
      )
    ),
    
    # --- ONGLET 3 : Évolution historique ---
    nav_panel(
      title = tagList(icon("chart-line"), " 3. Période & cumul historique"),
      layout_sidebar(
        sidebar = sidebar(
          width = 320,
          div(
            class = "sidebar-section",
            div(class = "sidebar-section-title", icon("clock-rotate-left"), " Fenêtre temporelle"),
            sliderInput(
              "year_range", "Période analysée :",
              min = 1850, max = max(years_available), value = c(1950, default_year), step = 5, sep = ""
            ),
            radioButtons(
              "metric_ts", "Indicateur affiché :",
              choices = c(
                "Émissions annuelles (Gt CO₂)" = "co2_gt",
                "Émissions par habitant (t / hab.)" = "co2_per_capita",
                "Émissions cumulées depuis 1750 (Gt CO₂)" = "cum_gt"
              ),
              selected = "co2_gt"
            )
          ),
          div(
            class = "sidebar-section",
            div(class = "sidebar-section-title", icon("globe"), " Pays suivis"),
            selectizeInput(
              "countries_ts", "Pays à tracer :",
              choices = sort(unique(co2_countries$country)),
              selected = c("China", "United States", "India", "Russia", "France"),
              multiple = TRUE,
              options = list(plugins = list("remove_button"))
            )
          )
        ),
        card(
          card_header("Comment le choix de la période modifie le récit historique"),
          plotOutput("plot_ts", height = "490px"),
          card_footer("En flux annuel récent, la Chine domine ; en stock cumulé depuis 1750, les États-Unis restent en tête.")
        )
      )
    ),
    
    # --- ONGLET 4 : Synthèse GoldenViz & Limites ---
    nav_panel(
      title = tagList(icon("book-open"), " 4. Règles GoldenViz & Limites"),
      layout_columns(
        col_widths = c(6, 6),
        card(
          card_header(tagList(icon("award"), " Les 5 règles GoldenViz mobilisées")),
          tags$ul(
            style = "line-height: 1.7;",
            tags$li(tags$strong("Règle 17 — Échelle appropriée : "),
                    "tous les axes quantitatifs des diagrammes en barres démarrent strictement à 0 pour préserver la proportionnalité visuelle."),
            tags$li(tags$strong("Règle 18 — Type de graphique adapté : "),
                    "barres horizontales triées pour comparer des entités discrètes (pays) et courbes continues pour les séries temporelles."),
            tags$li(tags$strong("Règle 19 — Qualité de la palette : "),
                    "utilisation de teintes distinctes à fort contraste sur fond sombre sans effet arc-en-ciel trompeur."),
            tags$li(tags$strong("Règle 20 — Pas de doubles axes : "),
                    "séparation en deux panneaux distincts (facettes) plutôt que de superposer des tonnes et des tonnes/habitant sur un même graphique."),
            tags$li(tags$strong("Règle 24 — Cohérence des encodages : "),
                    "chaque indicateur conserve sa couleur dédiée (cyan pour le volume total, corail pour le par habitant) et le même tri vertical.")
          )
        ),
        card(
          card_header(tagList(icon("triangle-exclamation"), " Limites & risques de mauvaise interprétation")),
          tags$ul(
            style = "line-height: 1.7;",
            tags$li(tags$strong("Émissions territoriales vs consommation : "),
                    "l'indicateur ", tags$code("co2"), " mesure les émissions produites sur le territoire national et ignore les émissions importées via les biens manufacturés."),
            tags$li(tags$strong("Périmètre hors usage des sols : "),
                    "la déforestation et le changement d'affectation des sols (LULUCF) ne sont pas inclus dans ", tags$code("co2"), "."),
            tags$li(tags$strong("Effet taille de population : "),
                    "sans filtre démographique, de petits pays exportateurs d'hydrocarbures (Qatar, Bahreïn) dominent par habitant tout en pesant moins de 0,3 % du total mondial."),
            tags$li(tags$strong("Myopie instantanée : "),
                    "analyser une seule année masque l'accumulation historique des gaz à effet de serre dans l'atmosphère depuis la révolution industrielle.")
          )
        )
      )
    )
  )
)

# --- 4. Logique serveur ---
server <- function(input, output, session) {
  
  # Boutons de sélection rapide (Onglet 2)
  observeEvent(input$preset_top, {
    updateSelectizeInput(session, "countries_gv", selected = c("China", "United States", "India", "Russia", "Japan", "Germany", "France"))
  })
  observeEvent(input$preset_g7, {
    updateSelectizeInput(session, "countries_gv", selected = c("United States", "Japan", "Germany", "Canada", "United Kingdom", "France", "Italy"))
  })
  observeEvent(input$preset_gulf, {
    updateSelectizeInput(session, "countries_gv", selected = c("Saudi Arabia", "United Arab Emirates", "Qatar", "Kuwait", "Germany", "France"))
  })
  
  # Données filtrées Onglet 1
  snap_div <- reactive({
    co2_countries %>%
      filter(year == input$year_div, !is.na(co2), !is.na(co2_per_capita))
  })
  
  top_total_row <- reactive({
    snap_div() %>% slice_max(co2, n = 1, with_ties = FALSE)
  })
  
  top_pc_row <- reactive({
    snap_div() %>%
      filter(is.na(population) | population >= input$pop_filter * 1e6) %>%
      slice_max(co2_per_capita, n = 1, with_ties = FALSE)
  })
  
  output$kpi_top_total_name <- renderText({ top_total_row()$country })
  output$kpi_top_total_val  <- renderText({
    r <- top_total_row()
    paste0(comma(round(r$co2, 0)), " Mt CO₂ (", round(r$co2_per_capita, 1), " t/hab.)")
  })
  
  output$kpi_top_pc_name <- renderText({ top_pc_row()$country })
  output$kpi_top_pc_val  <- renderText({
    r <- top_pc_row()
    paste0(round(r$co2_per_capita, 1), " t/hab. (", comma(round(r$co2, 0)), " Mt total)")
  })
  
  output$kpi_ratio <- renderText({
    rt <- top_total_row()
    rp <- top_pc_row()
    paste0("×", round(rt$co2 / rp$co2, 1), " en volume")
  })
  
  output$plot_total_div <- renderPlot({
    df <- snap_div() %>%
      slice_max(co2, n = input$top_n, with_ties = FALSE) %>%
      arrange(co2) %>%
      mutate(country = factor(country, levels = country))
    
    ggplot(df, aes(x = co2, y = country)) +
      geom_col(fill = col_cyan, width = 0.7) +
      geom_text(aes(label = paste0(comma(round(co2, 0)), " Mt")),
                hjust = -0.12, size = 3.6, color = txt_main, fontface = "bold") +
      scale_x_continuous(expand = expansion(mult = c(0, 0.24)), labels = comma, limits = c(0, NA)) +
      labs(x = "Émissions annuelles (Mt CO₂)", y = NULL) +
      theme_dark_viz()
  }, bg = bg_card)
  
  output$plot_pc_div <- renderPlot({
    df <- snap_div() %>%
      filter(is.na(population) | population >= input$pop_filter * 1e6) %>%
      slice_max(co2_per_capita, n = input$top_n, with_ties = FALSE) %>%
      arrange(co2_per_capita) %>%
      mutate(country = factor(country, levels = country))
    
    ggplot(df, aes(x = co2_per_capita, y = country)) +
      geom_col(fill = col_coral, width = 0.7) +
      geom_text(aes(label = paste0(round(co2_per_capita, 1), " t")),
                hjust = -0.12, size = 3.6, color = txt_main, fontface = "bold") +
      scale_x_continuous(expand = expansion(mult = c(0, 0.22)), labels = comma, limits = c(0, NA)) +
      labs(x = "Émissions par habitant (t CO₂ / hab.)", y = NULL) +
      theme_dark_viz()
  }, bg = bg_card)
  
  # Version améliorée GoldenViz (Onglet 2)
  output$plot_goldenviz <- renderPlot({
    req(length(input$countries_gv) >= 1)
    df <- co2_countries %>%
      filter(year == input$year_gv, country %in% input$countries_gv, !is.na(co2), !is.na(co2_per_capita)) %>%
      arrange(co2_gt) %>%
      mutate(country = factor(country, levels = country))
    
    df_long <- bind_rows(
      df %>% transmute(country, value = co2_gt, indicator = "Volume total (Gt CO₂ / an)", label = sprintf("%.2f Gt", co2_gt)),
      df %>% transmute(country, value = co2_per_capita, indicator = "Intensité par habitant (t CO₂ / hab.)", label = sprintf("%.1f t", co2_per_capita))
    ) %>%
      mutate(indicator = factor(indicator, levels = c("Volume total (Gt CO₂ / an)", "Intensité par habitant (t CO₂ / hab.)")))
    
    ggplot(df_long, aes(x = value, y = country, fill = indicator)) +
      geom_col(width = 0.68, show.legend = FALSE) +
      geom_text(aes(label = label), hjust = -0.12, size = 3.8, color = txt_main, fontface = "bold") +
      facet_wrap(~ indicator, scales = "free_x") +
      scale_fill_manual(values = c(col_cyan, col_coral)) +
      scale_x_continuous(expand = expansion(mult = c(0, 0.24)), limits = c(0, NA)) +
      labs(
        title = paste0("Comparaison symétrique des émissions de CO₂ en ", input$year_gv),
        subtitle = "Même liste de pays, même ordre vertical (trié par volume total) et base strictement à 0",
        x = NULL, y = NULL
      ) +
      theme_dark_viz()
  }, bg = bg_card)
  
  # Série temporelle (Onglet 3)
  output$plot_ts <- renderPlot({
    req(length(input$countries_ts) >= 1)
    metric <- input$metric_ts
    y_label <- switch(
      metric,
      "co2_gt" = "Émissions annuelles (Gt CO₂)",
      "co2_per_capita" = "Émissions par habitant (t / hab.)",
      "cum_gt" = "Émissions cumulées depuis 1750 (Gt CO₂)"
    )
    
    df <- co2_countries %>%
      filter(
        country %in% input$countries_ts,
        year >= input$year_range[1],
        year <= input$year_range[2],
        !is.na(.data[[metric]])
      )
    
    ggplot(df, aes(x = year, y = .data[[metric]], color = country)) +
      geom_line(linewidth = 1.25) +
      scale_x_continuous(breaks = pretty_breaks(n = 8)) +
      scale_y_continuous(labels = comma, limits = c(0, NA)) +
      scale_color_manual(values = c("#38bdf8", "#fb7185", "#fbbf24", "#34d399", "#a78bfa", "#f97316", "#2dd4bf")) +
      labs(
        title = paste0("Trajectoire historique : ", y_label),
        subtitle = paste0("Période observée : ", input$year_range[1], " – ", input$year_range[2]),
        x = "Année", y = y_label, color = "Pays"
      ) +
      theme_dark_viz() +
      theme(
        legend.position = "bottom",
        panel.grid.major.y = element_line(color = grid_col, linewidth = 0.4),
        panel.grid.major.x = element_blank()
      )
  }, bg = bg_card)
}

shinyApp(ui, server)