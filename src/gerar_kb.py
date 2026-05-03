#!/usr/bin/env python3
"""
Script ETL para gerar base de conhecimento Prolog a partir do dataset de desempenho de alunos.
Normaliza dados para formato Prolog e cria predicados aluno/7.
"""

import csv
import re


def to_atom(value):
    """Converte valores para átomos Prolog válidos: minúsculas, sem acentos, sem espaços."""
    if isinstance(value, bool):
        return "true" if value else "false"
    
    text = str(value).strip().lower()
    
    # Remover acentos
    replacements = {
        'ç': 'c', 'ã': 'a', 'á': 'a', 'à': 'a', 'â': 'a',
        'é': 'e', 'è': 'e', 'ê': 'e',
        'í': 'i', 'ì': 'i', 'î': 'i',
        'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o',
        'ú': 'u', 'ù': 'u', 'û': 'u',
    }
    for old, new in replacements.items():
        text = text.replace(old, new)
    
    # Substituir espaços e hífens por underscores
    text = re.sub(r'[\s\-]+', '_', text)
    
    return text


def to_number(value):
    """Converte string para número (int ou float)."""
    try:
        if '.' in str(value):
            return float(value)
        else:
            return int(value)
    except ValueError:
        return value


def process_data(csv_path):
    """
    Lê o CSV, seleciona as 7 colunas relevantes e normaliza os dados.
    Retorna lista de tuplas (id, horas, frequencia, educpais, notaanterior, notafinal, passou).
    """
    data = []
    
    with open(csv_path, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for row in reader:
            student_id = row['student_id'].strip()
            study_hours = to_number(row['study_hours_per_week'])
            attendance = to_number(row['attendance_rate'])
            parent_edu = to_atom(row['parent_education'])
            previous_score = to_number(row['previous_score'])
            final_score = to_number(row['final_score'])
            passed = to_atom(row['passed'])
            
            data.append({
                'id': student_id,
                'study_hours': study_hours,
                'attendance': attendance,
                'parent_education': parent_edu,
                'previous_score': previous_score,
                'final_score': final_score,
                'passed': passed
            })
    
    return data


def generate_prolog_kb(data, output_path):
    """
    Gera a base de conhecimento Prolog.
    Cria predicados aluno/7 com formato:
    aluno(id, horas, frequencia, educpais, notaanterior, notafinal, passou).
    """
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write("% Base de Conhecimento - Desempenho de Alunos\n")
        f.write("% Predicado principal: aluno/7\n")
        f.write("% aluno(Id, Horas, Frequencia, EducPais, NotaAnterior, NotaFinal, Passou)\n\n")
        
        for row in data:
            predicate = (
                f"aluno({row['id']}, "
                f"{row['study_hours']}, "
                f"{row['attendance']}, "
                f"{row['parent_education']}, "
                f"{row['previous_score']}, "
                f"{row['final_score']}, "
                f"{row['passed']}).\n"
            )
            f.write(predicate)
    
    print(f"✓ Base de conhecimento gerada: {output_path}")
    print(f"✓ Total de predicados: {len(data)}")


def main():
    """Executa o pipeline ETL completo."""
    csv_input = "data/student_performance.csv"
    prolog_output = "prolog/base_conhecimento.pl"
    
    print("=" * 60)
    print("ETL: Gerando Base de Conhecimento Prolog")
    print("=" * 60)
    
    # Processar dados
    print("\n[1/3] Lendo e normalizando dados...")
    data = process_data(csv_input)
    print(f"✓ {len(data)} registros processados")
    
    # Gerar arquivo Prolog
    print("\n[2/3] Gerando arquivo Prolog...")
    generate_prolog_kb(data, prolog_output)
    
    print("\n[3/3] Exemplos de predicados gerados:")
    for i in range(min(3, len(data))):
        row = data[i]
        print(f"  aluno({row['id']}, {row['study_hours']}, {row['attendance']}, "
              f"{row['parent_education']}, {row['previous_score']}, "
              f"{row['final_score']}, {row['passed']}).")
    
    print("\n" + "=" * 60)
    print("ETL concluído com sucesso!")
    print("=" * 60)


if __name__ == "__main__":
    main()
