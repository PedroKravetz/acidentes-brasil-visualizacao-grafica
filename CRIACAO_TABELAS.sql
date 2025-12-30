CREATE TABLE IF NOT EXISTS public.tcc_2355981_teste
(
    id bigint,
    data_inversa date,
    dia_semana text,
    horario time,
    uf char(2),
    br int,
    km text,
    municipio text,
    causa_acidente text,
    tipo_acidente text,
    classificacao_acidente text,
    fase_dia text,
    sentido_via text,
    condicao_metereologica text,
    tipo_pista text,
    tracado_via text,
    uso_solo text,
    pessoas int,
    ilesos int,
    feridos_leves int,
    feridos_graves int,
    mortos int,
    feridos int,
    ignorados int,
    veiculos int,
    latitude text,
    longitude text,
    regional text,
    delegacia text,
    uop text,
    latitude_double double precision,
    longitude_double double precision,
	gis geometry(Point, 4326),
	primary key(id)
);

create table public.tcc_2355981_dim_tipo_acidente(
	ID_tipo_acidente serial,
	tipo_acidente text unique,
	primary key(ID_tipo_acidente)
);

create table public.tcc_2355981_dim_causa_acidente(
	ID_causa_acidente serial,
	causa_acidente text unique,
	primary key(ID_causa_acidente)
);

create table public.tcc_2355981_dim_tipo_pista(
	ID_tipo_pista serial,
	tipo_pista text,
	tracado_via text,
	uso_solo text,
	sentido_via text,
	primary key(ID_tipo_pista)
);

create table public.tcc_2355981_dim_condicao_metereologica(
	ID_condicao_metereologica serial,
	condicao_metereologica text unique,
	primary key(ID_condicao_metereologica)
);

create table public.tcc_2355981_dim_data(
	ID_data serial,
	data date,
	dia_semana text,
	primary key(ID_data)
);

create table public.tcc_2355981_dim_hora(
	ID_hora serial,
	hora int,
	minuto int,
	fase_dia text,
	primary key(ID_hora)
);

create table public.tcc_2355981_dim_localidade(
	ID_localidade serial,
	uf char(2),
	municipio text,
	br int,
	km text,
	latitude double precision,
	longitude double precision,
    gis geography,
	primary key(ID_localidade)
);

create table public.tcc_2355981_fato_acidentes(
	ID_tipo_acidente int references tcc_2355981_dim_tipo_acidente(ID_tipo_acidente),
	ID_causa_acidente int references tcc_2355981_dim_causa_acidente(ID_causa_acidente),
	ID_tipo_pista int references tcc_2355981_dim_tipo_pista(ID_tipo_pista),
	ID_condicao_metereologica int references tcc_2355981_dim_condicao_metereologica(ID_condicao_metereologica),
	ID_data int references tcc_2355981_dim_data(ID_data),
	ID_hora int references tcc_2355981_dim_hora(ID_hora),
	ID_localidade int references tcc_2355981_dim_localidade(ID_localidade),
	num_pessoas int,
	num_mortos int,
	num_feridos_graves int,
	num_feridos_leves int,
	num_ilesos int,
	num_ignorados int,
	num_veiculos int,
	primary key(ID_tipo_acidente,
	ID_causa_acidente,
	ID_tipo_pista,
	ID_condicao_metereologica,
	ID_data,
	ID_hora,
	ID_localidade)
);
