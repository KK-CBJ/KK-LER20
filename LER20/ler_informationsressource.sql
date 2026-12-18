-- DROP VIEW IF EXISTS ler20.v_informationsressource;

-- DROP VIEW IF EXISTS ler20.v_informationsressource_no_geom;
-- DROP VIEW IF EXISTS ler20.v_informationsressource_punkt;
-- DROP VIEW IF EXISTS ler20.v_informationsressource_linje;
-- DROP VIEW IF EXISTS ler20.v_informationsressource_polygon;

-- DROP VIEW IF EXISTS ler20.v__fejl_informationsressource_no_geom;
-- DROP VIEW IF EXISTS ler20.v__fejl_informationsressource_punkt;
-- DROP VIEW IF EXISTS ler20.v__fejl_informationsressource_linje;
-- DROP VIEW IF EXISTS ler20.v__fejl_informationsressource_polygon;


-- DROP FUNCTION IF EXISTS ler20.informationsressource() CASCADE;


-- DROP FUNCTION IF EXISTS ler20.informationsressource_no_geom(
	-- x_min double precision
	-- ,y_min double precision
	-- ,x_max double precision
	-- ,y_max double precision
-- ) CASCADE;

-- DROP FUNCTION IF EXISTS ler20.informationsressource_punkt(
	-- x_min double precision
	-- ,y_min double precision
	-- ,x_max double precision
	-- ,y_max double precision
-- ) CASCADE;

-- DROP FUNCTION IF EXISTS ler20.informationsressource_linje(
	-- x_min double precision
	-- ,y_min double precision
	-- ,x_max double precision
	-- ,y_max double precision
-- ) CASCADE;

-- DROP FUNCTION IF EXISTS ler20.informationsressource_polygon(
	-- x_min double precision
	-- ,y_min double precision
	-- ,x_max double precision
	-- ,y_max double precision
-- ) CASCADE;


-- DROP FUNCTION IF EXISTS ler20.informationsressource_kontrol(
	-- geom_type text
	-- ,x_min double precision
	-- ,y_min double precision
	-- ,x_max double precision
	-- ,y_max double precision
-- ) CASCADE;

CREATE OR REPLACE FUNCTION ler20.informationsressource_kontrol(
	geom_type text
	,x_min double precision DEFAULT NULL
	,y_min double precision DEFAULT NULL
	,x_max double precision DEFAULT NULL
	,y_max double precision DEFAULT NULL
)
	RETURNS TABLE(
		fid integer

		-- Meta info
		,ds_table text
		,ds_table_pk_col text
		,ds_table_pk text

		,registreringfra text
		,registreringaf text
		,ejerskab text

		,fejl_ler_format text
		,fejl_ler_minor text
		,fejl_ler_major text

		-- Informationsressource
		,titel text
		,format text
		,sti text
		,dato text
		,id text
		,forfatter text
		,geometri geometry(GeometryZ, 25832)
		,type text
		,udgiver text
	)
	STABLE
	LANGUAGE plpgsql AS
$BODY$

DECLARE

	box_ geometry;

BEGIN

	IF NOT(
			x_min IS NULL
		 OR y_min IS NULL
		 OR x_max IS NULL
		 OR y_max IS NULL
	) THEN

		box_ := ST_SetSRID(
					ST_MakeBox2D(
						ST_MakePoint(x_min, y_min)
						,ST_MakePoint(x_max,y_max)
					)
					,25832
				);

	END IF;

	RETURN QUERY
WITH

	-- Indsæt nye datakilder som UNION ALL, således at data passer ind i strukturen for LER-strukturen
	-- Evt. rettelser som er specifikke til den enkelte datakilde tilføjes her
	data_mapping AS(
		SELECT
			NULL::text										 AS ds_table
			,NULL::text										 AS ds_table_pk_col
			,NULL::text										 AS ds_table_pk

			,NULL::text										 AS registreringfra
			,NULL::text										 AS registreringaf
			,NULL::text										 AS ejerskab

			-- Informationsressource
			,NULL::text										 AS titel
			,NULL::text										 AS format
			,NULL::text										 AS sti
			,NULL::text										 AS dato
			,NULL::text										 AS id
			,NULL::text										 AS forfatter
			,NULL::geometry(GeometryZ, 25832)				 AS geometri
			,NULL::text										 AS type
			,NULL::text										 AS udgiver



			-- META
			,s.geometri_type								 AS geometri_type
		FROM (
				-- Tilrettes efter geometritype
				-- Anvendes som filter + kontrol af geometri
				-- For ledninger altid 'ST_LineString'

				SELECT
					COALESCE(
						NULL::text
						-- ,'ST_NoGeometry'
						-- ,'ST_Point'
						-- ,'ST_LineString'
						-- ,'ST_Polygon'
					) AS geometri_type
			) s
			-- ,__TABEL__ d
		WHERE s.geometri_type = COALESCE(geom_type, s.geometri_type)
			-- AND (box_ IS NULL
				-- OR d.geometri && box_
			-- )

			AND FALSE


/*
		UNION ALL



		SELECT
			'ler20.f_informationsressource_no_geom'			 AS ds_table
			,'id'::text										 AS ds_table_pk_col
			,d.id::text										 AS ds_table_pk

			,d.registreringfra::text						 AS registreringfra
			,d.registreringaf::text							 AS registreringaf
			,d.ejerskab::text								 AS ejerskab

			-- Informationsressource
			,d.titel::text									 AS titel
			,d.format::text									 AS format
			,d.sti::text									 AS sti
			,d.dato::text									 AS dato
			,d.id::text										 AS id
			,d.forfatter::text								 AS forfatter
			,NULL::geometry(GeometryZ, 25832)				 AS geometri
			,d.type::text									 AS type
			,d.udgiver::text								 AS udgiver



			-- META
			,s.geometri_type								 AS geometri_type
		FROM (
				-- Tilrettes efter geometritype
				-- Anvendes som filter + kontrol af geometri
				-- For ledninger altid 'ST_LineString'

				SELECT
					COALESCE(
						NULL::text
						,'ST_NoGeometry'
						-- ,'ST_Point'
						-- ,'ST_LineString'
						-- ,'ST_Polygon'
					) AS geometri_type
			) s
			,ler20.f_informationsressource_no_geom d
		WHERE s.geometri_type = COALESCE(geom_type, s.geometri_type)
			-- AND (box_ IS NULL
				-- OR d.geometri && box_
			-- )

			AND NULLIF(TRIM(d.ler_status), '') IS NULL



		UNION ALL



		SELECT
			'ler20.f_informationsressource_punkt'			 AS ds_table
			,'id'::text										 AS ds_table_pk_col
			,d.id::text										 AS ds_table_pk

			,d.registreringfra::text						 AS registreringfra
			,d.registreringaf::text							 AS registreringaf
			,d.ejerskab::text								 AS ejerskab

			-- Informationsressource
			,d.titel::text									 AS titel
			,d.format::text									 AS format
			,d.sti::text									 AS sti
			,d.dato::text									 AS dato
			,d.id::text										 AS id
			,d.forfatter::text								 AS forfatter
			,d.geometri::geometry(GeometryZ, 25832)			 AS geometri
			,d.type::text									 AS type
			,d.udgiver::text								 AS udgiver



			-- META
			,s.geometri_type								 AS geometri_type
		FROM (
				-- Tilrettes efter geometritype
				-- Anvendes som filter + kontrol af geometri
				-- For ledninger altid 'ST_LineString'

				SELECT
					COALESCE(
						NULL::text
						-- ,'ST_NoGeometry'
						,'ST_Point'
						-- ,'ST_LineString'
						-- ,'ST_Polygon'
					) AS geometri_type
			) s
			-- ,ler20.f_informationsressource_punkt d
		WHERE s.geometri_type = COALESCE(geom_type, s.geometri_type)
			AND (box_ IS NULL
				OR d.geometri && box_
			)

			AND NULLIF(TRIM(d.ler_status), '') IS NULL



		UNION ALL



		SELECT
			'ler20.f_informationsressource_linje'			 AS ds_table
			,'id'::text										 AS ds_table_pk_col
			,d.id::text										 AS ds_table_pk

			,d.registreringfra::text						 AS registreringfra
			,d.registreringaf::text							 AS registreringaf
			,d.ejerskab::text								 AS ejerskab

			-- Informationsressource
			,d.titel::text									 AS titel
			,d.format::text									 AS format
			,d.sti::text									 AS sti
			,d.dato::text									 AS dato
			,d.id::text										 AS id
			,d.forfatter::text								 AS forfatter
			,d.geometri::geometry(GeometryZ, 25832)			 AS geometri
			,d.type::text									 AS type
			,d.udgiver::text								 AS udgiver



			-- META
			,s.geometri_type								 AS geometri_type
		FROM (
				-- Tilrettes efter geometritype
				-- Anvendes som filter + kontrol af geometri
				-- For ledninger altid 'ST_LineString'

				SELECT
					COALESCE(
						NULL::text
						-- ,'ST_NoGeometry'
						-- ,'ST_Point'
						,'ST_LineString'
						-- ,'ST_Polygon'
					) AS geometri_type
			) s
			,ler20.f_informationsressource_linje d
		WHERE s.geometri_type = COALESCE(geom_type, s.geometri_type)
			AND (box_ IS NULL
				OR d.geometri && box_
			)

			AND NULLIF(TRIM(d.ler_status), '') IS NULL



		UNION ALL



		SELECT
			'ler20.f_informationsressource_polygon'			 AS ds_table
			,'id'::text										 AS ds_table_pk_col
			,d.id::text										 AS ds_table_pk

			,d.registreringfra::text						 AS registreringfra
			,d.registreringaf::text							 AS registreringaf
			,d.ejerskab::text								 AS ejerskab

			-- Informationsressource
			,d.titel::text									 AS titel
			,d.format::text									 AS format
			,d.sti::text									 AS sti
			,d.dato::text									 AS dato
			,d.id::text										 AS id
			,d.forfatter::text								 AS forfatter
			,d.geometri::geometry(GeometryZ, 25832)			 AS geometri
			,d.type::text									 AS type
			,d.udgiver::text								 AS udgiver



			-- META
			,s.geometri_type								 AS geometri_type
		FROM (
				-- Tilrettes efter geometritype
				-- Anvendes som filter + kontrol af geometri
				-- For ledninger altid 'ST_LineString'

				SELECT
					COALESCE(
						NULL::text
						-- ,'ST_NoGeometry'
						-- ,'ST_Point'
						-- ,'ST_LineString'
						,'ST_Polygon'
						NULL::text
					) AS geometri_type
			) s
			,ler20.f_informationsressource_polygon d
		WHERE s.geometri_type = COALESCE(geom_type, s.geometri_type)
			AND (box_ IS NULL
				OR d.geometri && box_
			)

			AND NULLIF(TRIM(d.ler_status), '') IS NULL
-- */
	)

	-- Data rettes ift. formatering og tjeks for evt. formateringsfejl opsummeres (boolean-værdier, numerisk mv.)
	,format_ AS(
		SELECT
			d.ds_table														 AS ds_table
			,d.ds_table_pk_col												 AS ds_table_pk_col
			,d.ds_table_pk													 AS ds_table_pk

			,d.registreringfra												 AS registreringfra
			,d.registreringaf												 AS registreringaf
			,d.ejerskab														 AS ejerskab

			-- Informationsressource
			,NULLIF(TRIM(d.titel), '')										 AS titel
			,NULLIF(TRIM(d.format), '')										 AS format
			,NULLIF(TRIM(d.sti), '')										 AS sti
			,dato_[3][2]													 AS dato
			,id_[2][2]														 AS id
			,NULLIF(TRIM(d.forfatter), '')									 AS forfatter
			,CASE
				WHEN ST_ZMFlag(d.geometri) < 2 -- No Z-coord
					OR (
						ST_ZMin(d.geometri) = 0
						AND ST_ZMax(d.geometri) = 0
					)
				THEN ST_Force3D(ST_Force2D(d.geometri), -99)
				ELSE d.geometri
			END																 AS geometri
			,NULLIF(TRIM(d.type), '')										 AS type
			,NULLIF(TRIM(d.udgiver), '')									 AS udgiver



			-- META
			,d.geometri_type												 AS geometri_type


			,'Format (Sendes til LER med værdier som NULL):'
			|| NULLIF(
				-- Informationsressource
					CASE
						WHEN COALESCE(dato_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Dato' || COALESCE(': ' || d.dato, '')
						ELSE ''
					END
				|| CASE
						WHEN COALESCE(id_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- ID' || COALESCE(': ' || d.id, '')
						ELSE ''
					END

				,''
			) AS fejl_ler_format

		FROM data_mapping d
			-- Informationsressource
			,ler20.kontrol_tm_caldate(NULLIF(TRIM(d.dato), '')) AS dato_
			,ler20.kontrol_guid(NULLIF(TRIM(d.id), '')) AS id_
	)

	,kontrol_ AS(
		SELECT
			f.ds_table											 AS ds_table
			,f.ds_table_pk_col									 AS ds_table_pk_col
			,f.ds_table_pk										 AS ds_table_pk

			,f.registreringfra									 AS registreringfra
			,f.registreringaf									 AS registreringaf
			,f.ejerskab											 AS ejerskab

			-- Informationsressource
			,f.titel::character varying(100)					 AS titel
			,format_.type										 AS format
			,f.sti												 AS sti
			,f.dato												 AS dato
			,f.id												 AS id
			,f.forfatter::character varying(100)				 AS forfatter
			,ST_GeomFromText(geometri_[3][2])					 AS geometri
			,f.type::character varying(50)						 AS type
			,f.udgiver::character varying(100)					 AS udgiver



			-- META
			,geometri_[1][2]::boolean							 AS geometri_valid
			,geometri_[2][2]									 AS geometri_not_valid_reason
			,ROW_NUMBER() OVER(PARTITION BY f.id)				 AS id_row_number


			,f.fejl_ler_format									 AS fejl_ler_format

			,'Småfejl (Sendes til LER med værdier som NULL eller justeret):'
			|| NULLIF(
				-- Informationsressource
					CASE
						WHEN LENGTH(f.titel) > 100
						THEN E'\n- Titel mere end 100 karakterer' || COALESCE(': ' || f.titel, '')
						ELSE ''
					END
				|| CASE
						WHEN format_.type IS NULL AND f.format IS NOT NULL
						THEN E'\n- Format' || COALESCE(': ' || f.format, '')
						ELSE ''
					END
				|| CASE
						WHEN LENGTH(f.forfatter) > 100
						THEN E'\n- Forfatter mere end 100 karakterer' || COALESCE(': ' || f.forfatter, '')
						ELSE ''
					END
				|| CASE
						WHEN LENGTH(f.type) > 50
						THEN E'\n- Type mere end 50 karakterer' || COALESCE(': ' || f.type, '')
						ELSE ''
					END
				|| CASE
						WHEN LENGTH(f.udgiver) > 100
						THEN E'\n- Udgiver mere end 100 karakterer' || COALESCE(': ' || f.udgiver, '')
						ELSE ''
					END

				,''
			) AS fejl_ler_minor

		FROM format_ f


		-- Informationsressource
		LEFT JOIN ler20.lst_formattype format_ ON format_.type::character varying(7) IN(f.format, LOWER(f.format))
			AND format_.aktiv IS TRUE
		INNER JOIN ler20.kontrol_geometri(f.geometri, f.geometri_type) geometri_ ON TRUE
	)

-- DISTINCT FOR AT UNDGÅ NAVNEDUBLETTER
-- HVIS ET OBJEKT ER LINKET TIL ET ID SOM FJERNES BLIVER DENNE TIL MINOR FEJL

SELECT DISTINCT ON (SUBSTRING(k.sti, '^.+[/\\](.+)$'))
	ROW_NUMBER() OVER (ORDER BY
							k.ds_table
							,k.ds_table_pk_col
							,k.ds_table_pk
						)::int AS fid

	-- Meta info
	,k.ds_table::text
	,k.ds_table_pk_col::text
	,k.ds_table_pk::text

	,k.registreringfra::text
	,k.registreringaf::text
	,k.ejerskab::text

	,k.fejl_ler_format::text
	,k.fejl_ler_minor::text
	,('Større fejl (Sendes IKKE til LER):'
		|| NULLIF(
			-- Informationsressource
				CASE
					WHEN k.titel IS NULL
					THEN E'\n- Titel skal være angivet'
					ELSE ''
				END
			|| CASE
					WHEN k.format IS NULL
					THEN E'\n- Format skal være angivet'
					ELSE ''
				END
			|| CASE
					WHEN k.sti IS NULL
					THEN E'\n- Sti skal være angivet'
					ELSE ''
				END
			|| CASE
					WHEN k.id IS NOT NULL
						AND id_row_number > 1
					THEN E'\n- Dubletter af ID' || COALESCE(': ' || k.id, '')
					ELSE ''
				END
			|| CASE
					WHEN COALESCE(k.geometri_valid, FALSE) IS FALSE
					THEN E'\n- geometriDatatyperestriktion / Valid: ' || COALESCE(geometri_not_valid_reason, 'Ikke valid')
					ELSE ''
				END

			,''
		)
	)::text AS fejl_ler_major

	-- Informationsressource
	,k.titel::text
	,k.format::text
	,k.sti::text
	,k.dato::text
	,k.id::text
	,k.forfatter::text
	,k.geometri::geometry(GeometryZ, 25832)
	,k.type::text
	,k.udgiver::text
FROM kontrol_ k;

END $BODY$;


ALTER FUNCTION ler20.informationsressource_kontrol(
	geom_type text
	,x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.informationsressource_kontrol(
	geom_type text
	,x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) TO PUBLIC;





CREATE OR REPLACE FUNCTION ler20.informationsressource_no_geom(
	x_min double precision DEFAULT NULL
	,y_min double precision DEFAULT NULL
	,x_max double precision DEFAULT NULL
	,y_max double precision DEFAULT NULL
)
	RETURNS TABLE(
		fid integer

		-- Meta info
		-- ,ds_table text
		-- ,ds_table_pk_col text
		-- ,ds_table_pk text

		-- ,registreringfra text
		-- ,registreringaf text
		-- ,ejerskab text

		-- ,fejl_ler_format text
		-- ,fejl_ler_minor text
		-- ,fejl_ler_major text

		-- Informationsressource
		,titel text
		,format text
		,sti text
		,dato text
		,id text
		,forfatter text
		-- ,geometri geometry(GeometryZ, 25832)
		,type text
		,udgiver text
	)
	STABLE
	LANGUAGE plpgsql AS
$BODY$

BEGIN

	-- Hent data i oprindelig struktur
	-- Funktion som kan anvendes i FME
	RETURN QUERY
SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringfra
		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato
		,k.id
		,k.forfatter
		-- ,k.geometri
		,k.type
		,k.udgiver
FROM ler20.informationsressource_kontrol(
	'ST_NoGeometry'
	,x_min
	,y_min
	,x_max
	,y_max
) k
WHERE k.fejl_ler_major IS NULL;

END $BODY$;


ALTER FUNCTION ler20.informationsressource_no_geom(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.informationsressource_no_geom(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) TO PUBLIC;





CREATE OR REPLACE FUNCTION ler20.informationsressource_punkt(
	x_min double precision DEFAULT NULL
	,y_min double precision DEFAULT NULL
	,x_max double precision DEFAULT NULL
	,y_max double precision DEFAULT NULL
)
	RETURNS TABLE(
		fid integer

		-- Meta info
		-- ,ds_table text
		-- ,ds_table_pk_col text
		-- ,ds_table_pk text

		-- ,registreringfra text
		-- ,registreringaf text
		-- ,ejerskab text

		-- ,fejl_ler_format text
		-- ,fejl_ler_minor text
		-- ,fejl_ler_major text

		-- Informationsressource
		,titel text
		,format text
		,sti text
		,dato text
		,id text
		,forfatter text
		,geometri geometry(PointZ, 25832)
		,type text
		,udgiver text
	)
	STABLE
	LANGUAGE plpgsql AS
$BODY$

BEGIN

	-- Hent data i oprindelig struktur
	-- Funktion som kan anvendes i FME
	RETURN QUERY
SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringfra
		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato
		,k.id
		,k.forfatter
		,k.geometri::geometry(PointZ, 25832)
		,k.type
		,k.udgiver
FROM ler20.informationsressource_kontrol(
	'ST_Point'
	,x_min
	,y_min
	,x_max
	,y_max
) k
WHERE k.fejl_ler_major IS NULL;

END $BODY$;


ALTER FUNCTION ler20.informationsressource_punkt(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.informationsressource_punkt(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) TO PUBLIC;





CREATE OR REPLACE FUNCTION ler20.informationsressource_linje(
	x_min double precision DEFAULT NULL
	,y_min double precision DEFAULT NULL
	,x_max double precision DEFAULT NULL
	,y_max double precision DEFAULT NULL
)
	RETURNS TABLE(
		fid integer

		-- Meta info
		-- ,ds_table text
		-- ,ds_table_pk_col text
		-- ,ds_table_pk text

		-- ,registreringfra text
		-- ,registreringaf text
		-- ,ejerskab text

		-- ,fejl_ler_format text
		-- ,fejl_ler_minor text
		-- ,fejl_ler_major text

		-- Informationsressource
		,titel text
		,format text
		,sti text
		,dato text
		,id text
		,forfatter text
		,geometri geometry(LineStringZ, 25832)
		,type text
		,udgiver text
	)
	STABLE
	LANGUAGE plpgsql AS
$BODY$

BEGIN

	-- Hent data i oprindelig struktur
	-- Funktion som kan anvendes i FME
	RETURN QUERY
SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringfra
		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato
		,k.id
		,k.forfatter
		,k.geometri::geometry(LineStringZ, 25832)
		,k.type
		,k.udgiver
FROM ler20.informationsressource_kontrol(
	'ST_LineString'
	,x_min
	,y_min
	,x_max
	,y_max
) k
WHERE k.fejl_ler_major IS NULL;

END $BODY$;


ALTER FUNCTION ler20.informationsressource_linje(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.informationsressource_linje(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) TO PUBLIC;





CREATE OR REPLACE FUNCTION ler20.informationsressource_polygon(
	x_min double precision DEFAULT NULL
	,y_min double precision DEFAULT NULL
	,x_max double precision DEFAULT NULL
	,y_max double precision DEFAULT NULL
)
	RETURNS TABLE(
		fid integer

		-- Meta info
		-- ,ds_table text
		-- ,ds_table_pk_col text
		-- ,ds_table_pk text

		-- ,registreringfra text
		-- ,registreringaf text
		-- ,ejerskab text

		-- ,fejl_ler_format text
		-- ,fejl_ler_minor text
		-- ,fejl_ler_major text

		-- Informationsressource
		,titel text
		,format text
		,sti text
		,dato text
		,id text
		,forfatter text
		,geometri geometry(PolygonZ, 25832)
		,type text
		,udgiver text
	)
	STABLE
	LANGUAGE plpgsql AS
$BODY$

BEGIN

	-- Hent data i oprindelig struktur
	-- Funktion som kan anvendes i FME
	RETURN QUERY
SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringfra
		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato
		,k.id
		,k.forfatter
		,k.geometri::geometry(PolygonZ, 25832)
		,k.type
		,k.udgiver
FROM ler20.informationsressource_kontrol(
	'ST_Polygon'
	,x_min
	,y_min
	,x_max
	,y_max
) k
WHERE k.fejl_ler_major IS NULL;

END $BODY$;


ALTER FUNCTION ler20.informationsressource_polygon(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.informationsressource_polygon(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) TO PUBLIC;





CREATE OR REPLACE FUNCTION ler20.informationsressource()
	RETURNS TABLE(
		fid integer

		-- Meta info
		-- ,ds_table text
		-- ,ds_table_pk_col text
		-- ,ds_table_pk text

		-- ,registreringfra text
		-- ,registreringaf text
		-- ,ejerskab text

		-- ,fejl_ler_format text
		-- ,fejl_ler_minor text
		-- ,fejl_ler_major text

		-- Informationsressource
		,titel text
		,format text
		,sti text
		,dato text
		,id text
		,forfatter text
		,geometri geometry(GeometryZ, 25832)
		,type text
		,udgiver text
	)
	STABLE
	LANGUAGE plpgsql AS
$BODY$

BEGIN

	-- Hent data i oprindelig struktur
	-- Funktion som kan anvendes i FME
	RETURN QUERY
SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringfra
		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato
		,k.id
		,k.forfatter
		,k.geometri::geometry(GeometryZ, 25832)
		,k.type
		,k.udgiver
FROM ler20.informationsressource_kontrol(
	NULL
) k
WHERE k.fejl_ler_major IS NULL;

END $BODY$;


ALTER FUNCTION ler20.informationsressource() OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.informationsressource() TO PUBLIC;



-- DROP VIEW IF EXISTS ler20.v__fejl_informationsressource_no_geom;
CREATE OR REPLACE VIEW ler20.v__fejl_informationsressource_no_geom AS

SELECT
		k.fid

		-- Meta info
		,k.ds_table
		,k.ds_table_pk_col
		,k.ds_table_pk

		,k.registreringfra
		,k.registreringaf
		,k.ejerskab

		,k.fejl_ler_format
		,k.fejl_ler_minor
		,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato
		,k.id
		,k.forfatter
		-- ,k.geometri::geometry(PointZ, 25832)
		,k.type
		,k.udgiver
FROM ler20.informationsressource_kontrol('ST_NoGeometry') k
WHERE k.fejl_ler_format IS NOT NULL
	OR k.fejl_ler_minor IS NOT NULL
	OR k.fejl_ler_major IS NOT NULL;

ALTER TABLE ler20.v__fejl_informationsressource_no_geom OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v__fejl_informationsressource_no_geom TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v__fejl_informationsressource_punkt;
CREATE OR REPLACE VIEW ler20.v__fejl_informationsressource_punkt AS

SELECT
		k.fid

		-- Meta info
		,k.ds_table
		,k.ds_table_pk_col
		,k.ds_table_pk

		,k.registreringfra
		,k.registreringaf
		,k.ejerskab

		,k.fejl_ler_format
		,k.fejl_ler_minor
		,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato
		,k.id
		,k.forfatter
		,k.geometri::geometry(PointZ, 25832)
		,k.type
		,k.udgiver
FROM ler20.informationsressource_kontrol('ST_Point') k
WHERE k.fejl_ler_format IS NOT NULL
	OR k.fejl_ler_minor IS NOT NULL
	OR k.fejl_ler_major IS NOT NULL;

ALTER TABLE ler20.v__fejl_informationsressource_punkt OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v__fejl_informationsressource_punkt TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v__fejl_informationsressource_linje;
CREATE OR REPLACE VIEW ler20.v__fejl_informationsressource_linje AS

SELECT
		k.fid

		-- Meta info
		,k.ds_table
		,k.ds_table_pk_col
		,k.ds_table_pk

		,k.registreringfra
		,k.registreringaf
		,k.ejerskab

		,k.fejl_ler_format
		,k.fejl_ler_minor
		,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato
		,k.id
		,k.forfatter
		,k.geometri::geometry(LineStringZ, 25832)
		,k.type
		,k.udgiver
FROM ler20.informationsressource_kontrol('ST_LineString') k
WHERE k.fejl_ler_format IS NOT NULL
	OR k.fejl_ler_minor IS NOT NULL
	OR k.fejl_ler_major IS NOT NULL;

ALTER TABLE ler20.v__fejl_informationsressource_linje OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v__fejl_informationsressource_linje TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v__fejl_informationsressource_polygon;
CREATE OR REPLACE VIEW ler20.v__fejl_informationsressource_polygon AS

SELECT
		k.fid

		-- Meta info
		,k.ds_table
		,k.ds_table_pk_col
		,k.ds_table_pk

		,k.registreringfra
		,k.registreringaf
		,k.ejerskab

		,k.fejl_ler_format
		,k.fejl_ler_minor
		,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato
		,k.id
		,k.forfatter
		,k.geometri::geometry(PolygonZ, 25832)
		,k.type
		,k.udgiver
FROM ler20.informationsressource_kontrol('ST_Polygon') k
WHERE k.fejl_ler_format IS NOT NULL
	OR k.fejl_ler_minor IS NOT NULL
	OR k.fejl_ler_major IS NOT NULL;

ALTER TABLE ler20.v__fejl_informationsressource_polygon OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v__fejl_informationsressource_polygon TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v_informationsressource_no_geom;
CREATE OR REPLACE VIEW ler20.v_informationsressource_no_geom AS

SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringfra
		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato::timestamp
		,k.id::uuid
		,k.forfatter
		-- ,k.geometri::geometry(PointZ, 25832)
		,k.type
		,k.udgiver

		-- NIRAS
		,k.sti AS downloadurl
FROM ler20.informationsressource_no_geom() k
RIGHT JOIN (SELECT '1') a ON TRUE;

ALTER TABLE ler20.v_informationsressource_no_geom OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v_informationsressource_no_geom TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v_informationsressource_punkt;
CREATE OR REPLACE VIEW ler20.v_informationsressource_punkt AS

SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringfra
		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato::timestamp
		,k.id::uuid
		,k.forfatter
		,k.geometri::geometry(PointZ, 25832)
		,k.type
		,k.udgiver

		-- NIRAS
		,k.sti AS downloadurl
FROM ler20.informationsressource_punkt() k
RIGHT JOIN (SELECT '1') a ON TRUE;

ALTER TABLE ler20.v_informationsressource_punkt OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v_informationsressource_punkt TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v_informationsressource_linje;
CREATE OR REPLACE VIEW ler20.v_informationsressource_linje AS

SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringfra
		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato::timestamp
		,k.id::uuid
		,k.forfatter
		,k.geometri::geometry(LineStringZ, 25832)
		,k.type
		,k.udgiver

		-- NIRAS
		,k.sti AS downloadurl
FROM ler20.informationsressource_linje() k
RIGHT JOIN (SELECT '1') a ON TRUE;

ALTER TABLE ler20.v_informationsressource_linje OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v_informationsressource_linje TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v_informationsressource_polygon;
CREATE OR REPLACE VIEW ler20.v_informationsressource_polygon AS

SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringfra
		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato::timestamp
		,k.id::uuid
		,k.forfatter
		,k.geometri::geometry(PolygonZ, 25832)
		,k.type
		,k.udgiver

		-- NIRAS
		,k.sti AS downloadurl
FROM ler20.informationsressource_polygon() k
RIGHT JOIN (SELECT '1') a ON TRUE;

ALTER TABLE ler20.v_informationsressource_polygon OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v_informationsressource_polygon TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v_informationsressource;
CREATE OR REPLACE VIEW ler20.v_informationsressource AS

SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringfra
		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Informationsressource
		,k.titel
		,k.format
		,k.sti
		,k.dato::timestamp
		,k.id::uuid
		,k.forfatter
		,k.geometri::geometry(GeometryZ, 25832)
		,k.type
		,k.udgiver

		-- NIRAS
		,k.sti AS downloadurl
FROM ler20.informationsressource() k
RIGHT JOIN (SELECT '1') a ON TRUE;

ALTER TABLE ler20.v_informationsressource OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v_informationsressource TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;







