# Analise de Dados Avancada em Julia

Projeto profissional de analise de dados em Julia com estatistica avancada, machine learning, series temporais e visualizacoes ASCII.

## Sobre o Projeto

Este projeto realiza uma analise exploratoria completa de dados de vendas de uma empresa brasileira, cobrindo:

- **Estatistica Descritiva**: Media, mediana, desvio padrao, assimetria, curtose
- **Analise de Correlacao**: Matriz de Pearson com classificacao de intensidade
- **Regressao Linear**: Minimos quadrados com R2, teste t e interpretacao
- **Clustering (K-Means)**: Segmentacao de clientes por comportamento
- **Series Temporais**: Tendencia, sazonalidade e media movel
- **Testes de Hipoteses**: Teste t de Welch e teste de correlacao
- **Deteccao de Outliers**: Metodo IQR com limites automaticos
- **Visualizacoes ASCII**: Histogramas, box plots, heatmaps, graficos de linha

**Zero dependencias externas** - usa apenas bibliotecas padrao do Julia!

## Estrutura do Projeto

```
julia-data-analysis/
├── src/
│   ├── main.jl                 # Script principal (executa tudo)
│   ├── analise_avancada.jl     # Modulos de analise completos
│   ├── visualizacoes.jl        # Visualizacoes ASCII avancadas
│   └── demo_visualizacoes.jl   # Demo das visualizacoes
├── dados/
│   └── vendas_dataset.csv      # Dataset gerado (apos execucao)
├── resultados/
│   └── relatorio_analise.txt   # Relatorio executivo (apos execucao)
├── analise_com_graficos.jl     # Script original (basico)
├── Project.toml                # Metadados do projeto
├── LICENSE                     # Licenca MIT
└── README.md
```

## Pre-requisitos

- Julia 1.8 ou superior

## Como Executar

### Analise completa (recomendado)
```bash
cd julia-data-analysis
julia src/analise_avancada.jl
```

### Demo de visualizacoes
```bash
julia src/demo_visualizacoes.jl
```

### Script original (basico)
```bash
julia analise_com_graficos.jl
```

## Modulos de Analise

### 1. Estatisticas Descritivas
Calcula todas as metricas fundamentais: media, mediana, desvio padrao, variancia, quartis, IQR, coeficiente de variacao, assimetria e curtose.

### 2. Deteccao de Outliers
Identifica valores anomalos usando o metodo IQR (Interquartile Range) com limites Q1 - 1.5*IQR e Q3 + 1.5*IQR.

### 3. Matriz de Correlacao
Calcula correlacoes de Pearson entre todas as variaveis numericas e classifica a intensidade (forte, moderada, fraca).

### 4. Regressao Linear
Implementacao manual de regressao linear por minimos quadrados com:
- Coeficientes (intercepto e inclinacao)
- R2 e R2 ajustado
- Erro padrao e estatistica t
- Interpretacao automatica

### 5. Analise de Clusters (K-Means)
Algoritmo K-Means implementado do zero com:
- Inicializacao aleatoria de centroides
- Convergencia por iteracao
- Perfil detalhado de cada cluster
- Calculo de inercia

### 6. Series Temporais
- Agregacao mensal de receita
- Calculo de tendencia linear
- Media movel de 3 periodos
- Visualizacao de evolucao temporal

### 7. Testes de Hipoteses
- Teste t de Welch para amostras independentes
- Teste de significancia de correlacao
- Calculo de graus de liberdade (Welch-Satterthwaite)

### 8. Visualizacoes ASCII
Modulo completo de graficos no terminal:
- Histogramas com gradiente
- Box plots com outliers
- Heatmaps de correlacao
- Graficos de linhas (series temporais)
- Dashboard de KPIs

## Exemplo de Saida

```
╔══════════════════════════════════════════════════════════════╗
║  Estatisticas: Receita (R$)                                 ║
╠══════════════════════════════════════════════════════════════╣
║  N (observacoes)   :       2000                             ║
║  Media             :    8542.35                             ║
║  Mediana           :    7891.20                             ║
║  Desvio Padrao     :    4521.67                             ║
║  Coef. Variacao    :    52.93%                              ║
╚══════════════════════════════════════════════════════════════╝
```

## Arquivos Gerados

Apos executar a analise:
- `dados/vendas_dataset.csv` - Dataset completo com 2000 registros
- `resultados/relatorio_analise.txt` - Relatorio executivo em texto

## Tecnologias

- **Julia 1.8+** - Linguagem de programacao
- **Bibliotecas padrao**: Random, Statistics, Printf, Dates, LinearAlgebra
- **Algoritmos**: Regressao Linear, K-Means, Testes Estatisticos
- **Visualizacao**: ASCII art profissional sem dependencias

## Contato

- **GitHub:** @Diogoprogramador

---

Projeto educacional demonstrando capacidades de analise de dados e ciencia de dados em Julia puro.
