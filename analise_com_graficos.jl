# Análise de Dados com Gráficos em Julia
# Versão com visualizações usando bibliotecas padrão + gráficos ASCII

using Random
using Statistics
using Printf
using Dates

println("🚀 Análise de Dados com Gráficos em Julia")
println("=" ^ 50)

# Configuração
Random.seed!(42)

# Gerar dados de exemplo
function gerar_dados_exemplo(n::Int = 1000)
    println("📊 Gerando dados de exemplo...")
    
    # Dados demográficos
    idades = rand(18:80, n)
    generos = rand(["Masculino", "Feminino"], n)
    cidades = rand(["São Paulo", "Rio de Janeiro", "Brasília", "Salvador", "Belo Horizonte"], n)
    
    # Dados financeiros
    salarios = round.(randn(n) .* 2000 .+ 5000, digits=2)
    salarios = max.(salarios, 1000)
    
    # Dados de consumo
    gastos_alimentacao = round.(salarios .* rand(0.1:0.01:0.3, n), digits=2)
    gastos_transporte = round.(salarios .* rand(0.05:0.01:0.2, n), digits=2)
    gastos_lazer = round.(salarios .* rand(0.02:0.01:0.15, n), digits=2)
    
    # Score de crédito
    scores = round.(randn(n) .* 100 .+ 600, digits=0)
    scores = clamp.(scores, 300, 850)
    
    println("✅ Dataset criado com $(n) registros")
    return idades, generos, cidades, salarios, gastos_alimentacao, gastos_transporte, gastos_lazer, scores
end

# Gráfico de barras ASCII
function grafico_barras_ascii(dados_dict, titulo, largura_max::Int = 50)
    println("\n📊 $(titulo)")
    println("=" ^ length(titulo))
    
    # Encontrar valor máximo para normalização
    max_val = maximum(values(dados_dict))
    
    # Ordenar por valor
    items = collect(dados_dict)
    sort!(items, by=x->x[2], rev=true)
    
    for (label, valor) in items
        # Normalizar para largura máxima
        bar_length = round(Int, valor / max_val * largura_max)
        bar = "█" ^ bar_length
        
        # Formatar valor
        if valor < 1000
            valor_str = "$(round(Int, valor))"
        else
            valor_str = "$(round(valor/1000, digits=1))k"
        end
        
        println("$(rpad(label, 15)) │$(bar)│ $(valor_str)")
    end
end

# Gráfico de dispersão ASCII
function grafico_dispersao_ascii(x_vals, y_vals, titulo, largura::Int = 60, altura::Int = 20)
    println("\n📈 $(titulo)")
    println("=" ^ length(titulo))
    
    # Normalizar dados para o grid
    x_min, x_max = minimum(x_vals), maximum(x_vals)
    y_min, y_max = minimum(y_vals), maximum(y_vals)
    
    # Criar grid vazio
    grid = fill(' ', altura, largura)
    
    # Plotar pontos
    for (x, y) in zip(x_vals, y_vals)
        # Normalizar coordenadas
        x_norm = round(Int, (x - x_min) / (x_max - x_min) * (largura - 1)) + 1
        y_norm = altura - round(Int, (y - y_min) / (y_max - y_min) * (altura - 1))
        
        if 1 <= x_norm <= largura && 1 <= y_norm <= altura
            grid[y_norm, x_norm] = '•'
        end
    end
    
    # Imprimir grid
    for i in 1:altura
        println(join(grid[i, :]))
    end
    
    # Imprimir eixos
    println("└" ^ largura)
    println("$(round(x_min, digits=1))" * " " ^ (largura - 10) * "$(round(x_max, digits=1))")
    println("↑ $(round(y_max, digits=1))")
end

# Histograma ASCII melhorado
function histograma_ascii(dados, titulo, bins::Int = 15, largura_max::Int = 50)
    println("\n📊 $(titulo)")
    println("=" ^ length(titulo))
    
    min_val, max_val = minimum(dados), maximum(dados)
    bin_width = (max_val - min_val) / bins
    
    # Contar valores em cada bin
    counts = zeros(Int, bins)
    for valor in dados
        bin = min(max(1, floor(Int, (valor - min_val) / bin_width) + 1), bins)
        counts[bin] += 1
    end
    
    max_count = maximum(counts)
    
    for i in 1:bins
        bin_start = min_val + (i-1) * bin_width
        bin_end = min_val + i * bin_width
        
        # Normalizar para largura máxima
        bar_length = round(Int, counts[i] / max_count * largura_max)
        bar = "█" ^ bar_length
        
        @printf("[%6.1f - %6.1f) │%s│ %3d\n", bin_start, bin_end, bar, counts[i])
    end
end

# Gráfico de pizza ASCII
function grafico_pizza_ascii(dados_dict, titulo)
    println("\n🥧 $(titulo)")
    println("=" ^ length(titulo))
    
    total = sum(values(dados_dict))
    
    # Calcular porcentagens e ângulos
    porcentagens = Dict()
    for (label, valor) in dados_dict
        porcentagens[label] = valor / total * 100
    end
    
    # Ordenar por valor
    items = collect(porcentagens)
    sort!(items, by=x->x[2], rev=true)
    
    # Criar representação visual simples
    symbols = ['█', '▓', '▒', '░', '▪', '▫', '●', '○', '■', '□']
    
    for (i, (label, pct)) in enumerate(items)
        symbol = symbols[mod1(i, length(symbols))]
        println("$(symbol) $(rpad(label, 15)) : $(round(pct, digits=1))% ($(round(Int, dados_dict[label])))")
    end
    
    # Pizza visual simplificada
    println("\n" * " " ^ 10 * "─")
    for i in 1:3
        linha = ""
        for (j, (label, pct)) in enumerate(items)
            num_chars = max(1, round(Int, pct / 100 * 3))
            symbol = symbols[mod1(j, length(symbols))]
            if num_chars > 0
                linha *= string(symbol) ^ num_chars
            end
        end
        if length(linha) > 0
            println(" " ^ 10 * "│" * linha[1:min(20, length(linha))] * "│")
        else
            println(" " ^ 10 * "│                    │")
        end
    end
    println(" " ^ 10 * "─")
end

# Análise estatística completa
function analise_completa(idades, generos, cidades, salarios, gastos_alimentacao, gastos_transporte, gastos_lazer, scores)
    println("\n📈 Análise Estatística Completa")
    println("=" ^ 50)
    
    # Estatísticas básicas
    println("\n📋 Estatísticas Descritivas:")
    println("Idade - Média: $(round(mean(idades), digits=1)), Mediana: $(median(idades)), DP: $(round(std(idades), digits=1))")
    println("Salário - Média: R\$ $(round(mean(salarios), digits=2)), Mediana: R\$ $(round(median(salarios), digits=2))")
    println("Score - Média: $(round(mean(scores), digits=0)), Mediana: $(median(scores))")
    
    # Correlações
    println("\n🔗 Correlações:")
    println("Salário vs Score: $(round(cor(salarios, scores), digits=3))")
    println("Idade vs Salário: $(round(cor(idades, salarios), digits=3))")
    println("Gastos Totais vs Salário: $(round(cor(gastos_alimentacao .+ gastos_transporte .+ gastos_lazer, salarios), digits=3))")
    
    # Análise por gênero
    println("\n👥 Análise por Gênero:")
    for genero in unique(generos)
        indices = findall(g -> g == genero, generos)
        println("$(genero): $(length(indices)) pessoas")
        println("  Salário médio: R\$ $(round(mean(salarios[indices]), digits=2))")
        println("  Score médio: $(round(mean(scores[indices]), digits=0))")
    end
    
    # Análise por cidade
    println("\n🏙️ Análise por Cidade:")
    for cidade in unique(cidades)
        indices = findall(c -> c == cidade, cidades)
        println("$(cidade): $(length(indices)) pessoas")
        println("  Salário médio: R\$ $(round(mean(salarios[indices]), digits=2))")
        println("  Score médio: $(round(mean(scores[indices]), digits=0))")
    end
end

# Criar todos os gráficos
function criar_visualizacoes(idades, generos, cidades, salarios, gastos_alimentacao, gastos_transporte, gastos_lazer, scores)
    println("\n🎨 Criando Visualizações...")
    
    # 1. Histograma de idades
    histograma_ascii(idades, "Distribuição de Idades")
    
    # 2. Histograma de salários
    histograma_ascii(salarios, "Distribuição de Salários")
    
    # 3. Histograma de scores
    histograma_ascii(scores, "Distribuição de Scores de Crédito")
    
    # 4. Gráfico de barras - distribuição por gênero
    genero_counts = Dict()
    for g in generos
        genero_counts[g] = get(genero_counts, g, 0) + 1
    end
    grafico_barras_ascii(genero_counts, "Distribuição por Gênero")
    
    # 5. Gráfico de barras - distribuição por cidade
    cidade_counts = Dict()
    for c in cidades
        cidade_counts[c] = get(cidade_counts, c, 0) + 1
    end
    grafico_barras_ascii(cidade_counts, "Distribuição por Cidade")
    
    # 6. Gráfico de dispersão - Salário vs Score
    amostra_indices = rand(1:length(salarios), min(100, length(salarios)))
    grafico_dispersao_ascii(salarios[amostra_indices], scores[amostra_indices], "Salário vs Score de Crédito (amostra)")
    
    # 7. Gráfico de barras - gastos médios por categoria
    gastos_medios = Dict(
        "Alimentação" => mean(gastos_alimentacao),
        "Transporte" => mean(gastos_transporte),
        "Lazer" => mean(gastos_lazer)
    )
    grafico_barras_ascii(gastos_medios, "Gastos Médios por Categoria")
    
    # 8. Gráfico de dispersão - Idade vs Salário
    grafico_dispersao_ascii(idades[amostra_indices], salarios[amostra_indices], "Idade vs Salário (amostra)")
    
    println("✅ Visualizações criadas com sucesso!")
end

# Salvar resultados em arquivo
function salvar_resultados_texto(idades, generos, cidades, salarios, gastos_alimentacao, gastos_transporte, gastos_lazer, scores)
    println("\n💾 Salvando resultados em arquivo...")
    
    open("relatorio_completo.txt", "w") do io
        write(io, "RELATÓRIO COMPLETO DE ANÁLISE DE DADOS\n")
        write(io, "=" ^ 50 * "\n\n")
        write(io, "Data: $(Dates.now())\n\n")
        
        write(io, "ESTATÍSTICAS GERAIS:\n")
        write(io, "Total de registros: $(length(idades))\n")
        write(io, "Idade média: $(round(mean(idades), digits=1)) anos\n")
        write(io, "Salário médio: R\$ $(round(mean(salarios), digits=2))\n")
        write(io, "Score médio: $(round(mean(scores), digits=0))\n\n")
        
        write(io, "CORRELAÇÕES:\n")
        write(io, "Salário vs Score: $(round(cor(salarios, scores), digits=3))\n")
        write(io, "Idade vs Salário: $(round(cor(idades, salarios), digits=3))\n")
        write(io, "Gastos vs Salário: $(round(cor(gastos_alimentacao .+ gastos_transporte .+ gastos_lazer, salarios), digits=3))\n\n")
        
        write(io, "DISTRIBUIÇÃO POR GÊNERO:\n")
        genero_counts = Dict()
        for g in generos
            genero_counts[g] = get(genero_counts, g, 0) + 1
        end
        for (genero, count) in genero_counts
            percentual = round(count / length(generos) * 100, digits=1)
            write(io, "$(genero): $(count) ($(percentual)%)\n")
        end
        
        write(io, "\nDISTRIBUIÇÃO POR CIDADE:\n")
        cidade_counts = Dict()
        for c in cidades
            cidade_counts[c] = get(cidade_counts, c, 0) + 1
        end
        for (cidade, count) in cidade_counts
            percentual = round(count / length(cidades) * 100, digits=1)
            write(io, "$(cidade): $(count) ($(percentual)%)\n")
        end
        
        write(io, "\nGASTOS MÉDIOS:\n")
        write(io, "Alimentação: R\$ $(round(mean(gastos_alimentacao), digits=2))\n")
        write(io, "Transporte: R\$ $(round(mean(gastos_transporte), digits=2))\n")
        write(io, "Lazer: R\$ $(round(mean(gastos_lazer), digits=2))\n")
        write(io, "Total: R\$ $(round(mean(gastos_alimentacao .+ gastos_transporte .+ gastos_lazer), digits=2))\n")
    end
    
    println("✅ Relatório salvo como 'relatorio_completo.txt'")
end

# Função principal
function main()
    println("🎯 Análise de Dados com Gráficos em Julia")
    println("Data: $(Dates.now())")
    
    # Gerar dados
    idades, generos, cidades, salarios, gastos_alimentacao, gastos_transporte, gastos_lazer, scores = gerar_dados_exemplo(1000)
    
    # Análise completa
    analise_completa(idades, generos, cidades, salarios, gastos_alimentacao, gastos_transporte, gastos_lazer, scores)
    
    # Criar visualizações
    criar_visualizacoes(idades, generos, cidades, salarios, gastos_alimentacao, gastos_transporte, gastos_lazer, scores)
    
    # Salvar resultados
    salvar_resultados_texto(idades, generos, cidades, salarios, gastos_alimentacao, gastos_transporte, gastos_lazer, scores)
    
    println("\n🎉 Análise com gráficos concluída com sucesso!")
    println("📁 Arquivos gerados:")
    println("   - relatorio_completo.txt")
    println("   - Gráficos ASCII no terminal")
end

# Executar análise
main()
