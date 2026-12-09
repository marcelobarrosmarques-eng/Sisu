# Sisu 2021–2025 — base consolidada

Arquivo: `sisu_2021_2025_consolidado.csv` (240.348 linhas + cabeçalho, ~107 MB)

Fonte: as 5 planilhas do Portal Sisu nesta pasta (2021-1, 2022-1, 2023-1, 2024, 2025), aba de dados de cada uma.

**Formato:** CSV UTF-8 com BOM, separador `;`, decimal com vírgula. Abre direto no Excel em português. Textos que contêm `;` estão entre aspas.

## Colunas

| Coluna | Descrição |
|---|---|
| ANO | Ano da edição |
| EDICAO | Edição no formato `AAAA-N` (todas as desta base são a 1ª edição) |
| CO_IES, NO_IES, SG_IES | Código, nome e sigla da instituição (e-MEC) |
| DS_ORGANIZACAO_ACADEMICA | Universidade, Instituto Federal, CEFET, Faculdade, Centro Universitário |
| DS_CATEGORIA_ADM | Pública Federal / Estadual / Municipal |
| NO_CAMPUS, NO_MUNICIPIO_CAMPUS, SG_UF_CAMPUS, DS_REGIAO_CAMPUS | Localização do campus |
| CO_IES_CURSO, NO_CURSO, DS_GRAU, DS_TURNO | Curso (e-MEC), grau e turno |
| TP_MOD_CONCORRENCIA | Letra da modalidade: **A** ampla concorrência, **L** Lei de Cotas, **V** ação afirmativa própria (reserva de vagas), **B** ação afirmativa própria (bônus) |
| DS_TP_MOD_CONCORRENCIA | Descrição por extenso da letra acima |
| TIPO_CONCORRENCIA | Subtipo. Para A/V/B: `AC`/`V`/`B` em todos os anos. Para cotas (L), só existe a partir de 2024 (LB_PPI, LI_PCD etc.); **vazio em 2021–2023** |
| DS_MOD_CONCORRENCIA | Texto da modalidade como publicado |
| NU_PERCENTUAL_BONUS | Percentual de bônus (0 quando não há) |
| QT_VAGAS | Vagas da modalidade (`QT_VAGAS_CONCORRENCIA` até 2023, `QT_VAGAS_OFERTADAS` em 2024–2025) |
| NU_NOTACORTE | Nota de corte da chamada regular, com 2 casas decimais. **Vazio = sem nota de corte** |
| QT_INSCRICAO | Inscrições na modalidade |

Chave de uma linha: `EDICAO + CO_IES_CURSO + DS_TURNO + DS_MOD_CONCORRENCIA (+ TIPO_CONCORRENCIA)`. O código do curso sozinho **não** é único.

## Padronizações aplicadas

- Nomes de colunas unificados entre os anos (ano/edição, vagas e modalidade).
- Modalidade por extenso (2021–2022) convertida para a letra usada a partir de 2023.
- Espaços no início/fim e espaços duplos removidos em todos os textos (ex.: `"UFAPE "` → `UFAPE`, `"CIÊNCIAS BIOLÓGICAS "` → `CIÊNCIAS BIOLÓGICAS`).
- Nota de corte `0` (2021, 2022, 2025) e vazia (2023, 2024) → ambas **vazias**.
- Inscrição vazia (8.156 linhas de 2023) → `0`, como nos demais anos.
- Notas arredondadas para 2 casas (removendo resíduos como `556.44000000000005`).

## Cuidados ao analisar

- **Linhas B (bônus)** têm 0 vagas e repetem a nota da ampla concorrência do mesmo curso: elas disputam as vagas de AC. Não some como oferta adicional.
- **Inscrições de 2025** (6,3 milhões) estão numa escala ~2,6× maior que nos outros anos, com vagas estáveis. Provável mudança de método de contagem: não compare diretamente com 2021–2024.
- **23 linhas de 2024** (modalidade V, IF Sertão-PE e IFBA) vêm sem número de vagas no original; ficaram vazias.
- Nomes de curso e campus podem variar de grafia entre anos (ex.: campus de Macaé da UFRJ). Para séries históricas, prefira `CO_IES_CURSO` + turno.
- Os nomes de curso foram mantidos como publicados (sem correção ortográfica).

## Totais por edição (conferidos contra os originais)

| Edição | Linhas | Vagas | Inscrições | Linhas com nota | Nota média |
|---|---|---|---|---|---|
| 2021-1 | 37.594 | 206.609 | 2.413.686 | 31.001 | 599,85 |
| 2022-1 | 42.281 | 221.790 | 2.032.674 | 31.752 | 595,36 |
| 2023-1 | 44.326 | 226.349 | 2.062.815 | 33.636 | 601,63 |
| 2024-1 | 57.944 | 264.181 | 2.427.929 | 37.219 | 603,22 |
| 2025-1 | 58.203 | 261.779 | 6.342.684 | 38.319 | 590,13 |
