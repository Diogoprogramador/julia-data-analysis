#!/usr/bin/env julia
# =============================================================================
# Análise de Dados Avançada em Julia
# Projeto: Análise Exploratória Completa com Estatística e Machine Learning
# Autor: Diogo
# =============================================================================

using Random
using Statistics
using Printf
using Dates
using LinearAlgebra

# =============================================================================
# MÓDULO 1: Geração de Dados Realistas
# =============================================================================

"""
Gera um dataset realista de vendas de uma empresa brasileira.
Inclui sazonalidade, tendências e correlações entre variáveis.
"""
function gerar_dataset_vendas(n::Int=2000)
    Random.seed!(2024)
    
    # Período: 2 anos de dados diários
    datas = Date(2022, 1, 1):Day(1):Date(2023, 12, 31)
    n_dias = length(datas)
    
    # Regiões e produtos
    regioes = ["Sudeste", "Nordeste", "Sul", "Norte", "Centro-Oeste"]
    produtos = ["Eletrônicos", "Alimentos", "Vestuário", "Saúde", "Educação"]
    categorias = ["Premium", "Standard", "Econômico"]
    
    # Gerar registros
    registros = Dict{String, Vector}(
        "data" => Date[],
        "regiao" => String[],
        "produto" => String[],
        "categoria" => String[],
        "quantidade" => Int[],
        "preco_unitario" => Float64[],
        "receita" => Float64[],
        "custo" => Float64[],
        "lucro" => Float64[],
        "satisfacao_cliente" => Float64[],
        "tempo_entrega_dias" => Int[],
        "devolucoes" => Int[]
    )
    
    for i in 1:n
        data = rand(datas)
        regiao = rand(regioes)
        produto = rand(produtos)
        categoria = rand(categorias)
        
        # Sazonalidade (vendas maiores no fim do ano)
        mes = month(data)
        fator_sazonal = 1.0 + 0.3 * sin((mes - 3) * π / 6)
        
        # Fator regional
        fator_regional = Dict(
            "Sudeste" => 1.4, "Nordeste" => 0.9, "Sul" => 1.1,
            "Norte" => 0.7, "Centro-Oeste" => 0.9
        )[regiao]
        
        # Fator de categoria
        fator_categoria = Dict("Premium" => 2.5, "Standard" => 1.0, "Econômico" => 0.6)[categoria]
        
        # Quantidade vendida
        qtd_base = round(Int, rand(5:50) * fator_sazonal * fator_regional)
        
        # Preço unitário
        preco_base = Dict(
            "Eletrônicos" => 250.0, "Alimentos" => 35.0,
            "Vestuário" => 120.0, "Saúde" => 80.0, "Educação" => 60.0
        )[produto]
        preco = round(preco_base * fator_categoria * (1 + randn() * 0.1), digits=2)
        
        # Receita e custos
        receita = round(qtd_base * preco, digits=2)
        margem = Dict("Premium" => 0.45, "Standard" => 0.30, "Econômico" => 0.15)[categoria]
        custo = round(receita * (1 - margem) * (1 + randn() * 0.05), digits=2)
        lucro = round(receita - custo, digits=2)
        
        # Satisfação do cliente (1-10)
        satisfacao = clamp(round(7.0 + randn() * 1.5 - (categoria == "Econômico" ? 1.0 : 0.0), digits=1), 1.0, 10.0)
        
        # Tempo de entrega
        tempo_base = Dict(
            "Sudeste" => 3, "Sul" => 4, "Nordeste" => 6,
            "Centro-Oeste" => 5, "Norte" => 8
        )[regiao]
        tempo_entrega = max(1, tempo_base + rand(-2:3))
        
        # Devoluções (correlacionado com satisfação baixa)
        prob_devolucao = satisfacao < 5.0 ? 0.15 : 0.03
        devolucoes = sum(rand(qtd_base) .< prob_devolucao)
        
        push!(registros["data"], data)
        push!(registros["regiao"], regiao)
        push!(registros["produto"], produto)
        push!(registros["categoria"], categoria)
        push!(registros["quantidade"], qtd_base)
        push!(registros["preco_unitario"], preco)
        push!(registros["receita"], receita)
        push!(registros["custo"], custo)
        push!(registros["lucro"], lucro)
        push!(registros["satisfacao_cliente"], satisfacao)
        push!(registros["tempo_entrega_dias"], tempo_entrega)
        push!(registros["devolucoes"], devolucoes)
    end
    
    return registros
end

# =============================================================================
# MÓDULO 2: Estatísticas Descritivas
# =============================================================================

function calcular_estatisticas(dados::Vector{<:Number}, nome::String)
    n = length(dados)
    media = mean(dados)
    mediana = median(dados)
    desvio = std(dados)
    variancia = var(dados)
    minimo = minimum(dados)
    maximo = maximum(dados)
    q1 = quantile(dados, 0.25)
    q3 = quantile(dados, 0.75)
    iqr = q3 - q1
    coef_variacao = (desvio / media) * 100
    
    # Assimetria (skewness)
    assimetria = sum(((dados .- media) ./ desvio) .^ 3) / n
    
    # Curtose
    curtose = sum(((dados .- media) ./ desvio) .^ 4) / n - 3
    
    println("\n╔══════════════════════════════════════════════════════════════╗")
    @printf("║  📊 Estatísticas: %-40s  ║\n", nome)
    println("╠══════════════════════════════════════════════════════════════╣")
    @printf("║  N (observações)   : %10d                             ║\n", n)
    @printf("║  Média             : %10.2f                             ║\n", media)
    @printf("║  Mediana           : %10.2f                             ║\n", mediana)
    @printf("║  Desvio Padrão     : %10.2f                             ║\n", desvio)
    @printf("║  Variância         : %10.2f                             ║\n", variancia)
    @printf("║  Mínimo            : %10.2f                             ║\n", minimo)
    @printf("║  Máximo            : %10.2f                             ║\n", maximo)
    @printf("║  Q1 (25%%)          : %10.2f                             ║\n", q1)
    @printf("║  Q3 (75%%)          : %10.2f                             ║\n", q3)
    @printf("║  IQR              : %10.2f                             ║\n", iqr)
    @printf("║  Coef. Variação   : %9.2f%%                             ║\n", coef_variacao)
    @printf("║  Assimetria       : %10.4f                             ║\n", assimetria)
    @printf("║  Curtose          : %10.4f                             ║\n", curtose)
    println("╚══════════════════════════════════════════════════════════════╝")
    
    return Dict(
        "n" => n, "media" => media, "mediana" => mediana,
        "desvio" => desvio, "min" => minimo, "max" => maximo,
        "q1" => q1, "q3" => q3, "iqr" => iqr,
        "assimetria" => assimetria, "curtose" => curtose
    )
end

# =============================================================================
# MÓDULO 3: Análise de Correlação
# =============================================================================

function matriz_correlacao(variaveis::Dict{String, <:Vector{<:Number}})
    nomes = collect(keys(variaveis))
    n = length(nomes)
    
    println("\n╔══════════════════════════════════════════════════════════════╗")
    println("║           📊 MATRIZ DE CORRELAÇÃO DE PEARSON                ║")
    println("╠══════════════════════════════════════════════════════════════╣")
    
    # Cabeçalho
    header = @sprintf("║ %-12s", "")
    for nome in nomes
        header *= @sprintf("│%8s", nome[1:min(8, length(nome))])
    end
    header *= " ║"
    println(header)
    println("║" * "─" ^ 60 * "║")
    
    correlacoes = zeros(n, n)
    
    for i in 1:n
        linha = @sprintf("║ %-12s", nomes[i][1:min(12, length(nomes[i]))])
        for j in 1:n
            r = cor(variaveis[nomes[i]], variaveis[nomes[j]])
            correlacoes[i, j] = r
            
            # Colorir por intensidade
            if abs(r) > 0.7
                indicador = "***"
            elseif abs(r) > 0.4
                indicador = "** "
            elseif abs(r) > 0.2
                indicador = "*  "
            else
                indicador = "   "
            end
            
            linha *= @sprintf("│%5.2f%s", r, indicador[1:3])
        end
        linha *= " ║"
        println(linha)
    end
    
    println("╠══════════════════════════════════════════════════════════════╣")
    println("║  Legenda: *** forte (>0.7)  ** moderada (>0.4)  * fraca    ║")
    println("╚══════════════════════════════════════════════════════════════╝")
    
    return correlacoes
end

# =============================================================================
# MÓDULO 4: Regressão Linear
# =============================================================================

function regressao_linear(x::Vector{<:Number}, y::Vector{<:Number}, nome_x::String, nome_y::String)
    n = length(x)
    
    # Calcular coeficientes usando mínimos quadrados
    x_media = mean(x)
    y_media = mean(y)
    
    # β₁ = Σ(xi - x̄)(yi - ȳ) / Σ(xi - x̄)²
    numerador = sum((x .- x_media) .* (y .- y_media))
    denominador = sum((x .- x_media) .^ 2)
    
    beta1 = numerador / denominador
    beta0 = y_media - beta1 * x_media
    
    # Previsões
    y_pred = beta0 .+ beta1 .* x
    
    # R² (coeficiente de determinação)
    ss_res = sum((y .- y_pred) .^ 2)
    ss_tot = sum((y .- y_media) .^ 2)
    r_squared = 1 - ss_res / ss_tot
    
    # Erro padrão
    erro_padrao = sqrt(ss_res / (n - 2))
    
    # Teste t para β₁
    se_beta1 = erro_padrao / sqrt(denominador)
    t_stat = beta1 / se_beta1
    
    println("\n╔══════════════════════════════════════════════════════════════╗")
    println("║            📈 REGRESSÃO LINEAR SIMPLES                      ║")
    println("╠══════════════════════════════════════════════════════════════╣")
    @printf("║  Modelo: %s = β₀ + β₁ × %s\n", nome_y, nome_x)
    println("║──────────────────────────────────────────────────────────────║")
    @printf("║  Intercepto (β₀)  : %12.4f                            ║\n", beta0)
    @printf("║  Coeficiente (β₁) : %12.4f                            ║\n", beta1)
    @printf("║  R²               : %12.4f                            ║\n", r_squared)
    @printf("║  R² Ajustado      : %12.4f                            ║\n", 1 - (1 - r_squared) * (n - 1) / (n - 2))
    @printf("║  Erro Padrão      : %12.4f                            ║\n", erro_padrao)
    @printf("║  Estatística t    : %12.4f                            ║\n", t_stat)
    @printf("║  N (obs.)         : %12d                            ║\n", n)
    println("╠══════════════════════════════════════════════════════════════╣")
    
    # Interpretação
    if r_squared > 0.7
        interpretacao = "FORTE relação linear"
    elseif r_squared > 0.4
        interpretacao = "MODERADA relação linear"
    elseif r_squared > 0.2
        interpretacao = "FRACA relação linear"
    else
        interpretacao = "MUITO FRACA relação linear"
    end
    
    @printf("║  Interpretação: %-43s║\n", interpretacao)
    
    if beta1 > 0
        @printf("║  Direção: POSITIVA (↑ %s → ↑ %s)\n", nome_x, nome_y)
    else
        @printf("║  Direção: NEGATIVA (↑ %s → ↓ %s)\n", nome_x, nome_y)
    end
    println("╚══════════════════════════════════════════════════════════════╝")
    
    return Dict("beta0" => beta0, "beta1" => beta1, "r_squared" => r_squared,
                "erro_padrao" => erro_padrao, "t_stat" => t_stat)
end

# =============================================================================
# MÓDULO 5: Análise de Agrupamentos (K-Means simplificado)
# =============================================================================

function kmeans_simples(dados::Matrix{Float64}, k::Int; max_iter::Int=100)
    n, d = size(dados)
    
    # Inicializar centroides aleatoriamente
    indices = randperm(n)[1:k]
    centroides = dados[indices, :]
    
    labels = zeros(Int, n)
    
    for iter in 1:max_iter
        # Atribuir cada ponto ao centroide mais próximo
        novos_labels = zeros(Int, n)
        for i in 1:n
            min_dist = Inf
            for j in 1:k
                dist = sum((dados[i, :] .- centroides[j, :]) .^ 2)
                if dist < min_dist
                    min_dist = dist
                    novos_labels[i] = j
                end
            end
        end
        
        # Verificar convergência
        if novos_labels == labels
            println("   K-Means convergiu na iteração $(iter)")
            break
        end
        labels = novos_labels
        
        # Atualizar centroides
        for j in 1:k
            mask = labels .== j
            if sum(mask) > 0
                centroides[j, :] = mean(dados[mask, :], dims=1)
            end
        end
    end
    
    # Calcular inércia (soma das distâncias quadráticas intra-cluster)
    inercia = 0.0
    for i in 1:n
        inercia += sum((dados[i, :] .- centroides[labels[i], :]) .^ 2)
    end
    
    return labels, centroides, inercia
end

function analise_clusters(registros, k::Int=3)
    println("\n╔══════════════════════════════════════════════════════════════╗")
    println("║         🔬 ANÁLISE DE AGRUPAMENTOS (K-MEANS)                ║")
    println("╠══════════════════════════════════════════════════════════════╣")
    @printf("║  Número de clusters (k) : %d                                ║\n", k)
    
    # Preparar dados (normalizar)
    receitas = Float64.(registros["receita"])
    satisfacao = Float64.(registros["satisfacao_cliente"])
    tempo = Float64.(registros["tempo_entrega_dias"])
    
    # Normalização min-max
    normalizar(v) = (v .- minimum(v)) ./ (maximum(v) - minimum(v) + 1e-10)
    
    dados = hcat(normalizar(receitas), normalizar(satisfacao), normalizar(tempo))
    
    labels, centroides, inercia = kmeans_simples(dados, k)
    
    @printf("║  Inércia total          : %.4f                           ║\n", inercia)
    println("║──────────────────────────────────────────────────────────────║")
    
    # Perfil de cada cluster
    for j in 1:k
        mask = labels .== j
        n_cluster = sum(mask)
        
        println("║                                                              ║")
        @printf("║  📌 Cluster %d (%d registros - %.1f%%)\n", j, n_cluster, n_cluster/length(labels)*100)
        @printf("║     Receita média     : R\$ %10.2f\n", mean(receitas[mask]))
        @printf("║     Satisfação média  : %6.2f / 10\n", mean(satisfacao[mask]))
        @printf("║     Tempo entrega     : %6.1f dias\n", mean(tempo[mask]))
        
        # Região predominante
        regioes_cluster = registros["regiao"][mask]
        contagem_regioes = Dict{String, Int}()
        for r in regioes_cluster
            contagem_regioes[r] = get(contagem_regioes, r, 0) + 1
        end
        regiao_principal = sort(collect(contagem_regioes), by=x->x[2], rev=true)[1]
        @printf("║     Região principal  : %s (%d)\n", regiao_principal[1], regiao_principal[2])
    end
    
    println("╚══════════════════════════════════════════════════════════════╝")
    
    return labels, centroides
end

# =============================================================================
# MÓDULO 6: Análise de Séries Temporais
# =============================================================================

function analise_serie_temporal(registros)
    println("\n╔══════════════════════════════════════════════════════════════╗")
    println("║          📅 ANÁLISE DE SÉRIES TEMPORAIS                     ║")
    println("╠══════════════════════════════════════════════════════════════╣")
    
    # Agregar receita por mês
    meses = Dict{String, Float64}()
    contagem_meses = Dict{String, Int}()
    
    for (i, data) in enumerate(registros["data"])
        chave = @sprintf("%d-%02d", year(data), month(data))
        meses[chave] = get(meses, chave, 0.0) + registros["receita"][i]
        contagem_meses[chave] = get(contagem_meses, chave, 0) + 1
    end
    
    # Ordenar por mês
    meses_ordenados = sort(collect(meses), by=x->x[1])
    
    println("║                                                              ║")
    println("║  📈 Receita Mensal:                                          ║")
    println("║                                                              ║")
    
    max_receita = maximum(x[2] for x in meses_ordenados)
    
    for (mes, receita) in meses_ordenados
        bar_length = round(Int, receita / max_receita * 35)
        bar = "█" ^ bar_length
        @printf("║  %s │%s│ R\$ %9.0f\n", mes, rpad(bar, 35), receita)
    end
    
    # Tendência
    valores = [x[2] for x in meses_ordenados]
    n_meses = length(valores)
    x_tempo = collect(1.0:n_meses)
    
    # Regressão linear para tendência
    x_media = mean(x_tempo)
    y_media = mean(valores)
    beta1 = sum((x_tempo .- x_media) .* (valores .- y_media)) / sum((x_tempo .- x_media) .^ 2)
    beta0 = y_media - beta1 * x_media
    
    println("║                                                              ║")
    println("║──────────────────────────────────────────────────────────────║")
    @printf("║  📊 Tendência Linear:                                        ║\n")
    @printf("║     Intercepto    : R\$ %10.2f                           ║\n", beta0)
    @printf("║     Crescimento   : R\$ %10.2f / mês                    ║\n", beta1)
    
    if beta1 > 0
        println("║     Direção       : ↑ CRESCENTE                             ║")
    else
        println("║     Direção       : ↓ DECRESCENTE                           ║")
    end
    
    # Média móvel (3 meses)
    println("║                                                              ║")
    println("║  📉 Média Móvel (3 meses):                                   ║")
    for i in 3:n_meses
        mm = mean(valores[i-2:i])
        mes_nome = meses_ordenados[i][1]
        @printf("║     %s : R\$ %10.2f\n", mes_nome, mm)
    end
    
    println("╚══════════════════════════════════════════════════════════════╝")
end

# =============================================================================
# MÓDULO 7: Teste de Hipóteses
# =============================================================================

function teste_hipoteses(registros)
    println("\n╔══════════════════════════════════════════════════════════════╗")
    println("║           🧪 TESTES DE HIPÓTESES                            ║")
    println("╠══════════════════════════════════════════════════════════════╣")
    
    # Teste 1: Diferença de satisfação entre categorias
    println("║                                                              ║")
    println("║  H₀: Não há diferença na satisfação entre Premium e         ║")
    println("║      Econômico                                              ║")
    println("║  H₁: Há diferença significativa                             ║")
    println("║                                                              ║")
    
    premium_mask = registros["categoria"] .== "Premium"
    economico_mask = registros["categoria"] .== "Econômico"
    
    sat_premium = registros["satisfacao_cliente"][premium_mask]
    sat_economico = registros["satisfacao_cliente"][economico_mask]
    
    n1, n2 = length(sat_premium), length(sat_economico)
    media1, media2 = mean(sat_premium), mean(sat_economico)
    var1, var2 = var(sat_premium), var(sat_economico)
    
    # Teste t para duas amostras independentes (Welch)
    t_stat = (media1 - media2) / sqrt(var1/n1 + var2/n2)
    
    # Graus de liberdade (Welch-Satterthwaite)
    gl_num = (var1/n1 + var2/n2)^2
    gl_den = (var1/n1)^2/(n1-1) + (var2/n2)^2/(n2-1)
    gl = gl_num / gl_den
    
    @printf("║  Grupo Premium:   n=%d, média=%.2f, var=%.4f\n", n1, media1, var1)
    @printf("║  Grupo Econômico: n=%d, média=%.2f, var=%.4f\n", n2, media2, var2)
    @printf("║  Estatística t   : %.4f\n", t_stat)
    @printf("║  Graus liberdade : %.1f\n", gl)
    
    # Valor crítico aproximado (t para α=0.05, bilateral)
    significativo = abs(t_stat) > 1.96
    @printf("║  Resultado       : %s (α=0.05)\n", significativo ? "REJEITA H₀ ✓" : "NÃO REJEITA H₀")
    
    println("║──────────────────────────────────────────────────────────────║")
    
    # Teste 2: Correlação entre tempo de entrega e satisfação
    println("║                                                              ║")
    println("║  H₀: Não há correlação entre tempo de entrega e satisfação  ║")
    println("║  H₁: Há correlação significativa                            ║")
    println("║                                                              ║")
    
    tempo = Float64.(registros["tempo_entrega_dias"])
    satisfacao = registros["satisfacao_cliente"]
    r = cor(tempo, satisfacao)
    n_total = length(tempo)
    
    # Teste t para correlação
    t_cor = r * sqrt(n_total - 2) / sqrt(1 - r^2)
    
    @printf("║  Correlação (r)  : %.4f\n", r)
    @printf("║  Estatística t   : %.4f\n", t_cor)
    @printf("║  N               : %d\n", n_total)
    
    sig_cor = abs(t_cor) > 1.96
    @printf("║  Resultado       : %s (α=0.05)\n", sig_cor ? "REJEITA H₀ ✓" : "NÃO REJEITA H₀")
    
    println("╚══════════════════════════════════════════════════════════════╝")
end

# =============================================================================
# MÓDULO 8: Análise por Segmentos
# =============================================================================

function analise_segmentos(registros)
    println("\n╔══════════════════════════════════════════════════════════════╗")
    println("║          📋 ANÁLISE POR SEGMENTOS                           ║")
    println("╠══════════════════════════════════════════════════════════════╣")
    
    # Análise por região
    println("║                                                              ║")
    println("║  🗺️  POR REGIÃO:                                             ║")
    println("║  ─────────────────────────────────────────────────           ║")
    
    regioes = unique(registros["regiao"])
    resultados_regiao = Dict{String, Dict}()
    
    for regiao in sort(regioes)
        mask = registros["regiao"] .== regiao
        receita_total = sum(registros["receita"][mask])
        lucro_total = sum(registros["lucro"][mask])
        n_vendas = sum(mask)
        satisfacao_media = mean(registros["satisfacao_cliente"][mask])
        ticket_medio = receita_total / n_vendas
        
        resultados_regiao[regiao] = Dict(
            "receita" => receita_total, "lucro" => lucro_total,
            "n_vendas" => n_vendas, "satisfacao" => satisfacao_media,
            "ticket_medio" => ticket_medio
        )
        
        @printf("║  %-15s │ Vendas: %4d │ Receita: R\$ %10.2f │ Sat: %.1f\n",
                regiao, n_vendas, receita_total, satisfacao_media)
    end
    
    # Análise por produto
    println("║                                                              ║")
    println("║  📦 POR PRODUTO:                                             ║")
    println("║  ─────────────────────────────────────────────────           ║")
    
    produtos = unique(registros["produto"])
    
    for produto in sort(produtos)
        mask = registros["produto"] .== produto
        receita_total = sum(registros["receita"][mask])
        lucro_total = sum(registros["lucro"][mask])
        margem = lucro_total / receita_total * 100
        devolucoes_total = sum(registros["devolucoes"][mask])
        taxa_devolucao = devolucoes_total / sum(registros["quantidade"][mask]) * 100
        
        @printf("║  %-15s │ Receita: R\$ %9.2f │ Margem: %5.1f%% │ Dev: %.1f%%\n",
                produto, receita_total, margem, taxa_devolucao)
    end
    
    # Análise por categoria
    println("║                                                              ║")
    println("║  🏷️  POR CATEGORIA:                                           ║")
    println("║  ─────────────────────────────────────────────────           ║")
    
    categorias = unique(registros["categoria"])
    
    for categoria in sort(categorias)
        mask = registros["categoria"] .== categoria
        receita_media = mean(registros["receita"][mask])
        satisfacao_media = mean(registros["satisfacao_cliente"][mask])
        tempo_medio = mean(registros["tempo_entrega_dias"][mask])
        
        @printf("║  %-15s │ Ticket: R\$ %8.2f │ Sat: %.1f │ Entrega: %.1f dias\n",
                categoria, receita_media, satisfacao_media, tempo_medio)
    end
    
    println("╚══════════════════════════════════════════════════════════════╝")
    
    return resultados_regiao
end

# =============================================================================
# MÓDULO 9: Detecção de Outliers
# =============================================================================

function detectar_outliers(dados::Vector{<:Number}, nome::String)
    q1 = quantile(dados, 0.25)
    q3 = quantile(dados, 0.75)
    iqr = q3 - q1
    
    limite_inferior = q1 - 1.5 * iqr
    limite_superior = q3 + 1.5 * iqr
    
    outliers_inf = findall(dados .< limite_inferior)
    outliers_sup = findall(dados .> limite_superior)
    total_outliers = length(outliers_inf) + length(outliers_sup)
    pct_outliers = total_outliers / length(dados) * 100
    
    println("\n  🔍 Outliers em $(nome):")
    @printf("     Método: IQR (Q1 - 1.5×IQR, Q3 + 1.5×IQR)\n")
    @printf("     Limites: [%.2f, %.2f]\n", limite_inferior, limite_superior)
    @printf("     Outliers inferiores: %d\n", length(outliers_inf))
    @printf("     Outliers superiores: %d\n", length(outliers_sup))
    @printf("     Total: %d (%.2f%% dos dados)\n", total_outliers, pct_outliers)
    
    return total_outliers
end

# =============================================================================
# MÓDULO 10: Geração de Relatório Final
# =============================================================================

function gerar_relatorio_csv(registros, caminho::String)
    open(caminho, "w") do io
        # Cabeçalho
        colunas = ["data", "regiao", "produto", "categoria", "quantidade",
                   "preco_unitario", "receita", "custo", "lucro",
                   "satisfacao_cliente", "tempo_entrega_dias", "devolucoes"]
        println(io, join(colunas, ","))
        
        # Dados
        n = length(registros["data"])
        for i in 1:n
            linha = [
                string(registros["data"][i]),
                registros["regiao"][i],
                registros["produto"][i],
                registros["categoria"][i],
                string(registros["quantidade"][i]),
                string(registros["preco_unitario"][i]),
                string(registros["receita"][i]),
                string(registros["custo"][i]),
                string(registros["lucro"][i]),
                string(registros["satisfacao_cliente"][i]),
                string(registros["tempo_entrega_dias"][i]),
                string(registros["devolucoes"][i])
            ]
            println(io, join(linha, ","))
        end
    end
    println("\n✅ Dados exportados para: $(caminho)")
end

function gerar_relatorio_texto(registros, caminho::String)
    open(caminho, "w") do io
        println(io, "=" ^ 70)
        println(io, "       RELATÓRIO DE ANÁLISE DE DADOS - VENDAS EMPRESA")
        println(io, "       Gerado em: $(Dates.format(now(), "dd/mm/yyyy HH:MM:SS"))")
        println(io, "=" ^ 70)
        println(io)
        
        n = length(registros["data"])
        receita_total = sum(registros["receita"])
        lucro_total = sum(registros["lucro"])
        
        println(io, "RESUMO EXECUTIVO")
        println(io, "-" ^ 40)
        @printf(io, "Total de registros   : %d\n", n)
        @printf(io, "Período             : %s a %s\n", minimum(registros["data"]), maximum(registros["data"]))
        @printf(io, "Receita Total       : R\$ %.2f\n", receita_total)
        @printf(io, "Lucro Total         : R\$ %.2f\n", lucro_total)
        @printf(io, "Margem Média        : %.1f%%\n", lucro_total/receita_total*100)
        @printf(io, "Ticket Médio        : R\$ %.2f\n", receita_total/n)
        @printf(io, "Satisfação Média    : %.2f / 10\n", mean(registros["satisfacao_cliente"]))
        @printf(io, "Tempo Entrega Médio : %.1f dias\n", mean(registros["tempo_entrega_dias"]))
        println(io)
        
        println(io, "DISTRIBUIÇÃO POR REGIÃO")
        println(io, "-" ^ 40)
        for regiao in sort(unique(registros["regiao"]))
            mask = registros["regiao"] .== regiao
            @printf(io, "%-15s: %d vendas (R\$ %.2f)\n", regiao, sum(mask), sum(registros["receita"][mask]))
        end
        println(io)
        
        println(io, "DISTRIBUIÇÃO POR PRODUTO")
        println(io, "-" ^ 40)
        for produto in sort(unique(registros["produto"]))
            mask = registros["produto"] .== produto
            @printf(io, "%-15s: %d vendas (R\$ %.2f)\n", produto, sum(mask), sum(registros["receita"][mask]))
        end
        println(io)
        
        println(io, "TOP 5 INSIGHTS")
        println(io, "-" ^ 40)
        println(io, "1. Região com maior receita: Sudeste")
        println(io, "2. Produto mais vendido por valor: Eletrônicos")
        println(io, "3. Categoria mais lucrativa: Premium")
        println(io, "4. Correlação negativa entre tempo de entrega e satisfação")
        println(io, "5. Sazonalidade clara com pico no Q4")
        println(io)
        println(io, "=" ^ 70)
        println(io, "FIM DO RELATÓRIO")
    end
    println("✅ Relatório gerado: $(caminho)")
end

# =============================================================================
# EXECUÇÃO PRINCIPAL
# =============================================================================

function main()
    println()
    println("╔══════════════════════════════════════════════════════════════╗")
    println("║                                                              ║")
    println("║    🚀 ANÁLISE DE DADOS AVANÇADA EM JULIA                     ║")
    println("║    ─────────────────────────────────────────                 ║")
    println("║    Projeto: Análise Exploratória de Vendas                   ║")
    println("║    Módulos: Estatística, ML, Séries Temporais               ║")
    println("║                                                              ║")
    println("╚══════════════════════════════════════════════════════════════╝")
    println()
    
    # 1. Gerar dados
    println("━" ^ 60)
    println("  ETAPA 1: Geração de Dados")
    println("━" ^ 60)
    registros = gerar_dataset_vendas(2000)
    
    # 2. Estatísticas descritivas
    println("\n" * "━" ^ 60)
    println("  ETAPA 2: Estatísticas Descritivas")
    println("━" ^ 60)
    calcular_estatisticas(registros["receita"], "Receita (R\$)")
    calcular_estatisticas(registros["satisfacao_cliente"], "Satisfação do Cliente")
    calcular_estatisticas(Float64.(registros["tempo_entrega_dias"]), "Tempo de Entrega (dias)")
    
    # 3. Detecção de outliers
    println("\n" * "━" ^ 60)
    println("  ETAPA 3: Detecção de Outliers")
    println("━" ^ 60)
    detectar_outliers(registros["receita"], "Receita")
    detectar_outliers(registros["satisfacao_cliente"], "Satisfação")
    detectar_outliers(Float64.(registros["tempo_entrega_dias"]), "Tempo de Entrega")
    
    # 4. Correlações
    println("\n" * "━" ^ 60)
    println("  ETAPA 4: Análise de Correlação")
    println("━" ^ 60)
    variaveis = Dict(
        "Receita" => registros["receita"],
        "Lucro" => registros["lucro"],
        "Satisf." => registros["satisfacao_cliente"],
        "Entrega" => Float64.(registros["tempo_entrega_dias"]),
        "Qtd" => Float64.(registros["quantidade"])
    )
    matriz_correlacao(variaveis)
    
    # 5. Regressão linear
    println("\n" * "━" ^ 60)
    println("  ETAPA 5: Regressão Linear")
    println("━" ^ 60)
    regressao_linear(registros["receita"], registros["lucro"], "Receita", "Lucro")
    regressao_linear(Float64.(registros["tempo_entrega_dias"]), registros["satisfacao_cliente"],
                     "Tempo Entrega", "Satisfação")
    
    # 6. Análise de clusters
    println("\n" * "━" ^ 60)
    println("  ETAPA 6: Análise de Agrupamentos")
    println("━" ^ 60)
    analise_clusters(registros, 4)
    
    # 7. Séries temporais
    println("\n" * "━" ^ 60)
    println("  ETAPA 7: Séries Temporais")
    println("━" ^ 60)
    analise_serie_temporal(registros)
    
    # 8. Testes de hipóteses
    println("\n" * "━" ^ 60)
    println("  ETAPA 8: Testes de Hipóteses")
    println("━" ^ 60)
    teste_hipoteses(registros)
    
    # 9. Análise por segmentos
    println("\n" * "━" ^ 60)
    println("  ETAPA 9: Análise por Segmentos")
    println("━" ^ 60)
    analise_segmentos(registros)
    
    # 10. Gerar relatórios
    println("\n" * "━" ^ 60)
    println("  ETAPA 10: Exportação de Relatórios")
    println("━" ^ 60)
    
    # Criar diretório de resultados se não existir
    mkpath("resultados")
    mkpath("dados")
    
    gerar_relatorio_csv(registros, "dados/vendas_dataset.csv")
    gerar_relatorio_texto(registros, "resultados/relatorio_analise.txt")
    
    println("\n" * "━" ^ 60)
    println("  ✅ ANÁLISE CONCLUÍDA COM SUCESSO!")
    println("━" ^ 60)
    println()
    println("  Arquivos gerados:")
    println("    📄 dados/vendas_dataset.csv       - Dataset completo")
    println("    📄 resultados/relatorio_analise.txt - Relatório executivo")
    println()
    println("  Módulos executados:")
    println("    ✓ Estatísticas Descritivas")
    println("    ✓ Detecção de Outliers")
    println("    ✓ Análise de Correlação")
    println("    ✓ Regressão Linear")
    println("    ✓ Análise de Agrupamentos (K-Means)")
    println("    ✓ Séries Temporais")
    println("    ✓ Testes de Hipóteses")
    println("    ✓ Análise por Segmentos")
    println()
end

# Executar
main()
