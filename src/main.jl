#!/usr/bin/env julia
# =============================================================================
# Script Principal - Executa toda a análise de dados
# =============================================================================

println("═" ^ 70)
println("  🚀 Iniciando Análise de Dados Avançada em Julia")
println("  📅 $(Dates.format(now(), "dd/mm/yyyy HH:MM:SS"))")
println("═" ^ 70)
println()

# Carregar módulos
println("📦 Carregando módulos...")

# Definir o diretório do projeto
project_dir = dirname(dirname(@__FILE__))
src_dir = joinpath(project_dir, "src")

include(joinpath(src_dir, "visualizacoes.jl"))
include(joinpath(src_dir, "analise_avancada.jl"))

println()
println("═" ^ 70)
println("  ✅ Execução finalizada!")
println("═" ^ 70)
