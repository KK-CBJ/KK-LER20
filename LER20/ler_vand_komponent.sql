-- DROP VIEW IF EXISTS ler20.v_vand_komponent_punkt;
-- DROP VIEW IF EXISTS ler20.v_vand_komponent_linje;
-- DROP VIEW IF EXISTS ler20.v_vand_komponent_polygon;

-- DROP VIEW IF EXISTS ler20.v__fejl_vand_komponent_punkt;
-- DROP VIEW IF EXISTS ler20.v__fejl_vand_komponent_linje;
-- DROP VIEW IF EXISTS ler20.v__fejl_vand_komponent_polygon;


-- DROP FUNCTION IF EXISTS ler20.vand_komponent_punkt(
	-- x_min double precision
	-- ,y_min double precision
	-- ,x_max double precision
	-- ,y_max double precision
-- ) CASCADE;

-- DROP FUNCTION IF EXISTS ler20.vand_komponent_linje(
	-- x_min double precision
	-- ,y_min double precision
	-- ,x_max double precision
	-- ,y_max double precision
-- ) CASCADE;

-- DROP FUNCTION IF EXISTS ler20.vand_komponent_polygon(
	-- x_min double precision
	-- ,y_min double precision
	-- ,x_max double precision
	-- ,y_max double precision
-- ) CASCADE;


-- DROP FUNCTION IF EXISTS ler20.vand_komponent_kontrol(
	-- geom_type text
	-- ,x_min double precision
	-- ,y_min double precision
	-- ,x_max double precision
	-- ,y_max double precision
-- ) CASCADE;

CREATE OR REPLACE FUNCTION ler20.vand_komponent_kontrol(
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

		,registreringaf text
		,ejerskab text

		,fejl_ler_format text
		,fejl_ler_minor text
		,fejl_ler_major text

		-- Ledningskomponent
		,driftsstatus text
		,ejerskabsforhold text
		,etableringstidspunkt text
		,fareklasse text
		,id text
		,materiale text
		,noejagtighedsklasse text
		,noejagtighedsklassevertikal text
		,registreringfra text
		,sikkerhedshensyn text
		,vejledendedybde text
		,bilag text
		,kontaktprofiltiltekniskespoergsmaal text
		,geometri geometry(GeometryZ, 25832)
		,niveau text
		,tilknyttetledning text

		-- Vand
		,type text
		,tapstedstype text
		,anborsted text
		,bundkote text
		,stutskote text
		,topkote text
		,udnyttelsesgrad text

		-- Kontaktprofil
		,kontaktnavn text
		,kontakttelefonnummer text
		,kontaktmailadresse text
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

			,NULL::text										 AS registreringaf
			,NULL::text										 AS ejerskab

			-- Ledningskomponent
			,NULL::text										 AS driftsstatus
			,NULL::text										 AS ejerskabsforhold
			,NULL::text										 AS etableringstidspunkt
			,NULL::text										 AS fareklasse
			,NULL::text										 AS id
			,NULL::text										 AS materiale
			,NULL::text										 AS noejagtighedsklasse
			,NULL::text										 AS registreringfra
			,NULL::text										 AS sikkerhedshensyn
			,NULL::text										 AS vejledendedybde
			,NULL::text										 AS bilag
			,NULL::text										 AS kontaktprofiltiltekniskespoergsmaal
			,NULL::geometry(GeometryZ, 25832)				 AS geometri
			,NULL::text										 AS niveau
			,NULL::text										 AS tilknyttetledning

			-- Vand
			,NULL::text										 AS type
			,NULL::text										 AS tapstedstype
			,NULL::text										 AS anborsted
			,NULL::text										 AS bundkote
			,NULL::text										 AS stutskote
			,NULL::text										 AS topkote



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

		UNION ALL

		SELECT
			'ler20.f_vand_komponent_punkt'					 AS ds_table
			,'id'::text										 AS ds_table_pk_col
			,d.id::text										 AS ds_table_pk

			,d.registreringaf::text							 AS registreringaf
			,d.ejerskab::text								 AS ejerskab

			-- Ledningskomponent
			,d.driftsstatus::text							 AS driftsstatus
			,d.ejerskabsforhold::text						 AS ejerskabsforhold
			,d.etableringstidspunkt::text					 AS etableringstidspunkt
			,d.fareklasse::text								 AS fareklasse
			,d.id::text										 AS id
			,d.materiale::text								 AS materiale
			,d.noejagtighedsklasse::text					 AS noejagtighedsklasse
			,d.registreringfra::text						 AS registreringfra
			,d.sikkerhedshensyn::text						 AS sikkerhedshensyn
			,d.vejledendedybde::text						 AS vejledendedybde
			,d.bilag::text									 AS bilag
			,d.kontaktprofiltiltekniskespoergsmaal::text	 AS kontaktprofiltiltekniskespoergsmaal
			,d.geometri::geometry(GeometryZ, 25832)			 AS geometri
			,d.niveau::text									 AS niveau
			,d.tilknyttetledning::text						 AS tilknyttetledning

			-- Vand
			,d.type::text									 AS type
			,d.tapstedstype::text							 AS tapstedstype
			,d.anborsted::text								 AS anborsted
			,d.bundkote::text								 AS bundkote
			,d.stutskote::text								 AS stutskote
			,d.topkote::text								 AS topkote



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
			,ler20.f_vand_komponent_punkt d
		WHERE s.geometri_type = COALESCE(geom_type, s.geometri_type)
			AND (box_ IS NULL
				OR d.geometri && box_
			)

			AND NULLIF(TRIM(d.ler_status), '') IS NULL



		UNION ALL



		SELECT
			'ler20.f_vand_komponent_linje'					 AS ds_table
			,'id'::text										 AS ds_table_pk_col
			,d.id::text										 AS ds_table_pk

			,d.registreringaf::text							 AS registreringaf
			,d.ejerskab::text								 AS ejerskab

			-- Ledningskomponent
			,d.driftsstatus::text							 AS driftsstatus
			,d.ejerskabsforhold::text						 AS ejerskabsforhold
			,d.etableringstidspunkt::text					 AS etableringstidspunkt
			,d.fareklasse::text								 AS fareklasse
			,d.id::text										 AS id
			,d.materiale::text								 AS materiale
			,d.noejagtighedsklasse::text					 AS noejagtighedsklasse
			,d.registreringfra::text						 AS registreringfra
			,d.sikkerhedshensyn::text						 AS sikkerhedshensyn
			,d.vejledendedybde::text						 AS vejledendedybde
			,d.bilag::text									 AS bilag
			,d.kontaktprofiltiltekniskespoergsmaal::text	 AS kontaktprofiltiltekniskespoergsmaal
			,d.geometri::geometry(GeometryZ, 25832)			 AS geometri
			,d.niveau::text									 AS niveau
			,d.tilknyttetledning::text						 AS tilknyttetledning

			-- Vand
			,d.type::text									 AS type
			,d.tapstedstype::text							 AS tapstedstype
			,d.anborsted::text								 AS anborsted
			,d.bundkote::text								 AS bundkote
			,d.stutskote::text								 AS stutskote
			,d.topkote::text								 AS topkote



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
			,ler20.f_vand_komponent_linje d
		WHERE s.geometri_type = COALESCE(geom_type, s.geometri_type)
			AND (box_ IS NULL
				OR d.geometri && box_
			)

			AND NULLIF(TRIM(d.ler_status), '') IS NULL



		UNION ALL



		SELECT
			'ler20.f_vand_komponent_polygon'				 AS ds_table
			,'id'::text										 AS ds_table_pk_col
			,d.id::text										 AS ds_table_pk

			,d.registreringaf::text							 AS registreringaf
			,d.ejerskab::text								 AS ejerskab

			-- Ledningskomponent
			,d.driftsstatus::text							 AS driftsstatus
			,d.ejerskabsforhold::text						 AS ejerskabsforhold
			,d.etableringstidspunkt::text					 AS etableringstidspunkt
			,d.fareklasse::text								 AS fareklasse
			,d.id::text										 AS id
			,d.materiale::text								 AS materiale
			,d.noejagtighedsklasse::text					 AS noejagtighedsklasse
			,d.registreringfra::text						 AS registreringfra
			,d.sikkerhedshensyn::text						 AS sikkerhedshensyn
			,d.vejledendedybde::text						 AS vejledendedybde
			,d.bilag::text									 AS bilag
			,d.kontaktprofiltiltekniskespoergsmaal::text	 AS kontaktprofiltiltekniskespoergsmaal
			,d.geometri::geometry(GeometryZ, 25832)			 AS geometri
			,d.niveau::text									 AS niveau
			,d.tilknyttetledning::text						 AS tilknyttetledning

			-- Vand
			,d.type::text									 AS type
			,d.tapstedstype::text							 AS tapstedstype
			,d.anborsted::text								 AS anborsted
			,d.bundkote::text								 AS bundkote
			,d.stutskote::text								 AS stutskote
			,d.topkote::text								 AS topkote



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
					) AS geometri_type
			) s
			,ler20.f_vand_komponent_polygon d
		WHERE s.geometri_type = COALESCE(geom_type, s.geometri_type)
			AND (box_ IS NULL
				OR d.geometri && box_
			)

			AND NULLIF(TRIM(d.ler_status), '') IS NULL

	)

	-- Data rettes ift. formatering og tjeks for evt. formateringsfejl opsummeres (boolean-værdier, numerisk mv.)
	,format_ AS(
		SELECT
			d.ds_table														 AS ds_table
			,d.ds_table_pk_col												 AS ds_table_pk_col
			,d.ds_table_pk													 AS ds_table_pk

			,d.registreringaf												 AS registreringaf
			,d.ejerskab														 AS ejerskab

			-- Ledningskomponent
			,COALESCE(NULLIF(TRIM(d.driftsstatus), ''), 'ukendt')			 AS driftsstatus
			,NULLIF(TRIM(d.ejerskabsforhold), '')							 AS ejerskabsforhold
			,etableringstidspunkt_[2][2]									 AS etableringstidspunkt
			,COALESCE(NULLIF(TRIM(d.fareklasse), ''), 'ukendt')				 AS fareklasse
			,id_[2][2]														 AS id
			,NULLIF(TRIM(d.materiale), '')									 AS materiale
			,COALESCE(NULLIF(TRIM(d.noejagtighedsklasse), ''), 'ukendt')	 AS noejagtighedsklasse
			,registreringfra_[2][2]											 AS registreringfra
			,NULLIF(TRIM(d.sikkerhedshensyn), '')							 AS sikkerhedshensyn
			,vejledendedybde_[2][2]::numeric								 AS vejledendedybde
			,NULLIF(TRIM(d.bilag), '')										 AS bilag
			,NULLIF(TRIM(d.kontaktprofiltiltekniskespoergsmaal), '')		 AS kontaktprofiltiltekniskespoergsmaal
			,CASE
				WHEN ST_ZMFlag(d.geometri) < 2 -- No Z-coord
					OR (
						ST_ZMin(d.geometri) = 0
						AND ST_ZMax(d.geometri) = 0
					)
				THEN ST_Force3D(ST_Force2D(d.geometri), -99)
				ELSE d.geometri
			END																 AS geometri
			,NULLIF(TRIM(d.niveau), '')										 AS niveau
			,NULLIF(TRIM(d.tilknyttetledning), '')							 AS tilknyttetledning

			-- Vand
			,NULLIF(TRIM(d.type), '')										 AS type
			,NULLIF(TRIM(d.tapstedstype), '')								 AS tapstedstype
			,NULLIF(TRIM(d.anborsted), '')									 AS anborsted
			,bundkote_[2][2]::numeric										 AS bundkote
			,stutskote_[2][2]::numeric										 AS stutskote
			,topkote_[2][2]::numeric										 AS topkote



			-- META
			,etableringstidspunkt_[3][2]::boolean							 AS etableringstidspunkt_before
			,d.geometri_type												 AS geometri_type


			,'Format (Sendes til LER med værdier som NULL):'
			|| NULLIF(
				-- Ledningskomponent
					CASE
						WHEN COALESCE(etableringstidspunkt_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Etableringstidspunkt' || COALESCE(': ' || d.etableringstidspunkt, '')
						ELSE ''
					END
				|| CASE
						WHEN COALESCE(id_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- ID' || COALESCE(': ' || d.id, '')
						ELSE ''
					END
				|| CASE
						WHEN COALESCE(registreringfra_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Registrering fra' || COALESCE(': ' || d.registreringfra, '')
						ELSE ''
					END
				|| CASE
						WHEN COALESCE(vejledendedybde_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Vejledende dybde' || COALESCE(': ' || d.vejledendedybde, '')
						ELSE ''
					END

				-- Vand
				|| CASE
						WHEN COALESCE(bundkote_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Bundkote' || COALESCE(': ' || d.bundkote, '')
						ELSE ''
					END
				|| CASE
						WHEN COALESCE(stutskote_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Stutskote' || COALESCE(': ' || d.stutskote, '')
						ELSE ''
					END
				|| CASE
						WHEN COALESCE(topkote_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Topkote' || COALESCE(': ' || d.topkote, '')
						ELSE ''
					END

				,''
			) AS fejl_ler_format

		FROM data_mapping d
			-- Ledningskomponent
			,ler20.kontrol_tm_position(NULLIF(TRIM(d.etableringstidspunkt), '')) AS etableringstidspunkt_
			,ler20.kontrol_guid(NULLIF(TRIM(d.id), '')) AS id_
			,ler20.kontrol_datetime(NULLIF(TRIM(d.registreringfra), '')) AS registreringfra_
			,ler20.kontrol_numeric(NULLIF(TRIM(d.vejledendedybde), '')) AS vejledendedybde_

			-- Vand
			,ler20.kontrol_numeric(NULLIF(TRIM(d.bundkote), '')) AS bundkote_
			,ler20.kontrol_numeric(NULLIF(TRIM(d.stutskote), '')) AS stutskote_
			,ler20.kontrol_numeric(NULLIF(TRIM(d.topkote), '')) AS topkote_
	)

	,kontrol_ AS(
		SELECT
			f.ds_table											 AS ds_table
			,f.ds_table_pk_col									 AS ds_table_pk_col
			,f.ds_table_pk										 AS ds_table_pk

			,f.registreringaf									 AS registreringaf
			,f.ejerskab											 AS ejerskab

			-- Ledningskomponent
			,driftsstatus_.type									 AS driftsstatus
			,ejerskabsforhold_.type								 AS ejerskabsforhold
			,f.etableringstidspunkt								 AS etableringstidspunkt
			,fareklasse_.type									 AS fareklasse
			,f.id												 AS id
			,f.materiale::character varying(50)					 AS materiale
			,noejagtighedsklasse_.type							 AS noejagtighedsklasse
			,f.registreringfra									 AS registreringfra
			,f.sikkerhedshensyn::character varying(500)			 AS sikkerhedshensyn
			,CASE
				WHEN NOT(f.vejledendedybde < 0)
				THEN f.vejledendedybde::text
			END													 AS vejledendedybde
			,informationsressource_.id							 AS bilag
			,kontaktprofil_.id									 AS kontaktprofiltiltekniskespoergsmaal
			,ST_GeomFromText(geometri_[3][2])					 AS geometri
			,niveau_.type										 AS niveau
			,f.tilknyttetledning								 AS tilknyttetledning

			-- Vand
			,type_.type											 AS type
			,CASE
				WHEN NOT(
						NOT(
							COALESCE(type_.type, '') = 'tapsted'
						)
						AND tapstedstype_.type IS NOT NULL
				)
				THEN tapstedstype_.type
			END													 AS tapstedstype
			,CASE
				WHEN NOT(
						NOT(
							COALESCE(type_.type, '') = 'tilslutningspunkt'
						)
						AND anborsted_.type IS NOT NULL
				)
				THEN anborsted_.type
			END													 AS anborsted
			,CASE
				WHEN NOT(f.bundkote <= -99)
				THEN ROUND(f.bundkote::numeric, 4)::double precision::text
			END													 AS bundkote
			,CASE
				WHEN NOT(f.stutskote <= -99)
					AND NOT(
							NOT(
								COALESCE(type_.type, '') IN('tapsted', 'ventil')
							)
							AND f.stutskote IS NOT NULL
							AND f.stutskote > -99
					)
				THEN ROUND(f.stutskote::numeric, 4)::double precision::text
			END													 AS stutskote
			,CASE
				WHEN NOT(
						GREATEST(
							f.topkote
							,ST_ZMax(f.geometri)
						) <= -99
					)
				THEN ROUND(
						GREATEST(
							f.topkote
							,ST_ZMax(f.geometri)::numeric
						)
						,4
					)::double precision::text
			END													 AS topkote

			-- Kontaktprofil
			,kontaktprofil_.navn::text							 AS kontaktnavn
			,kontaktprofil_.telefonnummer::text					 AS kontakttelefonnummer
			,kontaktprofil_.mailadresse::text					 AS kontaktmailadresse



			-- META
			,f.etableringstidspunkt_before						 AS etableringstidspunkt_before
			,geometri_[1][2]::boolean							 AS geometri_valid
			,geometri_[2][2]									 AS geometri_not_valid_reason


			,f.fejl_ler_format									 AS fejl_ler_format

			,'Småfejl (Sendes til LER med værdier som NULL eller justeret):'
			|| NULLIF(
				-- Ledningskomponent
					CASE
						WHEN driftsstatus_.type IS NULL AND f.driftsstatus IS NOT NULL
						THEN E'\n- Driftsstatus' || COALESCE(': ' || f.driftsstatus, '')
						ELSE ''
					END
				|| CASE
						WHEN _ejerskabsforhold_.type IS NULL AND f.ejerskabsforhold IS NOT NULL
						THEN E'\n- Ejerskabsforhold' || COALESCE(': ' || f.ejerskabsforhold, '')
						ELSE ''
					END
				|| CASE
						WHEN fareklasse_.type IS NULL AND f.fareklasse IS NOT NULL
						THEN E'\n- Fareklasse' || COALESCE(': ' || f.fareklasse, '')
						ELSE ''
					END
				|| CASE
						WHEN LENGTH(f.materiale) > 50
						THEN E'\n- Materiale mere end 50 karakterer' || COALESCE(': ' || f.materiale, '')
						ELSE ''
					END
				|| CASE
						WHEN noejagtighedsklasse_.type IS NULL AND f.noejagtighedsklasse IS NOT NULL
						THEN E'\n- Nøjagtighedsklasse' || COALESCE(': ' || f.noejagtighedsklasse, '')
						ELSE ''
					END
				|| CASE
						WHEN LENGTH(f.sikkerhedshensyn) > 500
						THEN E'\n- Sikkerhedshensyn mere end 500 karakterer' || COALESCE(': ' || f.sikkerhedshensyn, '')
						ELSE ''
					END
				|| CASE
						WHEN f.vejledendedybde < 0
						THEN E'\n- Vejledende dybde: Negativ'
						ELSE ''
					END
				|| CASE
						WHEN informationsressource_.id IS NULL AND f.bilag IS NOT NULL
						THEN E'\n- Bilag' || COALESCE(': ' || f.bilag, '')
						ELSE ''
					END
				|| CASE
						WHEN kontaktprofil_.id IS NULL AND f.kontaktprofiltiltekniskespoergsmaal IS NOT NULL
						THEN E'\n- Kontakt' || COALESCE(': ' || f.kontaktprofiltiltekniskespoergsmaal, '')
						ELSE ''
					END
				|| CASE
						WHEN niveau_.type IS NULL AND f.niveau IS NOT NULL
						THEN E'\n- Niveau' || COALESCE(': ' || f.niveau, '')
						ELSE ''
					END

				-- Vand
				|| CASE
						WHEN type_.type IS NULL AND f.type IS NOT NULL
						THEN E'\n- Type' || COALESCE(': ' || f.type, '')
						ELSE ''
					END
				|| CASE
						WHEN tapstedstype_.type IS NULL AND f.tapstedstype IS NOT NULL
						THEN E'\n- Tapstedstype' || COALESCE(': ' || f.tapstedstype, '')
						ELSE ''
					END
				|| CASE
						WHEN NOT(
								COALESCE(type_.type, '') = 'tapsted'
							)
							AND tapstedstype_.type IS NOT NULL
						THEN E'\n- Tapstedstype: Men ikke tapsted' || COALESCE(': ' || type_.type, '')
						ELSE ''
					END
				|| CASE
						WHEN anborsted_.type IS NULL AND f.anborsted IS NOT NULL
						THEN E'\n- Anborsted' || COALESCE(': ' || f.anborsted, '')
						ELSE ''
					END
				|| CASE
						WHEN NOT(
								COALESCE(type_.type, '') = 'tilslutningspunkt'
							)
							AND anborsted_.type IS NOT NULL
						THEN E'\n- Anborsted: Men ikke tilslutningspunkt' || COALESCE(': ' || type_.type, '')
						ELSE ''
					END
				|| CASE
						WHEN f.bundkote <= -99
						THEN E'\n- Bundkote: Ukendt-værdi'
						ELSE ''
					END
				|| CASE
						WHEN NOT(f.bundkote <= -99)
							AND NOT(ST_ZMax(f.geometri) <= -99)
							AND ROUND(ST_ZMax(f.geometri)::numeric, 4) < ROUND(f.bundkote::numeric, 4)
						THEN E'\n- Bundkote: Z-koordinat mindre end bundkoten' || COALESCE(': ZMax: ' || ROUND(ST_ZMax(f.geometri)::numeric, 4) || COALESCE(' | Bundkote: ' || ROUND(f.bundkote::numeric, 4), ''), '')
						ELSE ''
					END
				|| CASE
						WHEN f.stutskote <= -99
						THEN E'\n- Stutskote: Ukendt-værdi'
						ELSE ''
					END
				|| CASE
						WHEN NOT(
								COALESCE(type_.type, '') IN('tapsted', 'ventil')
							)
							AND f.stutskote IS NOT NULL
							AND f.stutskote > -99
						THEN E'\n- Stutskote: Men ikke tapsted/ventil' || COALESCE(': ' || type_.type, '')
						ELSE ''
					END
				|| CASE
						WHEN f.topkote <= -99
						THEN E'\n- Topkote: Ukendt-værdi'
						ELSE ''
					END
				|| CASE
						WHEN NOT(f.topkote <= -99)
							AND NOT(ST_ZMax(f.geometri) <= -99)
							AND ROUND(ST_ZMax(f.geometri)::numeric, 4) < ROUND(f.topkote::numeric, 4)
						THEN E'\n- Topkote: Z-koordinat mindre end topkoten' || COALESCE(': ZMax: ' || ROUND(ST_ZMax(f.geometri)::numeric, 4) || COALESCE(' | Topkote: ' || ROUND(f.topkote::numeric, 4), ''), '')
						ELSE ''
					END
				|| CASE
						WHEN NOT(f.topkote <= -99)
							AND NOT(f.bundkote <= -99)
							AND ROUND(f.topkote::numeric, 4) < ROUND(f.bundkote::numeric, 4)
						THEN E'\n- Top-/Bundkote: Topkoten mindre end bundkoten' || COALESCE(': Topkote: ' || ROUND(f.topkote::numeric, 4) || COALESCE(' | Bundkote: ' || ROUND(f.bundkote::numeric, 4), ''), '')
						ELSE ''
					END

				,''
			) AS fejl_ler_minor

		FROM format_ f


		LEFT JOIN ler20.lst_ejerskabsforholdtype _ejerskabsforhold_ ON _ejerskabsforhold_.type::character varying(50) IN(f.ejerskabsforhold, LOWER(f.ejerskabsforhold))
			AND _ejerskabsforhold_.aktiv IS TRUE
		INNER JOIN COALESCE(_ejerskabsforhold_.type, 'ejet af udleverende ledningsejer') ejerskabsforhold_(type) ON TRUE

		-- Ledningskomponent
		LEFT JOIN ler20.lst_driftsstatus driftsstatus_ ON driftsstatus_.type::character varying(50) IN(f.driftsstatus, LOWER(f.driftsstatus))
			AND driftsstatus_.aktiv IS TRUE
		LEFT JOIN ler20.lst_fareklasse fareklasse_ ON fareklasse_.type::character varying(50) IN(f.fareklasse, LOWER(f.fareklasse))
			AND fareklasse_.aktiv IS TRUE
		LEFT JOIN ler20.lst_noejagtighedsklasse noejagtighedsklasse_ ON noejagtighedsklasse_.type::character varying(50) IN(f.noejagtighedsklasse, LOWER(f.noejagtighedsklasse))
			AND noejagtighedsklasse_.aktiv IS TRUE
		LEFT JOIN ler20.informationsressource() informationsressource_ ON informationsressource_.id = f.bilag
		LEFT JOIN ler20.lst_kontaktprofil kontaktprofil_ ON kontaktprofil_.id = f.kontaktprofiltiltekniskespoergsmaal
			AND kontaktprofil_.aktiv IS TRUE
		INNER JOIN ler20.kontrol_geometri(f.geometri, f.geometri_type) geometri_ ON TRUE
		LEFT JOIN ler20.lst_niveautype niveau_ ON niveau_.type::character varying(50) IN(f.niveau, LOWER(f.niveau))
			AND niveau_.aktiv IS TRUE

		-- Vand
		INNER JOIN ler20.kontrol_other(f.type) type_other ON TRUE
		LEFT JOIN ler20.lst_vandkomponenttype type_ ON type_.type::character varying(50) IN(f.type, LOWER(f.type), type_other[2][2], LOWER(type_other[2][2]))
			AND type_.aktiv IS TRUE
		LEFT JOIN ler20.lst_tapstedstype tapstedstype_ ON tapstedstype_.type::character varying(50) IN(f.tapstedstype, LOWER(f.tapstedstype))
			AND tapstedstype_.aktiv IS TRUE
		LEFT JOIN ler20.lst_anborstedtype anborsted_ ON anborsted_.type::character varying(50) IN(f.anborsted, LOWER(f.anborsted))
			AND anborsted_.aktiv IS TRUE
	)

SELECT
	ROW_NUMBER() OVER (ORDER BY
							k.ds_table
							,k.ds_table_pk_col
							,k.ds_table_pk
						)::int AS fid

	-- Meta info
	,k.ds_table::text
	,k.ds_table_pk_col::text
	,k.ds_table_pk::text

	,k.registreringaf::text
	,k.ejerskab::text

	,k.fejl_ler_format::text
	,k.fejl_ler_minor::text
	,('Større fejl (Sendes IKKE til LER):'
		|| NULLIF(
			-- Ledningskomponent
				CASE
					WHEN COALESCE(k.geometri_valid, FALSE) IS FALSE
					THEN E'\n- geometriDatatyperestriktion / Valid: ' || COALESCE(geometri_not_valid_reason, 'Ikke valid')
					ELSE ''
				END

			-- Vand
			|| CASE
					WHEN k.type IS NULL
					THEN E'\n- Type skal være angivet'
					ELSE ''
				END
			|| CASE
					WHEN NOT(
							COALESCE(k.type, '') = 'tilslutningspunkt'
						)
						AND k.anborsted IS NOT NULL
					THEN E'\n- anborstedTilladelse: Ikke tilslutningspunkt, men anborsted angivet, '
					ELSE ''
				END
			|| CASE
					WHEN NOT(
							COALESCE(k.type, '') IN('tapsted', 'ventil')
						)
						AND k.stutskote IS NOT NULL
					THEN E'\n- stutskoteTilladelse: Ikke tapsted/ventil, men stutskote angivet'
					ELSE ''
				END
			|| CASE
					WHEN NOT(
							COALESCE(k.type, '') = 'tapsted'
						)
						AND k.tapstedstype IS NOT NULL
					THEN E'\n- tapstedstypeTilladelse: Ikke tapsted, men tapstedstype angivet'
					ELSE ''
				END

			,''
		)
	)::text AS fejl_ler_major

	-- Ledningskomponent
	,NULLIF(k.driftsstatus::text, 'ukendt')::text AS driftsstatus
	,k.ejerskabsforhold::text
	,k.etableringstidspunkt::text
	,NULLIF(k.fareklasse::text, 'ukendt')::text AS fareklasse
	,k.id::text
	,k.materiale::text
	,NULLIF(k.noejagtighedsklasse::text, 'ukendt')::text AS noejagtighedsklasse
	,NULLIF(k.noejagtighedsklasse::text, 'ukendt')::text AS noejagtighedsklassevertikal -- NY
	,k.registreringfra::text
	,k.sikkerhedshensyn::text
	,k.vejledendedybde::text
	,k.bilag::text
	,k.kontaktprofiltiltekniskespoergsmaal::text
	,k.geometri::geometry(GeometryZ, 25832)
	,k.niveau::text
	,k.tilknyttetledning::text

	-- Vand
	,k.type::text
	,NULLIF(k.tapstedstype::text, 'ukendt')::text AS tapstedstype
	,NULLIF(k.anborsted::text, 'ukendt')::text AS anborsted
	,k.bundkote::text
	,k.stutskote::text
	,k.topkote::text
	,NULL::text AS udnyttelsesgrad -- NY

	-- Kontaktprofil
	,k.kontaktnavn::text
	,k.kontakttelefonnummer::text
	,k.kontaktmailadresse::text
FROM kontrol_ k;

END $BODY$;


ALTER FUNCTION ler20.vand_komponent_kontrol(
	geom_type text
	,x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.vand_komponent_kontrol(
	geom_type text
	,x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) TO PUBLIC;





CREATE OR REPLACE FUNCTION ler20.vand_komponent_punkt(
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

		-- ,registreringaf text
		-- ,ejerskab text

		-- ,fejl_ler_format text
		-- ,fejl_ler_minor text
		-- ,fejl_ler_major text

		-- Ledningskomponent
		,driftsstatus text
		,ejerskabsforhold text
		,etableringstidspunkt text
		,fareklasse text
		,id text
		,materiale text
		,noejagtighedsklasse text
		,noejagtighedsklassevertikal text
		,registreringfra text
		,sikkerhedshensyn text
		,vejledendedybde text
		,bilag text
		,kontaktprofiltiltekniskespoergsmaal text
		,geometri geometry(PointZ, 25832)
		,niveau text
		,tilknyttetledning text

		-- Vand
		,type text
		,tapstedstype text
		,anborsted text
		,bundkote text
		,stutskote text
		,topkote text
		,udnyttelsesgrad text

		-- Kontaktprofil
		,kontaktnavn text
		,kontakttelefonnummer text
		,kontaktmailadresse text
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

		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Ledningskomponent
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id
		,k.materiale
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra
		,k.sikkerhedshensyn
		,k.vejledendedybde
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal
		,k.geometri::geometry(PointZ, 25832)
		,k.niveau
		,k.tilknyttetledning

		-- Vand
		,k.type
		,k.tapstedstype
		,k.anborsted
		,k.bundkote
		,k.stutskote
		,k.topkote
		,k.udnyttelsesgrad -- NY

		-- Kontaktprofil
		,k.kontaktnavn
		,k.kontakttelefonnummer
		,k.kontaktmailadresse
FROM ler20.vand_komponent_kontrol(
	'ST_Point'
	,x_min
	,y_min
	,x_max
	,y_max
) k
WHERE k.fejl_ler_major IS NULL;

END $BODY$;


ALTER FUNCTION ler20.vand_komponent_punkt(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.vand_komponent_punkt(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) TO PUBLIC;





CREATE OR REPLACE FUNCTION ler20.vand_komponent_linje(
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

		-- ,registreringaf text
		-- ,ejerskab text

		-- ,fejl_ler_format text
		-- ,fejl_ler_minor text
		-- ,fejl_ler_major text

		-- Ledningskomponent
		,driftsstatus text
		,ejerskabsforhold text
		,etableringstidspunkt text
		,fareklasse text
		,id text
		,materiale text
		,noejagtighedsklasse text
		,noejagtighedsklassevertikal text
		,registreringfra text
		,sikkerhedshensyn text
		,vejledendedybde text
		,bilag text
		,kontaktprofiltiltekniskespoergsmaal text
		,geometri geometry(LineStringZ, 25832)
		,niveau text
		,tilknyttetledning text

		-- Vand
		,type text
		,tapstedstype text
		,anborsted text
		,bundkote text
		,stutskote text
		,topkote text
		,udnyttelsesgrad text

		-- Kontaktprofil
		,kontaktnavn text
		,kontakttelefonnummer text
		,kontaktmailadresse text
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

		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Ledningskomponent
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id
		,k.materiale
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra
		,k.sikkerhedshensyn
		,k.vejledendedybde
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal
		,k.geometri::geometry(LineStringZ, 25832)
		,k.niveau
		,k.tilknyttetledning

		-- Vand
		,k.type
		,k.tapstedstype
		,k.anborsted
		,k.bundkote
		,k.stutskote
		,k.topkote
		,k.udnyttelsesgrad -- NY

		-- Kontaktprofil
		,k.kontaktnavn
		,k.kontakttelefonnummer
		,k.kontaktmailadresse
FROM ler20.vand_komponent_kontrol(
	'ST_LineString'
	,x_min
	,y_min
	,x_max
	,y_max
) k
WHERE k.fejl_ler_major IS NULL;

END $BODY$;


ALTER FUNCTION ler20.vand_komponent_linje(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.vand_komponent_linje(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) TO PUBLIC;





CREATE OR REPLACE FUNCTION ler20.vand_komponent_polygon(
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

		-- ,registreringaf text
		-- ,ejerskab text

		-- ,fejl_ler_format text
		-- ,fejl_ler_minor text
		-- ,fejl_ler_major text

		-- Ledningskomponent
		,driftsstatus text
		,ejerskabsforhold text
		,etableringstidspunkt text
		,fareklasse text
		,id text
		,materiale text
		,noejagtighedsklasse text
		,noejagtighedsklassevertikal text
		,registreringfra text
		,sikkerhedshensyn text
		,vejledendedybde text
		,bilag text
		,kontaktprofiltiltekniskespoergsmaal text
		,geometri geometry(PolygonZ, 25832)
		,niveau text
		,tilknyttetledning text

		-- Vand
		,type text
		,tapstedstype text
		,anborsted text
		,bundkote text
		,stutskote text
		,topkote text
		,udnyttelsesgrad text

		-- Kontaktprofil
		,kontaktnavn text
		,kontakttelefonnummer text
		,kontaktmailadresse text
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

		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Ledningskomponent
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id
		,k.materiale
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra
		,k.sikkerhedshensyn
		,k.vejledendedybde
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal
		,k.geometri::geometry(PolygonZ, 25832)
		,k.niveau
		,k.tilknyttetledning

		-- Vand
		,k.type
		,k.tapstedstype
		,k.anborsted
		,k.bundkote
		,k.stutskote
		,k.topkote
		,k.udnyttelsesgrad -- NY

		-- Kontaktprofil
		,k.kontaktnavn
		,k.kontakttelefonnummer
		,k.kontaktmailadresse
FROM ler20.vand_komponent_kontrol(
	'ST_Polygon'
	,x_min
	,y_min
	,x_max
	,y_max
) k
WHERE k.fejl_ler_major IS NULL;

END $BODY$;


ALTER FUNCTION ler20.vand_komponent_polygon(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.vand_komponent_polygon(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) TO PUBLIC;



-- DROP VIEW IF EXISTS ler20.v__fejl_vand_komponent_punkt;
CREATE OR REPLACE VIEW ler20.v__fejl_vand_komponent_punkt AS

SELECT
		k.fid

		-- Meta info
		,k.ds_table
		,k.ds_table_pk_col
		,k.ds_table_pk

		,k.registreringaf
		,k.ejerskab

		,k.fejl_ler_format
		,k.fejl_ler_minor
		,k.fejl_ler_major

		-- Ledningskomponent
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id
		,k.materiale
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra
		,k.sikkerhedshensyn
		,k.vejledendedybde
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal
		,k.geometri::geometry(PointZ, 25832)
		,k.niveau
		,k.tilknyttetledning

		-- Vand
		,k.type
		,k.tapstedstype
		,k.anborsted
		,k.bundkote
		,k.stutskote
		,k.topkote
		,k.udnyttelsesgrad -- NY

		-- Kontaktprofil
		,k.kontaktnavn
		,k.kontakttelefonnummer
		,k.kontaktmailadresse
FROM ler20.vand_komponent_kontrol('ST_Point') k
WHERE k.fejl_ler_format IS NOT NULL
	OR k.fejl_ler_minor IS NOT NULL
	OR k.fejl_ler_major IS NOT NULL;

ALTER TABLE ler20.v__fejl_vand_komponent_punkt OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v__fejl_vand_komponent_punkt TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v__fejl_vand_komponent_linje;
CREATE OR REPLACE VIEW ler20.v__fejl_vand_komponent_linje AS

SELECT
		k.fid

		-- Meta info
		,k.ds_table
		,k.ds_table_pk_col
		,k.ds_table_pk

		,k.registreringaf
		,k.ejerskab

		,k.fejl_ler_format
		,k.fejl_ler_minor
		,k.fejl_ler_major

		-- Ledningskomponent
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id
		,k.materiale
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra
		,k.sikkerhedshensyn
		,k.vejledendedybde
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal
		,k.geometri::geometry(LineStringZ, 25832)
		,k.niveau
		,k.tilknyttetledning

		-- Vand
		,k.type
		,k.tapstedstype
		,k.anborsted
		,k.bundkote
		,k.stutskote
		,k.topkote
		,k.udnyttelsesgrad -- NY

		-- Kontaktprofil
		,k.kontaktnavn
		,k.kontakttelefonnummer
		,k.kontaktmailadresse
FROM ler20.vand_komponent_kontrol('ST_LineString') k
WHERE k.fejl_ler_format IS NOT NULL
	OR k.fejl_ler_minor IS NOT NULL
	OR k.fejl_ler_major IS NOT NULL;

ALTER TABLE ler20.v__fejl_vand_komponent_linje OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v__fejl_vand_komponent_linje TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v__fejl_vand_komponent_polygon;
CREATE OR REPLACE VIEW ler20.v__fejl_vand_komponent_polygon AS

SELECT
		k.fid

		-- Meta info
		,k.ds_table
		,k.ds_table_pk_col
		,k.ds_table_pk

		,k.registreringaf
		,k.ejerskab

		,k.fejl_ler_format
		,k.fejl_ler_minor
		,k.fejl_ler_major

		-- Ledningskomponent
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id
		,k.materiale
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra
		,k.sikkerhedshensyn
		,k.vejledendedybde
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal
		,k.geometri::geometry(PolygonZ, 25832)
		,k.niveau
		,k.tilknyttetledning

		-- Vand
		,k.type
		,k.tapstedstype
		,k.anborsted
		,k.bundkote
		,k.stutskote
		,k.topkote
		,k.udnyttelsesgrad -- NY

		-- Kontaktprofil
		,k.kontaktnavn
		,k.kontakttelefonnummer
		,k.kontaktmailadresse
FROM ler20.vand_komponent_kontrol('ST_Polygon') k
WHERE k.fejl_ler_format IS NOT NULL
	OR k.fejl_ler_minor IS NOT NULL
	OR k.fejl_ler_major IS NOT NULL;

ALTER TABLE ler20.v__fejl_vand_komponent_polygon OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v__fejl_vand_komponent_polygon TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v_vand_komponent_punkt;
CREATE OR REPLACE VIEW ler20.v_vand_komponent_punkt AS

SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Ledningskomponent
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id::uuid
		,k.materiale
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra::timestamp
		,k.sikkerhedshensyn
		,k.vejledendedybde::float
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal
		,k.geometri::geometry(PointZ, 25832)
		,k.niveau
		,k.tilknyttetledning

		-- Vand
		,REPLACE(k.type, 'other: ', '') AS type
		,k.tapstedstype
		,k.anborsted
		,k.bundkote::float
		,k.stutskote::float
		,k.topkote::float
		,k.udnyttelsesgrad::numeric(10,2)::float -- NY

		-- Kontaktprofil
		,k.kontaktnavn
		,k.kontakttelefonnummer
		,k.kontaktmailadresse

		-- NIRAS
		,CASE
			WHEN k.id IS NULL
			THEN k.fid
		END AS pkid
		,k.bilag::uuid AS informationsressourceid
FROM ler20.vand_komponent_punkt() k
RIGHT JOIN (SELECT '1') a ON TRUE;

ALTER TABLE ler20.v_vand_komponent_punkt OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v_vand_komponent_punkt TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v_vand_komponent_linje;
CREATE OR REPLACE VIEW ler20.v_vand_komponent_linje AS

SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Ledningskomponent
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id::uuid
		,k.materiale
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra::timestamp
		,k.sikkerhedshensyn
		,k.vejledendedybde::float
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal
		,k.geometri::geometry(LineStringZ, 25832)
		,k.niveau
		,k.tilknyttetledning

		-- Vand
		,REPLACE(k.type, 'other: ', '') AS type
		,k.tapstedstype
		,k.anborsted
		,k.bundkote::float
		,k.stutskote::float
		,k.topkote::float
		,k.udnyttelsesgrad::numeric(10,2)::float -- NY

		-- Kontaktprofil
		,k.kontaktnavn
		,k.kontakttelefonnummer
		,k.kontaktmailadresse

		-- NIRAS
		,CASE
			WHEN k.id IS NULL
			THEN k.fid
		END AS pkid
		,k.bilag::uuid AS informationsressourceid
FROM ler20.vand_komponent_linje() k
RIGHT JOIN (SELECT '1') a ON TRUE;

ALTER TABLE ler20.v_vand_komponent_linje OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v_vand_komponent_linje TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v_vand_komponent_polygon;
CREATE OR REPLACE VIEW ler20.v_vand_komponent_polygon AS

SELECT
		k.fid

		-- Meta info
		-- ,k.ds_table
		-- ,k.ds_table_pk_col
		-- ,k.ds_table_pk

		-- ,k.registreringaf
		-- ,k.ejerskab

		-- ,k.fejl_ler_format
		-- ,k.fejl_ler_minor
		-- ,k.fejl_ler_major

		-- Ledningskomponent
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id::uuid
		,k.materiale
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra::timestamp
		,k.sikkerhedshensyn
		,k.vejledendedybde::float
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal
		,k.geometri::geometry(PolygonZ, 25832)
		,k.niveau
		,k.tilknyttetledning

		-- Vand
		,REPLACE(k.type, 'other: ', '') AS type
		,k.tapstedstype
		,k.anborsted
		,k.bundkote::float
		,k.stutskote::float
		,k.topkote::float
		,k.udnyttelsesgrad::numeric(10,2)::float -- NY

		-- Kontaktprofil
		,k.kontaktnavn
		,k.kontakttelefonnummer
		,k.kontaktmailadresse

		-- NIRAS
		,CASE
			WHEN k.id IS NULL
			THEN k.fid
		END AS pkid
		,k.bilag::uuid AS informationsressourceid
FROM ler20.vand_komponent_polygon() k
RIGHT JOIN (SELECT '1') a ON TRUE;

ALTER TABLE ler20.v_vand_komponent_polygon OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v_vand_komponent_polygon TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;







