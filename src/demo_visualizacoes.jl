#!/usr/bin/env julia
# =============================================================================
# Demo: Visualizações Avançadas em ASCII
# Demonstra todas as capacidades de visualização do módulo
# =============================================================================

using Random
using Statistics
using Printf
using Dates

# Carregar módulo de visualizações
project_dir = dirname(dirname(@__FILE__))
include(joinpath(project_dir, "src", "visualizacoes.jl"))

println()
println("╔══════════════════════════════════════════════════════════════╗")
println("║     🎨 DEMONSTRAÇÃO DE VISUALIZAÇÕES ASCII AVANÇADAS        ║")
println("╚══════════════════════════════════════════════════════════════╝")

Random.seed!(42)

# 1. Histograma com dados de salários
println("\n" * "━" ^ 60)
println("  DEMO 1: Histograma de Salários")
println("━" ^ 60)
salarios = randn(500) .* 3000 .+ 8000
salarios = max.(salarios, 2000)
histograma_avancado(salarios, "Distribuição de Salários (R\$)", bins=15)

# 2. Box Plot de satisfação por categoria
println("\n" * "━" ^ 60)
println("  DEMO 2: Box Plot de Scores de Crédito")
println("━" ^ 60)
scores = randn(1000) .* 120 .+ 650
scores = clamp.(scores, 300, 850)
boxplot_ascii(scores, "Score de Crédito")

# 3. Heatmap de correlação
println("\n" * "━" ^ 60)
println("  DEMO 3: Heatmap de Correlação")
println("━" ^ 60)
correlacao = [
    1.0  0.85  0.32  -0.15  0.45;
    0.85  1.0  0.28  -0.22  0.52;
    0.32  0.28  1.0   0.67  0.11;
    -0.15 -0.22  0.67  1.0  -0.08;
    0.45  0.52  0.11  -0.08  1.0
]
vars = ["Receita", "Lucro", "Qtd", "Entrega", "Satisf."]
heatmap_ascii(correlacao, vars, vars, "Correlação entre Variáveis")

# 4. Gráfico de Linhas (Série Temporal)
println("\n" * "━" ^ 60)
println("  DEMO 4: Série Temporal de Vendas Mensais")
println("━" ^ 60)
meses_labels = ["Jan", "Fev", "Mar", "Abr", "Mai", "Jun",
                "Jul", "Ago", "Set", "Out", "Nov", "Dez"]
vendas_mensais = [45000, 38000, 52000, 48000, 55000, 62000,
                  58000, 61000, 67000, 72000, 85000, 95000]
grafico_linhas(Float64.(vendas_mensais), meses_labels,
               "Evolução de Vendas Mensais 2023 (R\$)")

# 5. Dashboard de KPIs
println("\n" * "━" ^ 60)
println("  DEMO 5: Dashboard de KPIs")
println("━" ^ 60)
metricas = Dict{String, Any}(
    "Receita Total" => 2850000.0,
    "Lucro Líquido" => 712500.0,
    "Ticket Médio" => 1425.0,
    "Satisfação" => 7.8,
    "NPS Score" => 62,
    "Taxa Retenção" => "87.5%"
)
dashboard_kpis(metricas)

println("\n" * "━" ^ 60)
println("  ✅ Demonstração concluída!")
println("━" ^ 60)
