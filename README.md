# Sisu 2021–2025: inscrições e notas de corte

Dados públicos do Sisu (1ª edição de 2021 a 2025) consolidados numa base única, com um site para candidatos compararem a própria nota com as notas de corte.

Projeto independente, sem vínculo com o MEC. Notas de corte passadas não garantem o resultado de uma nova edição.

## O que tem aqui

| Caminho | Conteúdo |
|---|---|
| `portal-sisu-*.xlsx` | Planilhas originais do Portal Sisu (uma por ano), com dicionário de dados |
| `sisu_2021_2025_consolidado.zip` | Base consolidada e padronizada (CSV de ~103 MB, 240.348 linhas). Extraia antes de usar |
| `sisu_2021_2025_consolidado_LEIAME.md` | Dicionário da base consolidada, padronizações aplicadas e cuidados de análise |
| `docs/index.html` | Site "Onde sua nota teria passado no Sisu": simulador por nota, filtros, análises e panorama. Arquivo único, com os dados embutidos; abre direto no navegador |
| `painel_dados/` | Agregados por ano, região, modalidade, curso e instituição (TSV) |
| `scripts/` | Scripts Perl que geram tudo a partir das planilhas |

## Usar o site

Online: https://marcelobarrosmarques-eng.github.io/Sisu/ (GitHub Pages, servido da pasta `docs/`).

Ou abra `docs/index.html` no navegador. Não precisa de servidor nem de internet, só para as fontes tipográficas.

## Refazer os dados

Os scripts usam só Perl (o do Git for Windows serve). As planilhas `.xlsx` são arquivos zip.

1. Extraia cada `.xlsx` numa pasta e converta a aba de dados (`sheet2`) em TSV:
   `perl scripts/x2tsv.pl <pasta_extraida> sheet2 > <ano>.tsv`
2. Consolide os anos, em ordem, num CSV padronizado:
   `perl scripts/consolidar.pl sisu_2021_2025_consolidado.csv 2021.tsv 2022.tsv 2023.tsv 2024.tsv 2025.tsv`
3. Gere os agregados do painel:
   `perl scripts/agregar.pl sisu_2021_2025_consolidado.csv painel_dados`
4. Gere os dados do site (`ofertas.json`) e embuta-os em `docs/index.html`, no bloco `<script id="dados-ofertas">`; o resumo vai no bloco `dados-resumo`:
   `perl scripts/site_dados.pl sisu_2021_2025_consolidado.csv <pasta_saida>`

`scripts/stats.pl` imprime estatísticas e checagens de qualidade por ano a partir dos TSV.

## Cuidados principais

- As inscrições de 2025 estão numa escala cerca de 2,6 vezes maior que nos anos anteriores, com vagas estáveis: provável mudança de contagem.
- Linhas da modalidade bônus têm 0 vagas e repetem a nota da ampla concorrência.
- Subtipos de cotas (LB_PPI, LI_EP etc.) só existem a partir de 2024.

Detalhes no LEIAME da base consolidada.

## Fonte

Portal Sisu, Ministério da Educação: planilhas de inscrições e notas de corte de cada edição.
