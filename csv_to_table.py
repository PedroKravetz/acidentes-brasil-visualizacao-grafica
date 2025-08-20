import pandas as pd
import psycopg2
from sqlalchemy import create_engine, text
import time

#df = pd.read_csv('datatran2017.csv', sep=';', verbose=True, encoding='latin-1')
#df = pd.read_csv('datatran2018.csv', sep=';', verbose=True, encoding='latin-1')
#df = pd.read_csv('datatran2019.csv', sep=';', verbose=True, encoding='latin-1')
#df = pd.read_csv('datatran2020.csv', sep=';', verbose=True, encoding='latin-1')
#df = pd.read_csv('datatran2021.csv', sep=';', verbose=True, encoding='latin-1')
#df = pd.read_csv('datatran2022.csv', sep=';', verbose=True, encoding='latin-1')
#df = pd.read_csv('datatran2023.csv', sep=';', verbose=True, encoding='latin-1')

inicio = time.time()

# Define the database connection parameters
db_params = {
    'host': 'localhost',
    'database': 'postgres',
    'user': 'postread',
    'password': 'PostRead',
    'port': '5435'
}

conn = psycopg2.connect(
    host=db_params['host'],
    database=db_params['database'],
    user=db_params['user'],
    password=db_params['password'],
    port=db_params['port']
)

# Connect to the database
engine = create_engine(f'postgresql://{db_params["user"]}:{db_params["password"]}@{db_params["host"]}:{db_params["port"]}/{db_params["database"]}')

# Define the file paths for your CSV files
csv_files = {
    '1': './datatran2017.csv',
    '2': './datatran2018.csv',
    '3': './datatran2019.csv',
    '4': './datatran2020.csv',
    '5': './datatran2021.csv',
    '6': './datatran2022.csv',
    '7': './datatran2023.csv',
    '8': './datatran2024.csv'
}

# Loop through the CSV files and import them into PostgreSQL
for table_name, file_path in csv_files.items():
    print(table_name, file_path)
    df = pd.read_csv(file_path, sep=';', encoding='latin-1',na_values="NA")
    print(df.head(2))
    df.to_sql('tcc_2355981_teste', engine, if_exists='append', index=False, schema='public')

fim = time.time()
tempo_execucao = fim - inicio
print(f"Tempo de execução: {tempo_execucao} segundos")

# 109.56 segundos de execução
# 72,51 segundos update text para double
# 96.12 segundos double para gis sem índice
# 2.18 segundos para criação de indice latitude_double, longitude_double
# 74,91 segundos double para gis com índice
# Erro por dados incorretos (gis) 11,93,160,174,215,301,377,448,469,604,787,807,815,1015,1029,1030,1039,1040,1076,1337,1645,1729,1839,1917,1975,2034,2233,2292,2580,2814,2838,10106,30566
# Erro por dados incosistentes (mesmo acidente, números diferente) 165661 e 165666, 9492 e 9509, 458064 e 457939, 20608 e 20609, 21068 e 21076, 415141 e 423776, 40561 e 41555, 270648 e 270651, 321671 e 321681, 498186 e 498187, 519057 e 519049, 378839 e 378842, 472044 e 472082, 249064 e 249097, 275157 e 275158, 459926 e 473725, 228997 e 228998, 48341 e 48342, 43393 e 43395, 238894 e 248045, 107228 e 107229 e 107230
# Erro em 33 linhas por dados incorretos
# DUPLICADO 85376 e 85377, 87498 e 87499, 450066 e 460557, 451941 e 459695, 79728 e 79729, 423636 e 423637, 632751 e 632752, 477660 e 495639, 404666 e 408414, 547976 e 548168
# Dados duplicados 4
# Inserção na dim_tipo_acidente: 0,648 segundos
# Inserção na dim_causa_acidente: 0,725 segundos
# inserção na dim_tipo_pista: 0,72 segundos
# inserção na dim_condicao_meteorologica: 0,51 segundos
# inserção na dim_data: 2,02 segundos
# inserção na dim_hora: 2,87 segundos
# inserção na dim_localidade: 13,30 segundos
# criação de índices nas tabelas dim: 2,12 segundos