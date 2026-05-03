% ============================================================================
% PREDICADOS AUXILIARES - Definição de regras para análise de desempenho
% ============================================================================

% Predicado 1: estudioso/1
% Um aluno é estudioso se estuda >= 15 horas por semana
estudioso(Id) :-
    aluno(Id, Horas, _, _, _, _, _),
    Horas >= 15.


% Predicado 2: frequente/1
% Um aluno é frequente se tem frequência >= 80%
frequente(Id) :-
    aluno(Id, _, Frequencia, _, _, _, _),
    Frequencia >= 80.


% Predicado 3: bom_desempenho/1
% Um aluno tem bom desempenho se nota final >= 60
bom_desempenho(Id) :-
    aluno(Id, _, _, _, _, NotaFinal, _),
    NotaFinal >= 60.


% Predicado 4: aprovado/1
% Um aluno é aprovado se passou = yes
aprovado(Id) :-
    aluno(Id, _, _, _, _, _, yes).


% Predicado 5: reprovado/1
% Um aluno é reprovado se passou = no
reprovado(Id) :-
    aluno(Id, _, _, _, _, _, no).


% Predicado 6: alto_desempenho/1
% Um aluno tem alto desempenho se nota final >= 70
alto_desempenho(Id) :-
    aluno(Id, _, _, _, _, NotaFinal, _),
    NotaFinal >= 70.


% Predicado 7: risco_reprovacao/1
% Um aluno está em risco se estuda < 10 horas E frequência < 70%
risco_reprovacao(Id) :-
    aluno(Id, Horas, Frequencia, _, _, _, _),
    Horas < 10,
    Frequencia < 70.


% Predicado 8: progrediu/1
% Um aluno progrediu se nota final > nota anterior
progrediu(Id) :-
    aluno(Id, _, _, _, NotaAnt, NotaFinal, _),
    NotaFinal > NotaAnt.


% Predicado 9: retrocedeu/1
% Um aluno retrocedeu se nota final < nota anterior
retrocedeu(Id) :-
    aluno(Id, _, _, _, NotaAnt, NotaFinal, _),
    NotaFinal < NotaAnt.


% Predicado 10: educacao_alta_dos_pais/1
% Pais com educação alta têm nível Master ou PhD
educacao_alta_dos_pais(Id) :-
    aluno(Id, _, _, EduPais, _, _, _),
    (EduPais = master ; EduPais = phd).

% ============================================================================
% PREDICADOS SOFISTICADOS - Agregações e Ordenações
% ============================================================================

% Predicado: total_por_categoria_educacao/2
% Conta quantos alunos foram aprovados por nível de educação dos pais
total_por_categoria_educacao(Educacao, Total) :-
    aluno(_, _, _, Educacao, _, _, _),
    findall(Id, (aluno(Id, _, _, Educacao, _, _, yes)), Lista),
    length(Lista, Total).


% Predicado: ranking_alunos_por_nota/1
% Ordena todos os alunos por nota final (decrescente)
ranking_alunos_por_nota(Tabela) :-
    setof(Nota-Id, Horas^Freq^Edu^NotaAnt^Passou^aluno(Id, Horas, Freq, Edu, NotaAnt, Nota, Passou), Lista),
    reverse(Lista, Tabela).


% Predicado: alunos_por_educacao_pais/2
% Lista todos os alunos agrupados por nível de educação dos pais
alunos_por_educacao_pais(Educacao, Alunos) :-
    findall(Id, aluno(Id, _, _, Educacao, _, _, _), Alunos).


% Predicado: taxa_aprovacao/2
% Calcula a taxa de aprovação para cada nível de educação dos pais
taxa_aprovacao(Educacao, Taxa) :-
    findall(Id, aluno(Id, _, _, Educacao, _, _, _), Total),
    findall(Id, (aluno(Id, _, _, Educacao, _, _, yes)), Aprovados),
    length(Total, TotalCount),
    length(Aprovados, AprovadosCount),
    TotalCount > 0,
    Taxa is (AprovadosCount / TotalCount) * 100.


% Predicado: media_notas_por_educacao/2
% Calcula a média de notas finais por educação dos pais
media_notas_por_educacao(Educacao, Media) :-
    findall(Nota, aluno(_, _, _, Educacao, _, Nota, _), Notas),
    Notas \= [],
    sum_list(Notas, Soma),
    length(Notas, Total),
    Media is Soma / Total.


% Predicado: alunos_paradoxo/1
% Alunos que estudaram muito (>= 20h), frequência alta (>= 90%), mas não passaram
% Isso representa casos paradoxais onde não há aprovação esperada
alunos_paradoxo(Id) :-
    aluno(Id, Horas, Frequencia, _, _, _, no),
    Horas >= 20,
    Frequencia >= 90.

