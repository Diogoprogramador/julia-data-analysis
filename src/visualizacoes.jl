#!/usr/bin/env julia
# =============================================================================
# Módulo de Visualizações ASCII Avançadas
# Gráficos profissionais em terminal sem dependências externas
# =============================================================================

using Printf
using Statistics

# =============================================================================
# Histograma Avançado
# =============================================================================

"""
Cria um histograma ASCII com cores e formatação profissional.
"""
function histograma_avancado(dados::Vector{<:Number}, titulo::String;
                             bins::Int=20, largura::Int=50, mostrar_stats::Bool=true)
    println()
    println("  ┌─────────────────────────────────────────────────────────────┐")
    @printf("  │  📊 %-55s│\n", titulo)
    println("  ├─────────────────────────────────────────────────────────────┤")
    
    min_val = minimum(dados)
    max_val = maximum(dados)
    bin_width = (max_val - min_val) / bins
    
    # Contar frequências
    contagens = zeros(Int, bins)
    for v in dados
        idx = min(max(1, ceil(Int, (v - min_val) / bin_width)), bins)
        contagens[idx] += 1
    end
    
    max_count = maximum(contagens)
    
    # Desenhar barras
    for i in 1:bins
        inicio = min_val + (i - 1) * bin_width
        fim = min_val + i * bin_width
        bar_len = round(Int, contagens[i] / max_count * largura)
        
        # Usar diferentes caracteres para efeito de gradiente
        bar = ""
        for j in 1:bar_len
            if j <= bar_len * 0.3
                bar *= "░"
            elseif j <= bar_len * 0.7
                bar *= "▓"
            else
                bar *= "█"
            end
        end
        
        @printf("  │ %7.1f-%7.1f │%-50s│%4d │\n", inicio, fim, bar, contagens[i])
    end
    
    println("  ├─────────────────────────────────────────────────────────────┤")
    
    if mostrar_stats
        @printf("  │  μ = %.2f  σ = %.2f  Med = %.2f  N = %d\n",
                mean(dados), std(dados), median(dados), length(dados))
    end
    
    println("  └─────────────────────────────────────────────────────────────┘")
end

# =============================================================================
# Box Plot ASCII
# =============================================================================

"""
Cria um box plot ASCII profissional.
"""
function boxplot_ascii(dados::Vector{<:Number}, titulo::String; largura::Int=60)
    println()
    println("  ┌─────────────────────────────────────────────────────────────┐")
    @printf("  │  📦 Box Plot: %-45s│\n", titulo)
    println("  ├─────────────────────────────────────────────────────────────┤")
    
    min_val = minimum(dados)
    max_val = maximum(dados)
    q1 = quantile(dados, 0.25)
    med = median(dados)
    q3 = quantile(dados, 0.75)
    iqr = q3 - q1
    
    # Limites dos whiskers
    whisker_low = max(min_val, q1 - 1.5 * iqr)
    whisker_high = min(max_val, q3 + 1.5 * iqr)
    
    # Outliers
    outliers_low = filter(x -> x < whisker_low, dados)
    outliers_high = filter(x -> x > whisker_high, dados)
    
    # Normalizar posições para a largura
    normalizar(v) = round(Int, (v - min_val) / (max_val - min_val) * (largura - 1)) + 1
    
    pos_wl = normalizar(whisker_low)
    pos_q1 = normalizar(q1)
    pos_med = normalizar(med)
    pos_q3 = normalizar(q3)
    pos_wh = normalizar(whisker_high)
    
    # Desenhar box plot
    linha1 = fill(' ', largura)
    linha2 = fill(' ', largura)
    linha3 = fill(' ', largura)
    
    # Whiskers
    for i in pos_wl:pos_q1
        linha2[i] = '─'
    end
    for i in pos_q3:pos_wh
        linha2[i] = '─'
    end
    
    # Box
    for i in pos_q1:pos_q3
        linha1[i] = '─'
        linha3[i] = '─'
        linha2[i] = ' '
    end
    linha1[pos_q1] = '┌'
    linha1[pos_q3] = '┐'
    linha3[pos_q1] = '└'
    linha3[pos_q3] = '┘'
    
    for i in pos_q1:pos_q3
        if i == pos_q1 || i == pos_q3
            linha2[i] = '│'
        end
    end
    
    # Mediana
    linha1[pos_med] = '┬'
    linha2[pos_med] = '│'
    linha3[pos_med] = '┴'
    
    # Whisker ends
    linha2[pos_wl] = '├'
    linha2[pos_wh] = '┤'
    
    # Outliers
    for o in outliers_low
        pos = normalizar(o)
        if 1 <= pos <= largura
            linha2[pos] = '●'
        end
    end
    for o in outliers_high
        pos = normalizar(o)
        if 1 <= pos <= largura
            linha2[pos] = '●'
        end
    end
    
    println("  │  ", join(linha1), "  │")
    println("  │  ", join(linha2), "  │")
    println("  │  ", join(linha3), "  │")
    
    # Escala
    println("  │  ", "├", "─" ^ (largura - 2), "┤", "  │")
    @printf("  │  %-30s%30s  │\n", @sprintf("%.1f", min_val), @sprintf("%.1f", max_val))
    
    println("  ├─────────────────────────────────────────────────────────────┤")
    @printf("  │  Min=%.1f  Q1=%.1f  Med=%.1f  Q3=%.1f  Max=%.1f\n",
            min_val, q1, med, q3, max_val)
    @printf("  │  IQR=%.1f  Outliers: %d inferior(es), %d superior(es)\n",
            iqr, length(outliers_low), length(outliers_high))
    println("  └─────────────────────────────────────────────────────────────┘")
end

# =============================================================================
# Heatmap ASCII
# =============================================================================

"""
Cria um heatmap ASCII para matrizes de correlação ou dados bidimensionais.
"""
function heatmap_ascii(matriz::Matrix{Float64}, rotulos_x::Vector{String},
                       rotulos_y::Vector{String}, titulo::String)
    println()
    println("  ┌─────────────────────────────────────────────────────────────┐")
    @printf("  │  🗺️  Heatmap: %-44s│\n", titulo)
    println("  ├─────────────────────────────────────────────────────────────┤")
    
    # Caracteres de intensidade
    intensidade = ['░', '▒', '▓', '█']
    
    ny, nx = size(matriz)
    min_val = minimum(matriz)
    max_val = maximum(matriz)
    
    # Cabeçalho
    header = "  │  " * " " ^ 12
    for label in rotulos_x
        header *= @sprintf("%8s", label[1:min(8, length(label))])
    end
    println(header, "  │")
    println("  │  ", "─" ^ (12 + nx * 8), "  │")
    
    for i in 1:ny
        linha = @sprintf("  │  %-10s│", rotulos_y[i][1:min(10, length(rotulos_y[i]))])
        for j in 1:nx
            # Normalizar valor para 0-1
            norm_val = (matriz[i, j] - min_val) / (max_val - min_val + 1e-10)
            idx = min(4, max(1, ceil(Int, norm_val * 4)))
            char = intensidade[idx]
            
            # Mostrar valor com indicador visual
            linha *= @sprintf(" %5.2f%c", matriz[i, j], char)
        end
        linha *= "  │"
        println(linha)
    end
    
    println("  ├─────────────────────────────────────────────────────────────┤")
    println("  │  Legenda: ░ baixo  ▒ médio-baixo  ▓ médio-alto  █ alto     │")
    println("  └─────────────────────────────────────────────────────────────┘")
end

# =============================================================================
# Gráfico de Linhas (Série Temporal)
# =============================================================================

"""
Cria um gráfico de linhas ASCII para séries temporais.
"""
function grafico_linhas(valores::Vector{<:Number}, rotulos::Vector{String},
                        titulo::String; altura::Int=15, largura::Int=60)
    println()
    println("  ┌─────────────────────────────────────────────────────────────┐")
    @printf("  │  📈 %-55s│\n", titulo)
    println("  ├─────────────────────────────────────────────────────────────┤")
    
    n = length(valores)
    min_val = minimum(valores)
    max_val = maximum(valores)
    range_val = max_val - min_val
    
    # Criar grid
    grid = fill(' ', altura, largura)
    
    # Plotar pontos
    for i in 1:n
        x = round(Int, (i - 1) / (n - 1) * (largura - 1)) + 1
        y = altura - round(Int, (valores[i] - min_val) / range_val * (altura - 1))
        y = clamp(y, 1, altura)
        x = clamp(x, 1, largura)
        grid[y, x] = '●'
    end
    
    # Conectar pontos com linhas
    for i in 1:(n-1)
        x1 = round(Int, (i - 1) / (n - 1) * (largura - 1)) + 1
        x2 = round(Int, i / (n - 1) * (largura - 1)) + 1
        y1 = altura - round(Int, (valores[i] - min_val) / range_val * (altura - 1))
        y2 = altura - round(Int, (valores[i+1] - min_val) / range_val * (altura - 1))
        
        y1 = clamp(y1, 1, altura)
        y2 = clamp(y2, 1, altura)
        x1 = clamp(x1, 1, largura)
        x2 = clamp(x2, 1, largura)
        
        # Interpolar entre pontos
        steps = max(abs(x2 - x1), 1)
        for s in 0:steps
            t = s / steps
            xi = round(Int, x1 + t * (x2 - x1))
            yi = round(Int, y1 + t * (y2 - y1))
            xi = clamp(xi, 1, largura)
            yi = clamp(yi, 1, altura)
            if grid[yi, xi] == ' '
                if yi < y1 && yi < y2
                    grid[yi, xi] = '╱'
                elseif yi > y1 && yi > y2
                    grid[yi, xi] = '╲'
                else
                    grid[yi, xi] = '─'
                end
            end
        end
    end
    
    # Imprimir grid com eixo Y
    for i in 1:altura
        valor_y = max_val - (i - 1) / (altura - 1) * range_val
        if i == 1 || i == altura || i == div(altura, 2) + 1
            @printf("  │ %8.0f │", valor_y)
        else
            print("  │          │")
        end
        println(join(grid[i, :]), " │")
    end
    
    # Eixo X
    println("  │          └", "─" ^ largura, "─┤")
    
    # Rótulos X (apenas alguns)
    if length(rotulos) >= 2
        @printf("  │           %-20s%40s │\n", rotulos[1], rotulos[end])
    end
    
    println("  └─────────────────────────────────────────────────────────────┘")
end

# =============================================================================
# Dashboard Compacto
# =============================================================================

"""
Cria um dashboard compacto com KPIs principais.
"""
function dashboard_kpis(metricas::Dict{String, Any})
    println()
    println("  ╔══════════════════════════════════════════════════════════════╗")
    println("  ║              📊 DASHBOARD DE INDICADORES                    ║")
    println("  ╠══════════════════════════════════════════════════════════════╣")
    println("  ║                                                             ║")
    
    # KPIs em formato de cards
    kpis = collect(metricas)
    n_kpis = length(kpis)
    
    for (i, (nome, valor)) in enumerate(kpis)
        if valor isa Number
            if abs(valor) >= 1000000
                valor_fmt = @sprintf("R\$ %.1fM", valor / 1000000)
            elseif abs(valor) >= 1000
                valor_fmt = @sprintf("R\$ %.1fK", valor / 1000)
            elseif valor isa Float64
                valor_fmt = @sprintf("%.2f", valor)
            else
                valor_fmt = string(valor)
            end
        else
            valor_fmt = string(valor)
        end
        
        @printf("  ║   ┌──────────────────────────────────────────────────┐    ║\n")
        @printf("  ║   │  %-20s  │  %20s   │    ║\n", nome, valor_fmt)
        @printf("  ║   └──────────────────────────────────────────────────┘    ║\n")
    end
    
    println("  ║                                                             ║")
    println("  ╚══════════════════════════════════════════════════════════════╝")
end

# =============================================================================
# Exportar funções
# =============================================================================

println("✅ Módulo de Visualizações carregado com sucesso!")
println("   Funções disponíveis:")
println("   • histograma_avancado(dados, titulo)")
println("   • boxplot_ascii(dados, titulo)")
println("   • heatmap_ascii(matriz, rotulos_x, rotulos_y, titulo)")
println("   • grafico_linhas(valores, rotulos, titulo)")
println("   • dashboard_kpis(metricas)")
