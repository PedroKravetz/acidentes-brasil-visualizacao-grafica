UPDATE public.tcc_2355981_teste
SET
    latitude_double = CAST(REPLACE(latitude, ',', '.') AS double precision),
    longitude_double = CAST(REPLACE(longitude, ',', '.') AS double precision);

CREATE INDEX IF NOT EXISTS idx_2355981_tcc_lat_lon ON public.tcc_2355981_teste (latitude_double, longitude_double);

UPDATE public.tcc_2355981_teste
SET gis = ST_MakePoint(longitude_double, latitude_double)
WHERE longitude_double >=-180 AND longitude_double <=180 AND latitude_double >=-90 AND latitude_double <=90; 

select id from tcc_2355981_teste
WHERE longitude_double <-180 or longitude_double >180 or latitude_double <-90 or latitude_double >90 
order by id;

select count(*) from tcc_2355981_teste
WHERE longitude_double <-180 or longitude_double >180 or latitude_double <-90 or latitude_double >90;

CREATE INDEX IF NOT EXISTS idx_2355981_teste_tipo_acidente ON public.tcc_2355981_teste (tipo_acidente);

INSERT INTO public.tcc_2355981_dim_tipo_acidente (tipo_acidente)
SELECT DISTINCT tipo_acidente
FROM public.tcc_2355981_teste
WHERE gis IS NOT NULL AND tipo_acidente IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_2355981_teste_causa_acidente ON public.tcc_2355981_teste (causa_acidente);

INSERT INTO public.tcc_2355981_dim_causa_acidente (causa_acidente)
SELECT DISTINCT causa_acidente
FROM public.tcc_2355981_teste
WHERE gis IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_2355981_teste_dim_causa_acidente ON public.tcc_2355981_dim_causa_acidente (causa_acidente);

CREATE INDEX IF NOT EXISTS idx_2355981_teste_composito_pista ON public.tcc_2355981_teste (tipo_pista, tracado_via, uso_solo, sentido_via);

INSERT INTO public.tcc_2355981_dim_tipo_pista (tipo_pista,tracado_via,uso_solo,sentido_via)
SELECT DISTINCT tipo_pista,tracado_via,uso_solo,sentido_via
FROM public.tcc_2355981_teste
WHERE gis IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_2355981_dim_tipo_pista_composito ON public.tcc_2355981_dim_tipo_pista (tipo_pista, tracado_via, uso_solo, sentido_via);

CREATE INDEX IF NOT EXISTS idx_2355981_teste_condicao_metereologica ON public.tcc_2355981_teste (condicao_metereologica);

INSERT INTO public.tcc_2355981_dim_condicao_metereologica(condicao_metereologica)
SELECT DISTINCT condicao_metereologica
FROM public.tcc_2355981_teste
WHERE gis IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_2355981_condicao_metereologica ON public.tcc_2355981_dim_condicao_metereologica (condicao_metereologica);

CREATE INDEX IF NOT EXISTS idx_2355981_teste_fase_dia ON public.tcc_2355981_teste (horario,fase_dia);

INSERT INTO public.tcc_2355981_dim_hora(hora,minuto,fase_dia)
SELECT DISTINCT EXTRACT(HOUR FROM horario) AS hora, EXTRACT(MINUTE FROM horario) AS minuto,fase_dia
FROM public.tcc_2355981_teste
WHERE gis IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_2355981_dim_hora_composito ON public.tcc_2355981_dim_hora (hora, minuto, fase_dia);

CREATE INDEX IF NOT EXISTS idx_2355981_teste_composito_localidade ON public.tcc_2355981_teste (uf, municipio, br, km, latitude_double, longitude_double);
CREATE INDEX IF NOT EXISTS idx_2355981_teste_gis ON public.tcc_2355981_teste USING GIST (gis);

INSERT INTO public.tcc_2355981_dim_localidade(uf,municipio,br,km,latitude,longitude,gis)
SELECT DISTINCT uf,municipio,br,km,latitude_double,longitude_double,gis
FROM public.tcc_2355981_teste
WHERE gis IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_2355981_dim_localidade_composito ON public.tcc_2355981_dim_localidade (uf, municipio, br, km);
CREATE INDEX IF NOT EXISTS idx_2355981_dim_localidade_gis ON public.tcc_2355981_dim_localidade USING GIST (gis);

CREATE INDEX IF NOT EXISTS idx_2355981_teste_data_inversa ON public.tcc_2355981_teste (data_inversa, dia_semana);

INSERT INTO public.tcc_2355981_dim_data(data, dia_semana)
SELECT DISTINCT data_inversa, dia_semana
FROM public.tcc_2355981_teste
WHERE gis IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_2355981_dim_data_data ON public.tcc_2355981_dim_data (data);

-- Descobrir registros duplicados ou inconsistentes
SELECT
        d_ta.id_tipo_acidente,
        d_ca.id_causa_acidente,
        d_tp.id_tipo_pista,
        d_cm.id_condicao_metereologica,
        d_dt.id_data,
        d_hr.id_hora,
        d_lc.id_localidade, count(*)
    FROM
        public.tcc_2355981_teste AS t
        INNER JOIN public.tcc_2355981_dim_tipo_acidente AS d_ta
            ON t.tipo_acidente = d_ta.tipo_acidente
        INNER JOIN public.tcc_2355981_dim_causa_acidente AS d_ca
            ON t.causa_acidente = d_ca.causa_acidente
        INNER JOIN public.tcc_2355981_dim_condicao_metereologica AS d_cm
            ON t.condicao_metereologica = d_cm.condicao_metereologica
        INNER JOIN public.tcc_2355981_dim_data AS d_dt
            ON t.data_inversa = d_dt.data
        INNER JOIN public.tcc_2355981_dim_tipo_pista AS d_tp
            ON t.tipo_pista = d_tp.tipo_pista
            AND t.tracado_via = d_tp.tracado_via
            AND t.uso_solo = d_tp.uso_solo
            AND t.sentido_via = d_tp.sentido_via
        INNER JOIN public.tcc_2355981_dim_hora AS d_hr
            ON EXTRACT(HOUR FROM t.horario)::int = d_hr.hora
            AND EXTRACT(MINUTE FROM t.horario)::int = d_hr.minuto
            AND t.fase_dia = d_hr.fase_dia
        INNER JOIN public.tcc_2355981_dim_localidade AS d_lc
            ON t.uf = d_lc.uf
            AND t.municipio = d_lc.municipio
            AND t.br = d_lc.br
            AND t.km = d_lc.km
            AND t.gis = d_lc.gis
    WHERE
        t.gis IS NOT NULL
    GROUP BY
        d_ta.id_tipo_acidente,
        d_ca.id_causa_acidente,
        d_tp.id_tipo_pista,
        d_cm.id_condicao_metereologica,
        d_dt.id_data,
        d_hr.id_hora,
        d_lc.id_localidade
    HAVING
        count(*) > 1
		
	order by count(*);



INSERT INTO public.tcc_2355981_fato_acidentes (
    id_tipo_acidente,
    id_causa_acidente,
    id_tipo_pista,
    id_condicao_metereologica,
    id_data,
    id_hora,
    id_localidade,
    num_pessoas,
    num_mortos,
    num_feridos_graves,
    num_feridos_leves,
    num_ilesos,
    num_ignorados,
    num_veiculos
)
SELECT
    d_ta.id_tipo_acidente,
    d_ca.id_causa_acidente,
    d_tp.id_tipo_pista,
    d_cm.id_condicao_metereologica,
    d_dt.id_data,
    d_hr.id_hora,
    d_lc.id_localidade,
    t.pessoas,
    t.mortos,
    t.feridos_graves,
    t.feridos_leves,
    t.ilesos,
    t.ignorados,
    t.veiculos
FROM
    public.tcc_2355981_teste AS t
    INNER JOIN public.tcc_2355981_dim_tipo_acidente AS d_ta
        ON t.tipo_acidente = d_ta.tipo_acidente
    INNER JOIN public.tcc_2355981_dim_causa_acidente AS d_ca
        ON t.causa_acidente = d_ca.causa_acidente
    INNER JOIN public.tcc_2355981_dim_condicao_metereologica AS d_cm
        ON t.condicao_metereologica = d_cm.condicao_metereologica
    INNER JOIN public.tcc_2355981_dim_data AS d_dt
        ON t.data_inversa = d_dt.data
    INNER JOIN public.tcc_2355981_dim_tipo_pista AS d_tp
        ON t.tipo_pista = d_tp.tipo_pista
        AND t.tracado_via = d_tp.tracado_via
        AND t.uso_solo = d_tp.uso_solo
        AND t.sentido_via = d_tp.sentido_via
    INNER JOIN public.tcc_2355981_dim_hora AS d_hr
        ON EXTRACT(HOUR FROM t.horario)::int = d_hr.hora
        AND EXTRACT(MINUTE FROM t.horario)::int = d_hr.minuto
        AND t.fase_dia = d_hr.fase_dia
    INNER JOIN public.tcc_2355981_dim_localidade AS d_lc
        ON t.uf = d_lc.uf
        AND t.municipio = d_lc.municipio
        AND t.br = d_lc.br
        AND t.km = d_lc.km
        AND t.gis = d_lc.gis

WHERE
-- Remover registros com latitude e longitude inválidas
    t.gis IS NOT NULL 
    --Remover registros inconsistentes
    and t.id not in (165661 , 165666, 9492 , 9509, 458064 , 457939, 20608 , 20609, 21068 , 21076, 415141 , 423776, 40561 , 41555, 270648 , 270651, 321671 , 321681, 498186 , 498187, 519057 , 519049, 378839 , 378842, 472044 , 472082, 249064 , 249097, 275157 , 275158, 459926 , 473725, 228997 , 228998, 48341 , 48342, 43393 , 43395, 238894 , 248045, 107228 , 107229 , 107230)
    --Remover registros duplicados, mantendo apenas um na base
    and t.id not in(85376, 87498, 450066, 451941, 79728, 423636, 632751, 477660, 404666, 547976);

    CREATE MATERIALIZED VIEW public.vw_relatorio_acidentes AS
SELECT
    d_ta.tipo_acidente,
    d_ca.causa_acidente,
    d_tp.tipo_pista,
    d_tp.tracado_via,
    d_tp.uso_solo,
    d_tp.sentido_via,
    d_cm.condicao_metereologica,
    d_dt.data,
    d_dt.dia_semana,
    d_hr.hora,
    d_hr.minuto,
    d_hr.fase_dia,
    d_lc.uf,
    d_lc.municipio,
    d_lc.br,
    d_lc.km,
    d_lc.gis,
    f.num_pessoas,
    f.num_mortos,
    f.num_feridos_graves,
    f.num_feridos_leves,
    f.num_ilesos,
    f.num_ignorados,
    f.num_veiculos
FROM
    public.tcc_2355981_fato_acidentes AS f
    INNER JOIN public.tcc_2355981_dim_tipo_acidente AS d_ta
        ON f.id_tipo_acidente = d_ta.id_tipo_acidente
    INNER JOIN public.tcc_2355981_dim_causa_acidente AS d_ca
        ON f.id_causa_acidente = d_ca.id_causa_acidente
    INNER JOIN public.tcc_2355981_dim_tipo_pista AS d_tp
        ON f.id_tipo_pista = d_tp.id_tipo_pista
    INNER JOIN public.tcc_2355981_dim_condicao_metereologica AS d_cm
        ON f.id_condicao_metereologica = d_cm.id_condicao_metereologica
    INNER JOIN public.tcc_2355981_dim_data AS d_dt
        ON f.id_data = d_dt.id_data
    INNER JOIN public.tcc_2355981_dim_hora AS d_hr
        ON f.id_hora = d_hr.id_hora
    INNER JOIN public.tcc_2355981_dim_localidade AS d_lc
        ON f.id_localidade = d_lc.id_localidade;

CREATE INDEX IF NOT EXISTS idx_2355981_vw_relatorio_acidentes_composito
ON public.vw_relatorio_acidentes (
    tipo_acidente,
    causa_acidente,
    tipo_pista,
    tracado_via,
    uso_solo,
    sentido_via,
    condicao_metereologica,
    data,
    dia_semana,
    hora,
    minuto,
    fase_dia,
    uf,
    municipio,
    br,
    km,
    num_pessoas,
    num_mortos,
    num_feridos_graves,
    num_feridos_leves,
    num_ilesos,
    num_ignorados,
    num_veiculos
);
