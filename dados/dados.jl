# ============================================================================
# Análise de Dados - Módulo de Dados
# Geração, manipulação e análise estatística avançada de datasets
# ============================================================================

using Random
using Statistics
using Printf
using Dates

# ============================================================================
# 1. GERAÇÃO DE DADOS
# ============================================================================

struct Dataset
    nomes::Vector{String}
    idades::Vector{Int}
    generos::Vector{String}
    cidades::Vector{String}
    estados::Vector{String}
    salarios::Vector{Float64}
    scores_credito::Vector{Float64}
    gastos_alimentacao::Vector{Float64}
    gastos_transporte::Vector{Float64}
    gastos_lazer::Vector{Float64}
    gastos_saude::Vector{Float64}
    gastos_educacao::Vector{Float64}
    nivel_educacao::Vector{String}
    estado_civil::Vector{String}
    num_dependentes::Vector{Int}
    tipo_emprego::Vector{String}
    satisfacao::Vector{Int}
end

function gerar_nomes(n::Int)
    nomes_masculinos = [
        "João", "Pedro", "Carlos", "Lucas", "Rafael", "Bruno", "André",
        "Marcos", "Felipe", "Gustavo", "Henrique", "Daniel", "Thiago",
        "Leonardo", "Rodrigo", "Matheus", "Gabriel", "Diego", "Vitor", "Igor"
    ]
    nomes_femininos = [
        "Maria", "Ana", "Juliana", "Fernanda", "Camila", "Bruna", "Larissa",
        "Patrícia", "Aline", "Vanessa", "Amanda", "Beatriz", "Carolina",
        "Isabela", "Letícia", "Mariana", "Renata", "Tatiana", "Priscila", "Débora"
    ]
    sobrenomes = [
        "Silva", "Santos", "Oliveira", "Souza", "Lima", "Pereira", "Costa",
        "Ferreira", "Rodrigues", "Almeida", "Nascimento", "Araújo", "Melo",
        "Barbosa", "Ribeiro", "Martins", "Carvalho", "Gomes", "Rocha", "Dias"
    ]
    nomes = String[]
    for _ in 1:n
        if rand() < 0.5
            push!(nomes, "$(rand(nomes_masculinos)) $(rand(sobrenomes))")
        else
            push!(nomes, "$(rand(nomes_femininos)) $(rand(sobrenomes))")
        end
    end
    return nomes
end

function gerar_dataset(n::Int=2000)
    Random.seed!(2024)
    println("=" ^ 60)
    println("  GERAÇÃO DE DATASET - $(n) registros")
    println("=" ^ 60)

    cidades_estados = Dict(
        "São Paulo" => "SP", "Rio de Janeiro" => "RJ",
        "Belo Horizonte" => "MG", "Salvador" => "BA",
        "Brasília" => "DF", "Curitiba" => "PR",
        "Fortaleza" => "CE", "Recife" => "PE",
        "Porto Alegre" => "RS", "Manaus" => "AM"
    )

    nomes = gerar_nomes(n)
    idades = rand(18:75, n)
    generos = rand(["Masculino", "Feminino", "Outro"], n)
    cidades_list = collect(keys(cidades_estados))
    cidades = rand(cidades_list, n)
    estados = [cidades_estados[c] for c in cidades]

    niveis = ["Fundamental", "Médio", "Superior", "Pós-graduação", "Mestrado", "Doutorado"]
    nivel_educacao = rand(niveis, n)

    base_salarios = Dict(
        "Fundamental" => 1800.0, "Médio" => 2500.0,
        "Superior" => 4500.0, "Pós-graduação" => 6500.0,
        "Mestrado" => 8000.0, "Doutorado" => 10000.0
    )

    salarios = Float64[]
    for i in 1:n
        base = base_salarios[nivel_educacao[i]]
        fator_idade = 1.0 + (idades[i] - 18) * 0.008
        variacao = randn() * base * 0.25
        salario = max(1200.0, round(base * fator_idade + variacao, digits=2))
        push!(salarios, salario)
    end

    scores_credito = Float64[]
    for i in 1:n
        base_score = 500.0
        bonus_salario = min(salarios[i] / 100, 200)
        bonus_idade = min(idades[i] * 1.5, 100)
        ruido = randn() * 50
        score = clamp(round(base_score + bonus_salario + bonus_idade + ruido, digits=0), 300, 850)
        push!(scores_credito, score)
    end

    gastos_alimentacao = round.(salarios .* rand(0.15:0.01:0.35, n), digits=2)
    gastos_transporte = round.(salarios .* rand(0.05:0.01:0.15, n), digits=2)
    gastos_lazer = round.(salarios .* rand(0.03:0.01:0.12, n), digits=2)
    gastos_saude = round.(salarios .* rand(0.02:0.01:0.10, n), digits=2)
    gastos_educacao = round.(salarios .* rand(0.01:0.01:0.08, n), digits=2)

    estado_civil = rand(["Solteiro(a)", "Casado(a)", "Divorciado(a)", "Viúvo(a)"], n)
    num_dependentes = rand(0:5, n)
    tipo_emprego = rand(["CLT", "PJ", "Autônomo", "Servidor Público", "Empresário"], n)
    satisfacao = rand(1:10, n)

    println("  Dataset gerado com sucesso!")
    println("  Registros: $(n)")
    println("  Variáveis: 17")
    println("=" ^ 60)

    return Dataset(
        nomes, idades, generos, cidades, estados, salarios,
        scores_credito, gastos_alimentacao, gastos_transporte,
        gastos_lazer, gastos_saude, gastos_educacao,
        nivel_educacao, estado_civil, num_dependentes,
        tipo_emprego, satisfacao
    )
end

# ============================================================================
# 2. VISUALIZAÇÕES ASCII
# ============================================================================

function barra_horizontal(valor::Number, max_val::Number, largura::Int=40)
    comprimento = round(Int, valor / max_val * largura)
    return "█" ^ comprimento
end

function tabela_formatada(cabecalhos::Vector{String}, linhas::Vector{Vector{String}})
    larguras = [length(h) for h in cabecalhos]
    for linha in linhas
        for (i, cel) in enumerate(linha)
            larguras[i] = max(larguras[i], length(cel))
        end
    end

    separador = "┼" * join(["─" ^ (l + 2) for l in larguras], "┼") * "┼"
    header = "│" * join([" " * rpad(h, larguras[i]) * " " for (i, h) in enumerate(cabecalhos)], "│") * "│"

    println(separador)
    println(header)
    println(separador)
    for linha in linhas
        row = "│" * join([" " * rpad(cel, larguras[i]) * " " for (i, cel) in enumerate(linha)], "│") * "│"
        println(row)
    end
    println(separador)
end

function histograma_detalhado(dados::Vector, titulo::String; bins::Int=12, largura::Int=45)
    println("\n  $(titulo)")
    println("  " * "─" ^ (length(titulo) + 4))

    min_v, max_v = minimum(dados), maximum(dados)
    bin_width = (max_v - min_v) / bins

    contagens = zeros(Int, bins)
    for v in dados
        idx = min(max(1, floor(Int, (v - min_v) / bin_width) + 1), bins)
        contagens[idx] += 1
    end

    max_count = maximum(contagens)
    total = length(dados)

    for i in 1:bins
        inicio = min_v + (i - 1) * bin_width
        fim = min_v + i * bin_width
        pct = contagens[i] / total * 100
        bar = barra_horizontal(contagens[i], max_count, largura)
        @printf("  %8.1f - %8.1f │%s│ %4d (%4.1f%%)\n", inicio, fim, bar, contagens[i], pct)
    end
    println()
end

function grafico_barras_horizontal(labels::Vector{String}, valores::Vector{<:Number}, titulo::String; largura::Int=40)
    println("\n  $(titulo)")
    println("  " * "─" ^ (length(titulo) + 4))

    max_val = maximum(valores)
    pares = sort(collect(zip(labels, valores)), by=x -> x[2], rev=true)

    for (label, valor) in pares
        bar = barra_horizontal(valor, max_val, largura)
        if valor >= 1000
            @printf("  %-18s │%s│ %10.1f\n", label, bar, valor)
        else
            @printf("  %-18s │%s│ %6d\n", label, bar, round(Int, valor))
        end
    end
    println()
end

function boxplot_ascii(dados::Vector{Float64}, titulo::String; largura::Int=50)
    println("\n  $(titulo)")
    println("  " * "─" ^ (length(titulo) + 4))

    sorted = sort(dados)
    n = length(sorted)
    q1 = sorted[round(Int, n * 0.25)]
    mediana = sorted[round(Int, n * 0.50)]
    q3 = sorted[round(Int, n * 0.75)]
    iqr = q3 - q1
    whisker_low = max(minimum(sorted), q1 - 1.5 * iqr)
    whisker_high = min(maximum(sorted), q3 + 1.5 * iqr)

    min_v, max_v = minimum(sorted), maximum(sorted)
    range_v = max_v - min_v

    pos(v) = round(Int, (v - min_v) / range_v * largura) + 1

    p_wl = pos(whisker_low)
    p_q1 = pos(q1)
    p_md = pos(mediana)
    p_q3 = pos(q3)
    p_wh = pos(whisker_high)

    linha = fill(' ', largura + 2)
    for i in p_wl:p_wh
        if i >= 1 && i <= largura + 2
            linha[i] = '─'
        end
    end
    for i in p_q1:p_q3
        if i >= 1 && i <= largura + 2
            linha[i] = '█'
        end
    end
    if p_md >= 1 && p_md <= largura + 2
        linha[p_md] = '┃'
    end
    if p_wl >= 1 && p_wl <= largura + 2
        linha[p_wl] = '├'
    end
    if p_wh >= 1 && p_wh <= largura + 2
        linha[p_wh] = '┤'
    end

    println("  " * join(linha))
    @printf("  Min: %.1f | Q1: %.1f | Mediana: %.1f | Q3: %.1f | Max: %.1f\n", min_v, q1, mediana, q3, max_v)
    @printf("  IQR: %.1f | Whisker Low: %.1f | Whisker High: %.1f\n", iqr, whisker_low, whisker_high)

    outliers_low = count(x -> x < whisker_low, sorted)
    outliers_high = count(x -> x > whisker_high, sorted)
    if outliers_low + outliers_high > 0
        println("  Outliers: $(outliers_low) abaixo, $(outliers_high) acima (total: $(outliers_low + outliers_high))")
    end
    println()
end

function heatmap_correlacao(variaveis::Vector{Pair{String, Vector{Float64}}})
    println("\n  Matriz de Correlação (Heatmap)")
    println("  " * "─" ^ 35)

    n = length(variaveis)
    nomes = [v.first for v in variaveis]
    dados_list = [v.second for v in variaveis]

    simbolos = ['░', '▒', '▓', '█']

    print("  " * " " ^ 14)
    for nome in nomes
        @printf("%-8s", nome[1:min(7, length(nome))])
    end
    println()

    for i in 1:n
        @printf("  %-12s", nomes[i][1:min(11, length(nomes[i]))])
        for j in 1:n
            r = cor(dados_list[i], dados_list[j])
            abs_r = abs(r)
            if abs_r < 0.25
                sym = ' '
            elseif abs_r < 0.50
                sym = '░'
            elseif abs_r < 0.75
                sym = '▒'
            else
                sym = '█'
            end
            sinal = r >= 0 ? '+' : '-'
            @printf(" %c%c%4.2f ", sym, sinal, abs_r)
        end
        println()
    end

    println("\n  Legenda: ' ' < 0.25 | ░ 0.25-0.50 | ▒ 0.50-0.75 | █ > 0.75")
    println("  Sinal: + correlação positiva | - correlação negativa")
    println()
end

# ============================================================================
# 3. ANÁLISES ESTATÍSTICAS
# ============================================================================

function estatisticas_descritivas(dados::Vector{<:Number}, nome::String)
    sorted = sort(Float64.(dados))
    n = length(sorted)
    media = mean(sorted)
    med = median(sorted)
    dp = std(sorted)
    q1 = sorted[round(Int, n * 0.25)]
    q3 = sorted[round(Int, n * 0.75)]
    cv = dp / media * 100
    assimetria = n / ((n - 1) * (n - 2)) * sum(((sorted .- media) ./ dp) .^ 3)
    curtose = (n * (n + 1)) / ((n - 1) * (n - 2) * (n - 3)) * sum(((sorted .- media) ./ dp) .^ 4) -
              3 * (n - 1)^2 / ((n - 2) * (n - 3))

    println("  $(nome):")
    @printf("    N: %d | Média: %.2f | Mediana: %.2f\n", n, media, med)
    @printf("    DP: %.2f | CV: %.1f%%\n", dp, cv)
    @printf("    Mín: %.2f | Q1: %.2f | Q3: %.2f | Máx: %.2f\n", minimum(sorted), q1, q3, maximum(sorted))
    @printf("    Assimetria: %.3f | Curtose: %.3f\n", assimetria, curtose)
    println()
end

function analise_frequencia(dados::Vector{String}, nome::String)
    println("  Distribuição de Frequência - $(nome)")
    println("  " * "─" ^ 40)

    contagem = Dict{String, Int}()
    for d in dados
        contagem[d] = get(contagem, d, 0) + 1
    end

    total = length(dados)
    pares = sort(collect(contagem), by=x -> x[2], rev=true)
    max_count = maximum(values(contagem))

    acumulado = 0.0
    for (label, count) in pares
        pct = count / total * 100
        acumulado += pct
        bar = barra_horizontal(count, max_count, 30)
        @printf("  %-18s │%s│ %5d (%5.1f%%) [Acum: %5.1f%%]\n", label, bar, count, pct, acumulado)
    end
    println()
end

function analise_por_grupo(ds::Dataset, grupo_campo::Symbol)
    dados_grupo = getfield(ds, grupo_campo)
    grupos_unicos = unique(dados_grupo)

    println("\n  Análise Segmentada por $(String(grupo_campo))")
    println("  " * "=" ^ 55)

    cabecalhos = ["Grupo", "N", "Salário Méd.", "Score Méd.", "Gasto Total", "Satisf."]
    linhas = Vector{String}[]

    for grupo in sort(grupos_unicos)
        indices = findall(x -> x == grupo, dados_grupo)
        n_grupo = length(indices)
        sal_med = mean(ds.salarios[indices])
        score_med = mean(ds.scores_credito[indices])
        gasto_total = mean(
            ds.gastos_alimentacao[indices] .+
            ds.gastos_transporte[indices] .+
            ds.gastos_lazer[indices] .+
            ds.gastos_saude[indices] .+
            ds.gastos_educacao[indices]
        )
        satisf_med = mean(ds.satisfacao[indices])

        push!(linhas, [
            string(grupo),
            string(n_grupo),
            @sprintf("R\$ %.0f", sal_med),
            @sprintf("%.0f", score_med),
            @sprintf("R\$ %.0f", gasto_total),
            @sprintf("%.1f", satisf_med)
        ])
    end

    tabela_formatada(cabecalhos, linhas)
end

function analise_faixa_etaria(ds::Dataset)
    println("\n  Análise por Faixa Etária")
    println("  " * "=" ^ 55)

    faixas = [
        ("18-25", 18, 25), ("26-35", 26, 35), ("36-45", 36, 45),
        ("46-55", 46, 55), ("56-65", 56, 65), ("66-75", 66, 75)
    ]

    cabecalhos = ["Faixa", "N", "Salário Méd.", "Score", "% Gastos/Sal.", "Satisf."]
    linhas = Vector{String}[]

    for (nome, min_i, max_i) in faixas
        indices = findall(x -> min_i <= x <= max_i, ds.idades)
        if isempty(indices)
            continue
        end

        n_faixa = length(indices)
        sal_med = mean(ds.salarios[indices])
        score_med = mean(ds.scores_credito[indices])
        gasto_total = mean(
            ds.gastos_alimentacao[indices] .+
            ds.gastos_transporte[indices] .+
            ds.gastos_lazer[indices] .+
            ds.gastos_saude[indices] .+
            ds.gastos_educacao[indices]
        )
        pct_gastos = gasto_total / sal_med * 100
        satisf = mean(ds.satisfacao[indices])

        push!(linhas, [
            nome, string(n_faixa),
            @sprintf("R\$ %.0f", sal_med),
            @sprintf("%.0f", score_med),
            @sprintf("%.1f%%", pct_gastos),
            @sprintf("%.1f", satisf)
        ])
    end

    tabela_formatada(cabecalhos, linhas)
end

function analise_correlacoes(ds::Dataset)
    println("\n  Análise de Correlações")
    println("  " * "=" ^ 55)

    pares = [
        ("Idade", Float64.(ds.idades), "Salário", ds.salarios),
        ("Salário", ds.salarios, "Score Crédito", ds.scores_credito),
        ("Idade", Float64.(ds.idades), "Score Crédito", ds.scores_credito),
        ("Salário", ds.salarios, "Gasto Alimentação", ds.gastos_alimentacao),
        ("Salário", ds.salarios, "Gasto Lazer", ds.gastos_lazer),
        ("Salário", ds.salarios, "Satisfação", Float64.(ds.satisfacao)),
        ("Idade", Float64.(ds.idades), "Satisfação", Float64.(ds.satisfacao)),
        ("Score Crédito", ds.scores_credito, "Satisfação", Float64.(ds.satisfacao))
    ]

    cabecalhos = ["Variável X", "Variável Y", "Correlação", "Força"]
    linhas = Vector{String}[]

    for (nome_x, x, nome_y, y) in pares
        r = cor(x, y)
        forca = if abs(r) < 0.1
            "Desprezível"
        elseif abs(r) < 0.3
            "Fraca"
        elseif abs(r) < 0.5
            "Moderada"
        elseif abs(r) < 0.7
            "Forte"
        else
            "Muito Forte"
        end

        push!(linhas, [nome_x, nome_y, @sprintf("%.4f", r), forca])
    end

    tabela_formatada(cabecalhos, linhas)
end

function analise_gastos_detalhada(ds::Dataset)
    println("\n  Análise Detalhada de Gastos")
    println("  " * "=" ^ 55)

    categorias = [
        ("Alimentação", ds.gastos_alimentacao),
        ("Transporte", ds.gastos_transporte),
        ("Lazer", ds.gastos_lazer),
        ("Saúde", ds.gastos_saude),
        ("Educação", ds.gastos_educacao)
    ]

    cabecalhos = ["Categoria", "Média", "Mediana", "DP", "% do Salário"]
    linhas = Vector{String}[]

    for (nome, gastos) in categorias
        media = mean(gastos)
        med = median(gastos)
        dp = std(gastos)
        pct = mean(gastos ./ ds.salarios) * 100

        push!(linhas, [
            nome,
            @sprintf("R\$ %.2f", media),
            @sprintf("R\$ %.2f", med),
            @sprintf("R\$ %.2f", dp),
            @sprintf("%.1f%%", pct)
        ])
    end

    gasto_total = ds.gastos_alimentacao .+ ds.gastos_transporte .+ ds.gastos_lazer .+ ds.gastos_saude .+ ds.gastos_educacao
    push!(linhas, [
        "TOTAL",
        @sprintf("R\$ %.2f", mean(gasto_total)),
        @sprintf("R\$ %.2f", median(gasto_total)),
        @sprintf("R\$ %.2f", std(gasto_total)),
        @sprintf("%.1f%%", mean(gasto_total ./ ds.salarios) * 100)
    ])

    tabela_formatada(cabecalhos, linhas)

    labels = [c[1] for c in categorias]
    valores = [mean(c[2]) for c in categorias]
    grafico_barras_horizontal(labels, valores, "Gastos Médios por Categoria (R\$)")
end

function analise_perfil_risco(ds::Dataset)
    println("\n  Análise de Perfil de Risco Financeiro")
    println("  " * "=" ^ 55)

    gasto_total = ds.gastos_alimentacao .+ ds.gastos_transporte .+ ds.gastos_lazer .+ ds.gastos_saude .+ ds.gastos_educacao
    pct_comprometido = gasto_total ./ ds.salarios .* 100

    perfis = Dict("Conservador" => 0, "Moderado" => 0, "Agressivo" => 0, "Crítico" => 0)
    for pct in pct_comprometido
        if pct < 40
            perfis["Conservador"] += 1
        elseif pct < 60
            perfis["Moderado"] += 1
        elseif pct < 80
            perfis["Agressivo"] += 1
        else
            perfis["Crítico"] += 1
        end
    end

    total = length(pct_comprometido)
    labels = collect(keys(perfis))
    valores = [perfis[l] for l in labels]
    grafico_barras_horizontal(labels, valores, "Distribuição de Perfis de Risco")

    println("  Resumo:")
    for (perfil, count) in sort(collect(perfis), by=x -> x[2], rev=true)
        @printf("    %-15s: %5d pessoas (%5.1f%%)\n", perfil, count, count / total * 100)
    end
    @printf("    Comprometimento médio do salário: %.1f%%\n", mean(pct_comprometido))
    println()
end

function top_n_analise(ds::Dataset; n::Int=10)
    println("\n  Top $(n) - Maiores Salários")
    println("  " * "─" ^ 45)

    indices_ordenados = sortperm(ds.salarios, rev=true)
    top_indices = indices_ordenados[1:min(n, length(indices_ordenados))]

    cabecalhos = ["#", "Nome", "Idade", "Cidade", "Salário", "Score"]
    linhas = Vector{String}[]

    for (rank, idx) in enumerate(top_indices)
        push!(linhas, [
            string(rank),
            ds.nomes[idx],
            string(ds.idades[idx]),
            ds.cidades[idx],
            @sprintf("R\$ %.2f", ds.salarios[idx]),
            @sprintf("%.0f", ds.scores_credito[idx])
        ])
    end

    tabela_formatada(cabecalhos, linhas)
end

# ============================================================================
# 4. RELATÓRIO E EXPORTAÇÃO
# ============================================================================

function salvar_relatorio(ds::Dataset, caminho::String=joinpath(@__DIR__, "relatorio_dados.txt"))
    println("\n  Salvando relatório em '$(caminho)'...")

    gasto_total = ds.gastos_alimentacao .+ ds.gastos_transporte .+ ds.gastos_lazer .+ ds.gastos_saude .+ ds.gastos_educacao

    open(caminho, "w") do io
        write(io, "=" ^ 70 * "\n")
        write(io, "  RELATÓRIO DE ANÁLISE DE DADOS\n")
        write(io, "  Gerado em: $(Dates.now())\n")
        write(io, "=" ^ 70 * "\n\n")

        write(io, "1. VISÃO GERAL DO DATASET\n")
        write(io, "-" ^ 40 * "\n")
        write(io, "Total de registros: $(length(ds.idades))\n")
        write(io, "Total de variáveis: 17\n\n")

        write(io, "2. ESTATÍSTICAS DEMOGRÁFICAS\n")
        write(io, "-" ^ 40 * "\n")
        write(io, "Idade média: $(round(mean(ds.idades), digits=1)) anos\n")
        write(io, "Idade mediana: $(median(ds.idades)) anos\n")
        write(io, "Faixa etária: $(minimum(ds.idades)) - $(maximum(ds.idades)) anos\n\n")

        write(io, "Distribuição por Gênero:\n")
        for genero in unique(ds.generos)
            count = count_items(ds.generos, genero)
            pct = count / length(ds.generos) * 100
            @printf(io, "  %-15s: %5d (%5.1f%%)\n", genero, count, pct)
        end

        write(io, "\nDistribuição por Cidade:\n")
        for cidade in sort(unique(ds.cidades))
            count = count_items(ds.cidades, cidade)
            pct = count / length(ds.cidades) * 100
            @printf(io, "  %-18s: %5d (%5.1f%%)\n", cidade, count, pct)
        end

        write(io, "\n3. ESTATÍSTICAS FINANCEIRAS\n")
        write(io, "-" ^ 40 * "\n")
        @printf(io, "Salário médio: R\$ %.2f\n", mean(ds.salarios))
        @printf(io, "Salário mediano: R\$ %.2f\n", median(ds.salarios))
        @printf(io, "Desvio padrão: R\$ %.2f\n", std(ds.salarios))
        @printf(io, "Score de crédito médio: %.0f\n", mean(ds.scores_credito))

        write(io, "\n4. ANÁLISE DE GASTOS\n")
        write(io, "-" ^ 40 * "\n")
        categorias = [
            ("Alimentação", ds.gastos_alimentacao),
            ("Transporte", ds.gastos_transporte),
            ("Lazer", ds.gastos_lazer),
            ("Saúde", ds.gastos_saude),
            ("Educação", ds.gastos_educacao)
        ]
        for (nome, gastos) in categorias
            @printf(io, "%-15s - Média: R\$ %8.2f | Mediana: R\$ %8.2f | %% Salário: %5.1f%%\n",
                nome, mean(gastos), median(gastos), mean(gastos ./ ds.salarios) * 100)
        end
        @printf(io, "\nGasto total médio: R\$ %.2f (%.1f%% do salário)\n",
            mean(gasto_total), mean(gasto_total ./ ds.salarios) * 100)

        write(io, "\n5. CORRELAÇÕES PRINCIPAIS\n")
        write(io, "-" ^ 40 * "\n")
        @printf(io, "Salário x Score: %.4f\n", cor(ds.salarios, ds.scores_credito))
        @printf(io, "Idade x Salário: %.4f\n", cor(Float64.(ds.idades), ds.salarios))
        @printf(io, "Salário x Satisfação: %.4f\n", cor(ds.salarios, Float64.(ds.satisfacao)))

        write(io, "\n" * "=" ^ 70 * "\n")
        write(io, "  Fim do Relatório\n")
        write(io, "=" ^ 70 * "\n")
    end

    println("  Relatório salvo com sucesso!")
end

function count_items(vec::Vector{String}, item::String)
    return count(x -> x == item, vec)
end

# ============================================================================
# 5. FUNÇÃO PRINCIPAL
# ============================================================================

function main()
    println()
    println("╔" * "═" ^ 58 * "╗")
    println("║" * " " ^ 10 * "ANÁLISE DE DADOS EM JULIA" * " " ^ 23 * "║")
    println("║" * " " ^ 10 * "Módulo: dados/dados.jl" * " " ^ 26 * "║")
    println("║" * " " ^ 10 * "Data: $(Dates.today())" * " " ^ (36 - length(string(Dates.today()))) * "║")
    println("╚" * "═" ^ 58 * "╝")
    println()

    ds = gerar_dataset(2000)

    # --- Estatísticas Descritivas ---
    println("\n" * "=" ^ 60)
    println("  ESTATÍSTICAS DESCRITIVAS")
    println("=" ^ 60)
    estatisticas_descritivas(Float64.(ds.idades), "Idade")
    estatisticas_descritivas(ds.salarios, "Salário (R\$)")
    estatisticas_descritivas(ds.scores_credito, "Score de Crédito")
    estatisticas_descritivas(ds.gastos_alimentacao, "Gastos com Alimentação (R\$)")

    # --- Distribuições de Frequência ---
    println("\n" * "=" ^ 60)
    println("  DISTRIBUIÇÕES DE FREQUÊNCIA")
    println("=" ^ 60)
    analise_frequencia(ds.generos, "Gênero")
    analise_frequencia(ds.cidades, "Cidade")
    analise_frequencia(ds.nivel_educacao, "Nível de Educação")
    analise_frequencia(ds.estado_civil, "Estado Civil")
    analise_frequencia(ds.tipo_emprego, "Tipo de Emprego")

    # --- Histogramas ---
    println("\n" * "=" ^ 60)
    println("  HISTOGRAMAS")
    println("=" ^ 60)
    histograma_detalhado(Float64.(ds.idades), "Distribuição de Idades")
    histograma_detalhado(ds.salarios, "Distribuição de Salários (R\$)")
    histograma_detalhado(ds.scores_credito, "Distribuição de Scores de Crédito")

    # --- Boxplots ---
    println("\n" * "=" ^ 60)
    println("  BOXPLOTS")
    println("=" ^ 60)
    boxplot_ascii(ds.salarios, "Boxplot - Salários")
    boxplot_ascii(ds.scores_credito, "Boxplot - Scores de Crédito")

    gasto_total = ds.gastos_alimentacao .+ ds.gastos_transporte .+ ds.gastos_lazer .+ ds.gastos_saude .+ ds.gastos_educacao
    boxplot_ascii(gasto_total, "Boxplot - Gasto Total")

    # --- Heatmap de Correlação ---
    println("\n" * "=" ^ 60)
    println("  MATRIZ DE CORRELAÇÃO")
    println("=" ^ 60)
    heatmap_correlacao([
        "Idade" => Float64.(ds.idades),
        "Salário" => ds.salarios,
        "Score" => ds.scores_credito,
        "Aliment." => ds.gastos_alimentacao,
        "Transp." => ds.gastos_transporte,
        "Lazer" => ds.gastos_lazer,
        "Satisf." => Float64.(ds.satisfacao)
    ])

    # --- Análises Segmentadas ---
    println("\n" * "=" ^ 60)
    println("  ANÁLISES SEGMENTADAS")
    println("=" ^ 60)
    analise_por_grupo(ds, :generos)
    analise_por_grupo(ds, :cidades)
    analise_por_grupo(ds, :nivel_educacao)
    analise_por_grupo(ds, :tipo_emprego)
    analise_por_grupo(ds, :estado_civil)

    # --- Faixa Etária ---
    analise_faixa_etaria(ds)

    # --- Correlações ---
    analise_correlacoes(ds)

    # --- Gastos Detalhados ---
    analise_gastos_detalhada(ds)

    # --- Perfil de Risco ---
    analise_perfil_risco(ds)

    # --- Top N ---
    top_n_analise(ds, n=10)

    # --- Relatório ---
    salvar_relatorio(ds)

    println("\n" * "=" ^ 60)
    println("  ANÁLISE CONCLUÍDA COM SUCESSO!")
    println("  Arquivos gerados:")
    println("    - relatorio_dados.txt")
    println("=" ^ 60)
    println()
end

main()
