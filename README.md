# Knowledge Engine - Sistema de Busca em Lógica de Primeira Ordem

## Contexto do Projeto

Este projeto implementa uma base de conhecimento em Prolog para análise de dados de desempenho acadêmico. O objetivo é aplicar conceitos de Lógica de Primeira Ordem através de predicados e consultas em Prolog, conforme especificado na disciplina de Lógica e Matemática Discreta.

## Dataset Escolhido

Utilizei um dataset de desempenho de alunos com 500 registros. As 7 colunas selecionadas foram:

- student_id: Identificador do aluno
- study_hours_per_week: Horas de estudo por semana
- attendance_rate: Taxa de frequência em percentual
- parent_education: Nível educacional dos pais
- previous_score: Nota em avaliação anterior
- final_score: Nota final
- passed: Aprovado ou não

A escolha se baseou na possibilidade de realizar análises tanto com dados numéricos quanto categóricos, permitindo desde filtros simples até agregações mais complexas.

## Como Rodar o Projeto

### 1. Gerar a Base de Conhecimento

```
python3 src/gerar_kb.py
```

Este script lê o CSV, normaliza os dados (converte para minúsculas, remove acentos) e gera os 500 predicados Prolog no arquivo prolog/base_conhecimento.pl.

### 2. Testar no SWISH

Acesse https://swish.swi-prolog.org/ e:

1. Crie um novo notebook
2. Copie o conteúdo de prolog/full_knowledge_base.pl para a seção "Program"
3. Execute as queries na seção "Query"

### 3. Estrutura de Arquivos

```
projeto/
├── data/
│   └── student_performance.csv          (500 registros)
├── src/
│   └── gerar_kb.py                      (Script ETL em Python)
├── prolog/
│   ├── base_conhecimento.pl             (500 predicados aluno/7)
│   ├── consultas.pl                     (Predicados auxiliares)
│   └── full_knowledge_base.pl           (Arquivo combinado)
├── EXEMPLOS_QUERIES.txt                 (Exemplos das 3 queries)
└── README.md
```

## As 3 Perguntas do Projeto

### Pergunta 1: Alunos Aprovados

Pergunta: Quais alunos foram aprovados e qual sua nota final?

Tipo: Simples (filtro direto)

Query:
```
?- aprovado(Id), aluno(Id, _, _, _, _, NotaFinal, _), 
   write(Id), write(' - '), write(NotaFinal), nl, fail.
?- true.
```

O que faz: Lista todos os alunos com passed = yes, mostrando seu ID e nota final.

Resultado esperado: Cerca de 260-280 alunos aprovados

---

### Pergunta 2: Alunos Dedicados mas Reprovados

Pergunta: Quais alunos estudaram bastante (>= 15h), têm boa frequência (>= 80%), mas mesmo assim não foram aprovados?

Tipo: Média (composição de regras)

Query:
```
?- estudioso(Id), frequente(Id), reprovado(Id), 
   aluno(Id, Horas, Frequencia, _, NotaAnterior, NotaFinal, _),
   write('ID: '), write(Id), write(' | '),
   write('Horas: '), write(Horas), write(' | '),
   write('Freq: '), write(Frequencia), write('% | '),
   write('Nota Anterior: '), write(NotaAnterior), write(' | '),
   write('Nota Final: '), write(NotaFinal), nl,
   fail.
?- true.
```

O que faz: Combina três predicados auxiliares para encontrar casos onde há dedicação mas ainda assim houve reprovação.

Predicados utilizados:
- estudioso(Id): Horas de estudo >= 15
- frequente(Id): Frequência >= 80%
- reprovado(Id): Passou = no

Resultado esperado: Aproximadamente 8-15 alunos

---

### Pergunta 3: Ranking e Estatísticas de Aprovação

Pergunta: Qual o ranking de alunos por nota final? Quantos foram aprovados em cada nível de educação dos pais?

Tipo: Sofisticada (agregação e ordenação)

Query 3A - Ranking:

```
?- ranking_alunos_por_nota(Tabela), 
   write('RANKING DE ALUNOS'), nl,
   forall(member(Nota-Id, Tabela), 
          (write(Id), write(' -> '), write(Nota), nl)).
```

O que faz: Usa setof/3 para agregar e ordenar, depois reverse/2 para inverter a ordem.

Predicado utilizado:
```
ranking_alunos_por_nota(Tabela) :-
    setof(Nota-Id, Horas^Freq^Edu^NotaAnt^Passou^
          aluno(Id, Horas, Freq, Edu, NotaAnt, Nota, Passou), Lista),
    reverse(Lista, Tabela).
```

Resultado esperado: Lista de 500 alunos ordenados de maior para menor nota

Query 3B - Aprovação por Educação dos Pais:

```
?- findall(Edu, aluno(_, _, _, Edu, _, _, _), AllEdu),
   list_to_set(AllEdu, Educacoes),
   forall(member(Edu, Educacoes),
          (findall(Id, (aluno(Id, _, _, Edu, _, _, yes)), Aprovados),
           length(Aprovados, Total),
           write('Educacao: '), write(Edu), 
           write(' -> Aprovados: '), write(Total), nl)).
```

O que faz: Agrupa alunos por educação dos pais e conta quantos foram aprovados em cada grupo.

Resultado esperado: 5 níveis (none, high_school, bachelor, master, phd) com seus totais

---

## Predicados Auxiliares

Foram criados vários predicados auxiliares para análise:

- estudioso/1: Aluno estuda >= 15h/semana
- frequente/1: Frequência >= 80%
- bom_desempenho/1: Nota final >= 60
- alto_desempenho/1: Nota final >= 70
- aprovado/1: Passou = yes
- reprovado/1: Passou = no
- progrediu/1: Nota final > nota anterior
- retrocedeu/1: Nota final < nota anterior
- ranking_alunos_por_nota/1: Ranking ordenado (descendente)

## Pipeline ETL (Python)

O script src/gerar_kb.py realiza:

1. Leitura do CSV
2. Normalização dos dados:
   - Conversão para minúsculas
   - Remoção de acentos
   - Substituição de espaços por underscores
3. Geração de 500 predicados

Exemplo de transformação:
```
Input:  STU0001, 25, 63.8, Bachelor, 41, 67, Yes
Output: aluno(STU0001, 25, 63.8, bachelor, 41, 67, yes).
```

## Conceitos Prolog Aplicados

- Pattern matching e unificação
- Backtracking e busca
- Agregações com findall/3 e setof/3
- Ordenação com reverse/2
- Existenciais com ^ em agregações
- Operadores lógicos (AND, OR)
- Aritmética e comparações
- Manipulação de listas

## Como a Lógica de Primeira Ordem foi Aplicada

A base fundamenta-se em Lógica de Primeira Ordem através de:

1. **Predicados como Relações**: Cada predicado represent uma relação. Por exemplo, aluno(Id, Horas, Freq, Edu, NotaAnt, NotaFinal, Passou) define uma relação entre 7 argumentos.

2. **Quantificadores Implícitos**: 
   - Uma query como "?- aprovado(Id)" é equivalente a "existe um Id tal que aprovado(Id) é verdadeiro".
   - O backtracking do Prolog efetivamente itera sobre todas as soluções (quantificação universal implícita).

3. **Composição de Predicados**: As queries combinam múltiplos predicados usando operadores lógicos:
   - "?- estudioso(Id), frequente(Id), reprovado(Id)" é a conjunção: estudioso(Id) ∧ frequente(Id) ∧ reprovado(Id)
   - Esta consulta busca solutions que satisfazem todas as três condições simultaneamente.

4. **Definições Recursivas e Dedutivas**: Os predicados auxiliares em consultas.pl definem regras dedutivas:
   - "estudioso(Id) :- aluno(Id, Horas, _, _, _, _, _), Horas >= 15."
   - Isto define: um aluno é estudioso se suas horas de estudo são maiores ou iguais a 15.

5. **Agregações com Existenciais**: O operador ^ (existencial) em "setof(Nota-Id, Horas^Freq^Edu^NotaAnt^Passou^aluno(...), Lista)" indica variáveis que não são chaves da agregação:
   - Isto é equivalente a ∃Horas,Freq,Edu,NotaAnt,Passou: aluno(Id, Horas, Freq, Edu, NotaAnt, Nota, Passou)
   - O resultado agrupa por Nota e Id, ignorando as demais variáveis.

## Validação

A base foi validada através de:
- Carregamento sem erros no SWISH
- Execução das 3 queries com resultados esperados
- Verificação de sintaxe Prolog
- Contagem correta de predicados (500)

