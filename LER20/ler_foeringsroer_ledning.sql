-- DROP VIEW IF EXISTS ler20.v_foeringsroer_ledning_linje;

-- DROP VIEW IF EXISTS ler20.v__fejl_foeringsroer_ledning_linje;


-- DROP FUNCTION IF EXISTS ler20.foeringsroer_ledning_linje(
	-- x_min double precision
	-- ,y_min double precision
	-- ,x_max double precision
	-- ,y_max double precision
-- ) CASCADE;


-- DROP FUNCTION IF EXISTS ler20.foeringsroer_ledning_kontrol(
	-- geom_type text
	-- ,x_min double precision
	-- ,y_min double precision
	-- ,x_max double precision
	-- ,y_max double precision
-- ) CASCADE;

CREATE OR REPLACE FUNCTION ler20.foeringsroer_ledning_kontrol(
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

		-- LedningEllerLedningstrace
		,driftsstatus text
		,ejerskabsforhold text
		,etableringstidspunkt text
		,fareklasse text
		,id text
		,indtegningsmetode text
		,noejagtighedsklasse text
		,noejagtighedsklassevertikal text
		,registreringfra text
		,sikkerhedshensyn text
		,vejledendedybde text
		,bilag text
		,kontaktprofiltiltekniskespoergsmaal text

		-- Ledning
		,geometri geometry(GeometryZ, 25832)
		,niveau text
		,indeholderledninger text
		,ledningsetableringsmetode text
		,liggeriledning text
		,udvendigdiameter text
		,udvendigfarve text
		,udvendigmateriale text
		,indeholdtledning text
		,startkomponent text
		,slutkomponent text

		-- Rørledning
		,tvaersnitsform text
		,udnyttelsesgrad text
		,udvendigbredde text
		,udvendighoejde text

		-- Føringsrør
		,forsyningsart text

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

			-- LedningEllerLedningstrace
			,NULL::text										 AS driftsstatus
			,NULL::text										 AS ejerskabsforhold
			,NULL::text										 AS etableringstidspunkt
			,NULL::text										 AS fareklasse
			,NULL::text										 AS id
			,NULL::text										 AS indtegningsmetode
			,NULL::text										 AS noejagtighedsklasse
			,NULL::text										 AS registreringfra
			,NULL::text										 AS sikkerhedshensyn
			,NULL::text										 AS vejledendedybde
			,NULL::text										 AS bilag
			,NULL::text										 AS kontaktprofiltiltekniskespoergsmaal

			-- Ledning
			,NULL::geometry(GeometryZ, 25832)				 AS geometri
			,NULL::text										 AS niveau
			,NULL::text										 AS indeholderledninger
			,NULL::text										 AS ledningsetableringsmetode
			,NULL::text										 AS liggeriledning
			,NULL::text										 AS udvendigdiameter
			,NULL::text										 AS udvendigfarve
			,NULL::text										 AS udvendigmateriale
			,NULL::text										 AS indeholdtledning
			,NULL::text										 AS startkomponent
			,NULL::text										 AS slutkomponent

			-- Rørledning
			,NULL::text										 AS tvaersnitsform
			,NULL::text										 AS udvendigbredde
			,NULL::text										 AS udvendighoejde

			-- Føringsrør
			,NULL::text										 AS forsyningsart
			,NULL::text										 AS forsyningsart_primary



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
			'ler20.f_foeringsroer_ledning_linje'			 AS ds_table
			,'id'::text										 AS ds_table_pk_col
			,d.id::text										 AS ds_table_pk

			,d.registreringaf::text							 AS registreringaf
			,d.ejerskab::text								 AS ejerskab

			-- LedningEllerLedningstrace
			,d.driftsstatus::text							 AS driftsstatus
			,d.ejerskabsforhold::text						 AS ejerskabsforhold
			,d.etableringstidspunkt::text					 AS etableringstidspunkt
			,d.fareklasse::text								 AS fareklasse
			,d.id::text										 AS id
			,d.indtegningsmetode::text						 AS indtegningsmetode
			,d.noejagtighedsklasse::text					 AS noejagtighedsklasse
			,d.registreringfra::text						 AS registreringfra
			,d.sikkerhedshensyn::text						 AS sikkerhedshensyn
			,d.vejledendedybde::text						 AS vejledendedybde
			,d.bilag::text									 AS bilag
			,d.kontaktprofiltiltekniskespoergsmaal::text	 AS kontaktprofiltiltekniskespoergsmaal

			-- Ledning
			,d.geometri::geometry(GeometryZ, 25832)			 AS geometri
			,d.niveau::text									 AS niveau
			,d.indeholderledninger::text					 AS indeholderledninger
			,d.ledningsetableringsmetode::text				 AS ledningsetableringsmetode
			,d.liggeriledning::text							 AS liggeriledning
			,d.udvendigdiameter::text						 AS udvendigdiameter
			,d.udvendigfarve::text							 AS udvendigfarve
			,d.udvendigmateriale::text						 AS udvendigmateriale
			,d.indeholdtledning::text						 AS indeholdtledning
			,d.startkomponent::text							 AS startkomponent
			,d.slutkomponent::text							 AS slutkomponent

			-- Rørledning
			,d.tvaersnitsform::text							 AS tvaersnitsform
			,d.udvendigbredde::text							 AS udvendigbredde
			,d.udvendighoejde::text							 AS udvendighoejde

			-- Føringsrør
			,d.forsyningsart_nonprimary::text				 AS forsyningsart
			,d.forsyningsart::text							 AS forsyningsart_primary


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
			,ler20.f_foeringsroer_ledning_linje d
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

			-- LedningEllerLedningstrace
			,COALESCE(NULLIF(TRIM(d.driftsstatus), ''), 'ukendt')			 AS driftsstatus
			,NULLIF(TRIM(d.ejerskabsforhold), '')							 AS ejerskabsforhold
			,etableringstidspunkt_[2][2]									 AS etableringstidspunkt
			,COALESCE(NULLIF(TRIM(d.fareklasse), ''), 'ukendt')				 AS fareklasse
			,id_[2][2]														 AS id
			,NULLIF(TRIM(d.indtegningsmetode), '')							 AS indtegningsmetode
			,COALESCE(NULLIF(TRIM(d.noejagtighedsklasse), ''), 'ukendt')	 AS noejagtighedsklasse
			,registreringfra_[2][2]											 AS registreringfra
			,NULLIF(TRIM(d.sikkerhedshensyn), '')							 AS sikkerhedshensyn
			,vejledendedybde_[2][2]::numeric								 AS vejledendedybde
			,NULLIF(TRIM(d.bilag), '')										 AS bilag
			,NULLIF(TRIM(d.kontaktprofiltiltekniskespoergsmaal), '')		 AS kontaktprofiltiltekniskespoergsmaal

			-- Ledning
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
			,indeholderledninger_[2][2]										 AS indeholderledninger
			,NULLIF(TRIM(d.ledningsetableringsmetode), '')					 AS ledningsetableringsmetode
			,liggeriledning_[2][2]											 AS liggeriledning
			,udvendigdiameter_[2][2]::numeric								 AS udvendigdiameter
			,NULLIF(TRIM(d.udvendigfarve), '')								 AS udvendigfarve
			,NULLIF(TRIM(d.udvendigmateriale), '')							 AS udvendigmateriale
			,NULLIF(TRIM(d.indeholdtledning), '')							 AS indeholdtledning
			,NULLIF(TRIM(d.startkomponent), '')								 AS startkomponent
			,NULLIF(TRIM(d.slutkomponent), '')								 AS slutkomponent

			-- Rørledning
			,COALESCE(NULLIF(TRIM(d.tvaersnitsform), ''), 'ukendt')			 AS tvaersnitsform
			,udvendigbredde_[2][2]::numeric									 AS udvendigbredde
			,udvendighoejde_[2][2]::numeric									 AS udvendighoejde

			-- Føringsrør
			,NULLIF(
				ARRAY( -- Sikr at liste kun har unikke værdier, behold rækkefølge
					SELECT
						a.array_
					FROM (
						SELECT DISTINCT
							MIN(order_) AS order_
							,array_
						FROM UNNEST(
							forsyningsart_
						) WITH ORDINALITY u(array_, order_)
						GROUP BY array_
					) a
					ORDER BY a.order_
				),
				'{}'
			)																 AS forsyningsart



			-- META
			,etableringstidspunkt_[3][2]::boolean							 AS etableringstidspunkt_before
			,d.geometri_type												 AS geometri_type


			,'Format (Sendes til LER med værdier som NULL):'
			|| NULLIF(
				-- LedningEllerLedningstrace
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

				-- Ledning
				|| CASE
						WHEN COALESCE(indeholderledninger_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Indeholder ledning' || COALESCE(': ' || d.indeholderledninger, '')
						ELSE ''
					END
				|| CASE
						WHEN COALESCE(liggeriledning_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Ligger i ledning' || COALESCE(': ' || d.liggeriledning, '')
						ELSE ''
					END
				|| CASE
						WHEN COALESCE(udvendigdiameter_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Udvendig diameter' || COALESCE(': ' || d.udvendigdiameter, '')
						ELSE ''
					END

				-- Rørledning
				|| CASE
						WHEN COALESCE(udvendigbredde_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Udvendig bredde' || COALESCE(': ' || d.udvendigbredde, '')
						ELSE ''
					END
				|| CASE
						WHEN COALESCE(udvendighoejde_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Udvendig højde' || COALESCE(': ' || d.udvendighoejde, '')
						ELSE ''
					END

				-- Føringsrør
				|| CASE
						WHEN COALESCE(_forsyningsart_[1][2]::boolean, TRUE) IS FALSE
						THEN E'\n- Forsyningsart' || COALESCE(': ' || d.forsyningsart, '')
						ELSE ''
					END

				,''
			) AS fejl_ler_format

		FROM data_mapping d
			-- LedningEllerLedningstrace
			,ler20.kontrol_tm_position(NULLIF(TRIM(d.etableringstidspunkt), '')) AS etableringstidspunkt_
			,ler20.kontrol_guid(NULLIF(TRIM(d.id), '')) AS id_
			,ler20.kontrol_datetime(NULLIF(TRIM(d.registreringfra), '')) AS registreringfra_
			,ler20.kontrol_numeric(NULLIF(TRIM(d.vejledendedybde), '')) AS vejledendedybde_

			-- Ledning
			,ler20.kontrol_boolean(NULLIF(TRIM(d.indeholderledninger), '')) AS indeholderledninger_
			,ler20.kontrol_boolean(NULLIF(TRIM(d.liggeriledning), '')) AS liggeriledning_
			,ler20.kontrol_numeric(NULLIF(TRIM(d.udvendigdiameter), '')) AS udvendigdiameter_

			-- Rørledning
			,ler20.kontrol_numeric(NULLIF(TRIM(d.udvendigbredde), '')) AS udvendigbredde_
			,ler20.kontrol_numeric(NULLIF(TRIM(d.udvendighoejde), '')) AS udvendighoejde_

			-- Føringsrør
			,ler20.kontrol_array(NULLIF(TRIM(d.forsyningsart), '')) AS _forsyningsart_
			,array_remove(
				NULLIF(TRIM(d.forsyningsart_primary), '')
					|| _forsyningsart_[2][2]::text[]
				,NULL
			) forsyningsart_
	)

	,kontrol_ AS(
		SELECT
			f.ds_table											 AS ds_table
			,f.ds_table_pk_col									 AS ds_table_pk_col
			,f.ds_table_pk										 AS ds_table_pk

			,f.registreringaf									 AS registreringaf
			,f.ejerskab											 AS ejerskab

			-- LedningEllerLedningstrace
			,driftsstatus_.type									 AS driftsstatus
			,ejerskabsforhold_.type								 AS ejerskabsforhold
			,f.etableringstidspunkt								 AS etableringstidspunkt
			,fareklasse_.type									 AS fareklasse
			,f.id												 AS id
			,indtegningsmetode_.type							 AS indtegningsmetode
			,noejagtighedsklasse_.type							 AS noejagtighedsklasse
			,f.registreringfra									 AS registreringfra
			,f.sikkerhedshensyn::character varying(500)			 AS sikkerhedshensyn
			,CASE
				WHEN NOT(f.vejledendedybde < 0)
				THEN f.vejledendedybde::text
				WHEN f.etableringstidspunkt_before IS FALSE
					AND ST_ZMin(f.geometri) <= -99
					AND NOT(
						ejerskabsforhold_.type = 'ejet af udleverende ledningsejer'
						AND driftsstatus_.type != 'under etablering'
						AND forsyningsart_.type[1] IN('el', 'telekommunikation')
					)
				THEN 'ukendt'
			END													 AS vejledendedybde
			,informationsressource_.id							 AS bilag
			,kontaktprofil_.id									 AS kontaktprofiltiltekniskespoergsmaal

			-- Ledning
			,ST_GeomFromText(geometri_[3][2])					 AS geometri
			,niveau_.type										 AS niveau
			,f.indeholderledninger								 AS indeholderledninger
			,ledningsetableringsmetode_.type					 AS ledningsetableringsmetode
			,f.liggeriledning									 AS liggeriledning
			,CASE
				WHEN tvaersnitsform_.type = 'cirkulær'
				THEN CASE
						WHEN NOT(f.udvendigdiameter <= 0)
						THEN f.udvendigdiameter::text
						WHEN f.etableringstidspunkt_before IS FALSE
							AND NOT(
								ejerskabsforhold_.type = 'ejet af udleverende ledningsejer'
								AND driftsstatus_.type != 'under etablering'
							)
						THEN 'ukendt'
					END
			END													 AS udvendigdiameter
			,f.udvendigfarve::character varying(50)				 AS udvendigfarve
			,f.udvendigmateriale::character varying(50)			 AS udvendigmateriale
			,f.indeholdtledning									 AS indeholdtledning
			,f.startkomponent									 AS startkomponent
			,f.slutkomponent									 AS slutkomponent

			-- Rørledning
			,tvaersnitsform_.type								 AS tvaersnitsform
			,CASE
				WHEN tvaersnitsform_.type != 'cirkulær'
				THEN CASE
						WHEN NOT(f.udvendigbredde <= 0)
						THEN f.udvendigbredde::text
						WHEN f.etableringstidspunkt_before IS FALSE
							AND NOT(
								ejerskabsforhold_.type = 'ejet af udleverende ledningsejer'
								AND driftsstatus_.type != 'under etablering'
							)
						THEN 'ukendt'
					END
			END													 AS udvendigbredde
			,CASE
				WHEN tvaersnitsform_.type != 'cirkulær'
				THEN CASE
						WHEN NOT(f.udvendighoejde <= 0)
						THEN f.udvendighoejde::text
						WHEN f.etableringstidspunkt_before IS FALSE
							AND NOT(
								ejerskabsforhold_.type = 'ejet af udleverende ledningsejer'
								AND driftsstatus_.type != 'under etablering'
							)
						THEN 'ukendt'
					END
			END													 AS udvendighoejde

			-- Føringsrør
			,forsyningsart_.type								 AS forsyningsart

			-- Kontaktprofil
			,kontaktprofil_.navn::text							 AS kontaktnavn
			,kontaktprofil_.telefonnummer::text					 AS kontakttelefonnummer
			,kontaktprofil_.mailadresse::text					 AS kontaktmailadresse



			-- META
			,f.etableringstidspunkt_before						 AS etableringstidspunkt_before
			,geometri_[1][2]::boolean							 AS geometri_valid
			,geometri_[2][2]									 AS geometri_not_valid_reason
			,ST_ZMin(f.geometri)								 AS geometri_z_min


			,f.fejl_ler_format									 AS fejl_ler_format

			,'Småfejl (Sendes til LER med værdier som NULL eller justeret):'
			|| NULLIF(
				-- LedningEllerLedningstrace
					CASE
						WHEN _driftsstatus_.type IS NULL AND f.driftsstatus IS NOT NULL
						THEN E'\n- Driftsstatus' || COALESCE(': ' || f.driftsstatus, '')
						ELSE ''
					END
				|| CASE
						WHEN _ejerskabsforhold_.type IS NULL AND f.ejerskabsforhold IS NOT NULL
						THEN E'\n- Ejerskabsforhold' || COALESCE(': ' || f.ejerskabsforhold, '')
						ELSE ''
					END
				|| CASE
						WHEN _fareklasse_.type IS NULL AND f.fareklasse IS NOT NULL
						THEN E'\n- Fareklasse' || COALESCE(': ' || f.fareklasse, '')
						ELSE ''
					END
				|| CASE
						WHEN _indtegningsmetode_.type IS NULL AND f.indtegningsmetode IS NOT NULL
						THEN E'\n- Indtegningsmetode' || COALESCE(': ' || f.indtegningsmetode, '')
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

				-- Ledning
				|| CASE
						WHEN niveau_.type IS NULL AND f.niveau IS NOT NULL
						THEN E'\n- Niveau' || COALESCE(': ' || f.niveau, '')
						ELSE ''
					END
				|| CASE
						WHEN ledningsetableringsmetode_.type IS NULL AND f.ledningsetableringsmetode IS NOT NULL
						THEN E'\n- Ledningsetableringsmetode' || COALESCE(': ' || f.ledningsetableringsmetode, '')
						ELSE ''
					END
				|| CASE
						WHEN f.udvendigdiameter <= 0
						THEN E'\n- Udvendig diameter: Negativ eller 0'
						ELSE ''
					END
				|| CASE
						WHEN LENGTH(f.udvendigfarve) > 50
						THEN E'\n- Udvendig farve mere end 50 karakterer' || COALESCE(': ' || f.udvendigfarve, '')
						ELSE ''
					END
				|| CASE
						WHEN LENGTH(f.udvendigmateriale) > 50
						THEN E'\n- Udvendig materiale mere end 50 karakterer' || COALESCE(': ' || f.udvendigmateriale, '')
						ELSE ''
					END

				-- Rørledning
				|| CASE
						WHEN _tvaersnitsform_.type IS NULL AND f.tvaersnitsform IS NOT NULL
						THEN E'\n- Tværsnitsform' || COALESCE(': ' || f.tvaersnitsform, '')
						ELSE ''
					END
				|| CASE
						WHEN tvaersnitsform_.type != 'cirkulær'
							AND f.udvendigdiameter IS NOT NULL
							AND f.udvendigdiameter > 0
						THEN E'\n- Udvendig diameter: Ikke cirkulær'
						ELSE ''
					END
				|| CASE
						WHEN f.udvendigbredde <= 0
						THEN E'\n- Udvendig bredde: Negativ eller 0'
						ELSE ''
					END
				|| CASE
						WHEN tvaersnitsform_.type = 'cirkulær'
							AND f.udvendigbredde IS NOT NULL
							AND f.udvendigbredde > 0
						THEN E'\n- Udvendig bredde: Cirkulær'
						ELSE ''
					END
				|| CASE
						WHEN f.udvendighoejde <= 0
						THEN E'\n- Udvendig højde: Negativ eller 0'
						ELSE ''
					END
				|| CASE
						WHEN tvaersnitsform_.type = 'cirkulær'
							AND f.udvendighoejde IS NOT NULL
							AND f.udvendighoejde > 0
						THEN E'\n- Udvendig højde: Cirkulær'
						ELSE ''
					END

				-- Føringsrør
				|| CASE
						WHEN COALESCE(array_length(forsyningsart_.type, 1), 0) != COALESCE(array_length(f.forsyningsart, 1), 0)
						THEN E'\n- Forsyningsart' || COALESCE(': ' || array_to_string(f.forsyningsart, ';'), '')
						ELSE ''
					END

				,''
			) AS fejl_ler_minor

		FROM format_ f


		LEFT JOIN ler20.lst_ejerskabsforholdtype _ejerskabsforhold_ ON _ejerskabsforhold_.type::character varying(50) IN(f.ejerskabsforhold, LOWER(f.ejerskabsforhold))
			AND _ejerskabsforhold_.aktiv IS TRUE
		INNER JOIN COALESCE(_ejerskabsforhold_.type, 'ejet af udleverende ledningsejer') ejerskabsforhold_(type) ON TRUE

		-- LedningEllerLedningstrace
		LEFT JOIN ler20.lst_driftsstatus _driftsstatus_ ON _driftsstatus_.type::character varying(50) IN(f.driftsstatus, LOWER(f.driftsstatus))
			AND _driftsstatus_.aktiv IS TRUE
			AND NOT(
				f.etableringstidspunkt_before IS FALSE
				AND _driftsstatus_.type = 'ukendt'
			)
		INNER JOIN COALESCE(_driftsstatus_.type, 'ukendt') driftsstatus_(type) ON TRUE

		LEFT JOIN ler20.lst_fareklasse _fareklasse_ ON _fareklasse_.type::character varying(50) IN(f.fareklasse, LOWER(f.fareklasse))
			AND _fareklasse_.aktiv IS TRUE
			AND NOT(
				f.etableringstidspunkt_before IS FALSE
				AND _fareklasse_.type = 'ukendt'
			)
		INNER JOIN COALESCE(_fareklasse_.type, 'ukendt') fareklasse_(type) ON TRUE

		LEFT JOIN ler20.lst_indtegningsmetodetype _indtegningsmetode_ ON _indtegningsmetode_.type::character varying(50) IN(f.indtegningsmetode, LOWER(f.indtegningsmetode))
			AND _indtegningsmetode_.aktiv IS TRUE
		INNER JOIN COALESCE(_indtegningsmetode_.type, 'nøjagtigt') indtegningsmetode_(type) ON TRUE
		LEFT JOIN ler20.lst_noejagtighedsklasse noejagtighedsklasse_ ON noejagtighedsklasse_.type::character varying(50) IN(f.noejagtighedsklasse, LOWER(f.noejagtighedsklasse))
			AND noejagtighedsklasse_.aktiv IS TRUE
			AND NOT(
				f.etableringstidspunkt_before IS FALSE
				AND ejerskabsforhold_.type = 'ejet af udleverende ledningsejer'
				AND noejagtighedsklasse_.type = 'ukendt'
			)
		LEFT JOIN ler20.informationsressource() informationsressource_ ON informationsressource_.id = f.bilag
		LEFT JOIN ler20.lst_kontaktprofil kontaktprofil_ ON kontaktprofil_.id = f.kontaktprofiltiltekniskespoergsmaal
			AND kontaktprofil_.aktiv IS TRUE

		-- Ledning
		INNER JOIN ler20.kontrol_geometri(f.geometri, f.geometri_type) geometri_ ON TRUE
		LEFT JOIN ler20.lst_niveautype niveau_ ON niveau_.type::character varying(50) IN(f.niveau, LOWER(f.niveau))
			AND niveau_.aktiv IS TRUE
		LEFT JOIN ler20.lst_ledningsetableringsmetodetype ledningsetableringsmetode_ ON ledningsetableringsmetode_.type::character varying(50) IN(f.ledningsetableringsmetode, LOWER(f.ledningsetableringsmetode))
			AND ledningsetableringsmetode_.aktiv IS TRUE

		-- Rørledning
		INNER JOIN ler20.kontrol_other(f.tvaersnitsform) tvaersnitsform_other ON TRUE
		LEFT JOIN ler20.lst_tvaersnitsformtype _tvaersnitsform_ ON _tvaersnitsform_.type::character varying(50) IN(f.tvaersnitsform, LOWER(f.tvaersnitsform), tvaersnitsform_other[2][2], LOWER(tvaersnitsform_other[2][2]))
			AND _tvaersnitsform_.aktiv IS TRUE
		INNER JOIN COALESCE(_tvaersnitsform_.type, 'ukendt') tvaersnitsform_(type) ON TRUE

		-- Føringsrør
		LEFT JOIN LATERAL(
			SELECT
				array_agg(forsyningsart_.type::text ORDER BY u.order_) AS type
			FROM UNNEST(f.forsyningsart) WITH ORDINALITY u(forsyningsart, order_)
				INNER JOIN ler20.kontrol_other(u.forsyningsart) forsyningsart_other ON TRUE
				INNER JOIN ler20.lst_forsyningsart forsyningsart_ ON forsyningsart_.type::character varying(50) IN(u.forsyningsart, LOWER(u.forsyningsart), forsyningsart_other[2][2], LOWER(forsyningsart_other[2][2]))
					AND forsyningsart_.aktiv IS TRUE
		) forsyningsart_ ON TRUE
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
			-- LedningEllerLedningstrace
				CASE
					WHEN k.driftsstatus IS NULL
					THEN E'\n- Driftsstatus skal være angivet'
					ELSE ''
				END
			|| CASE
					WHEN k.etableringstidspunkt IS NULL
					THEN E'\n- Etableringstidspunkt skal være angivet'
					ELSE ''
				END
			|| CASE
					WHEN k.fareklasse IS NULL
					THEN E'\n- Fareklasse skal være angivet'
					ELSE ''
				END

			-- Ledning
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.driftsstatus = 'ukendt'
					THEN E'\n- driftsstatusVoidrestriktion: Efter skæringsdato, men ukendt driftsstatus'
					ELSE ''
				END
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.fareklasse = 'ukendt'
					THEN E'\n- fareklasseVoidrestriktion: Efter skæringsdato, men ukendt fareklasse'
					ELSE ''
				END
			|| CASE
					WHEN COALESCE(k.geometri_valid, FALSE) IS FALSE
					THEN E'\n- geometriBetingelse / geometriDatatyperestriktion / Valid: ' || COALESCE(geometri_not_valid_reason, 'Ikke valid')
					ELSE ''
				END
			|| CASE
					WHEN k.noejagtighedsklasse IS NULL
					THEN E'\n- nøjagtighedsklasseBetingelse: Nøjagtighedsklasse skal være angivet'
					ELSE ''
				END
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.ejerskabsforhold = 'ejet af udleverende ledningsejer'
						AND k.noejagtighedsklasse = 'ukendt'
					THEN E'\n- nøjagtighedsklasseVoidrestriktion: Efter skæringsdato og egen ledning, men ukendt nøjagtighedsklasse'
					ELSE ''
				END
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.ejerskabsforhold = 'ejet af udleverende ledningsejer'
						AND k.driftsstatus != 'under etablering'
						AND k.udvendigdiameter = 'ukendt'
					THEN E'\n- udvendigDiameterVoidrestriktion: Efter skæringsdato, egen ledning og ikke under etablering, men ukendt udvendig diameter'
					ELSE ''
				END

			-- Rørledning
			|| CASE
					WHEN k.tvaersnitsform IS NULL
					THEN E'\n- Tværsnitsform skal være angivet'
					ELSE ''
				END
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.tvaersnitsform != 'cirkulær'
						AND k.udvendigbredde IS NULL
					THEN E'\n- udvendigBreddeBetingelse: Efter skæringsdato og ikke cirkulær, men uden udvendig bredde'
					ELSE ''
				END
			|| CASE
					WHEN k.tvaersnitsform = 'cirkulær'
						AND k.udvendigbredde IS NOT NULL
					THEN E'\n- udvendigBreddeBetingelse: Cirkulær, men udvendig bredde angivet'
					ELSE ''
				END
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.ejerskabsforhold = 'ejet af udleverende ledningsejer'
						AND k.driftsstatus != 'under etablering'
						AND k.udvendigbredde = 'ukendt'
					THEN E'\n- udvendigBreddeVoidrestriktion: Efter skæringsdato, egen ledning og ikke under etablering, men ukendt udvendig bredde'
					ELSE ''
				END
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.tvaersnitsform = 'cirkulær'
						AND k.udvendigdiameter IS NULL
					THEN E'\n- udvendigDiameterBetingelse: Efter skæringsdato og cirkulær, men uden udvendig diameter'
					ELSE ''
				END
			|| CASE
					WHEN k.tvaersnitsform != 'cirkulær'
						AND k.udvendigdiameter IS NOT NULL
					THEN E'\n- udvendigDiameterBetingelse: Ikke cirkulær, men udvendig diameter angivet'
					ELSE ''
				END
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.tvaersnitsform != 'cirkulær'
						AND k.udvendighoejde IS NULL
					THEN E'\n- udvendigHøjdeBetingelse: Efter skæringsdato og ikke cirkulær, men uden udvendig højde'
					ELSE ''
				END
			|| CASE
					WHEN k.tvaersnitsform = 'cirkulær'
						AND k.udvendighoejde IS NOT NULL
					THEN E'\n- udvendigHøjdeBetingelse: Cirkulær, men udvendig højde angivet'
					ELSE ''
				END
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.ejerskabsforhold = 'ejet af udleverende ledningsejer'
						AND k.driftsstatus != 'under etablering'
						AND k.udvendighoejde = 'ukendt'
					THEN E'\n- udvendigHøjdeVoidrestriktion: Efter skæringsdato, egen ledning og ikke under etablering, men ukendt udvendig højde'
					ELSE ''
				END

			-- Føringsrør
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.ejerskabsforhold = 'ejet af udleverende ledningsejer'
						AND k.driftsstatus != 'under etablering'
						AND COALESCE(k.forsyningsart[1], '') NOT IN('el', 'telekommunikation')
						AND k.geometri_z_min <= -99
					THEN E'\n- geometriVertikaleKoordinaterRestriktion: Efter skæringsdato, egen ledning og ikke under etablering, men ukendt (-99) Z-koordinat'
					ELSE ''
				END
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.geometri_z_min <= -99
						AND k.forsyningsart[1] IN('el', 'telekommunikation')
						AND k.vejledendedybde IS NULL
					THEN E'\n- vejledendeDybdeBetingelse: Efter skæringsdato, ukendt (-99) Z-koordinat og el/tele som primær forsyningsart, men uden vejledende dybde'
					ELSE ''
				END
			|| CASE
					WHEN k.etableringstidspunkt_before IS FALSE
						AND k.ejerskabsforhold = 'ejet af udleverende ledningsejer'
						AND k.driftsstatus != 'under etablering'
						AND k.geometri_z_min <= -99
						AND k.forsyningsart[1] IN('el', 'telekommunikation')
						AND k.vejledendedybde = 'ukendt'
					THEN E'\n- vejledendeDybdeVoidrestriktion: Efter skæringsdato, egen ledning, ikke under etablering, ukendt (-99) Z-koordinat og el/tele som primær forsyningsart, men ukendt vejledende dybde'
					ELSE ''
				END

			,''
		)
	)::text AS fejl_ler_major

	-- LedningEllerLedningstrace
	,NULLIF(k.driftsstatus::text, 'ukendt')::text AS driftsstatus
	,k.ejerskabsforhold::text
	,k.etableringstidspunkt::text
	,NULLIF(k.fareklasse::text, 'ukendt')::text AS fareklasse
	,k.id::text
	,k.indtegningsmetode::text
	,NULLIF(k.noejagtighedsklasse::text, 'ukendt')::text AS noejagtighedsklasse
	,NULLIF(k.noejagtighedsklasse::text, 'ukendt')::text AS noejagtighedsklassevertikal -- NY
	,k.registreringfra::text
	,k.sikkerhedshensyn::text
	,NULLIF(k.vejledendedybde::text, 'ukendt')::text AS vejledendedybde
	,k.bilag::text
	,k.kontaktprofiltiltekniskespoergsmaal::text

	-- Ledning
	,k.geometri::geometry(LineStringZ, 25832)
	,k.niveau::text
	,NULLIF(k.indeholderledninger::text, 'ukendt')::text AS indeholderledninger
	,k.ledningsetableringsmetode::text
	,k.liggeriledning::text
	,NULLIF(k.udvendigdiameter::text, 'ukendt')::text AS udvendigdiameter
	,k.udvendigfarve::text
	,k.udvendigmateriale::text
	,NULLIF(k.indeholdtledning::text, 'ukendt')::text AS indeholdtledning
	,k.startkomponent::text
	,k.slutkomponent::text

	-- Rørledning
	,NULLIF(k.tvaersnitsform::text, 'ukendt')::text AS tvaersnitsform
	,NULL::text AS udnyttelsesgrad -- NY
	,NULLIF(k.udvendigbredde::text, 'ukendt')::text AS udvendigbredde
	,NULLIF(k.udvendighoejde::text, 'ukendt')::text AS udvendighoejde

	-- Føringsrør
	,NULLIF(TRIM(array_to_string(k.forsyningsart, ';')), '') AS forsyningsart

	-- Kontaktprofil
	,k.kontaktnavn::text
	,k.kontakttelefonnummer::text
	,k.kontaktmailadresse::text
FROM kontrol_ k;

END $BODY$;


ALTER FUNCTION ler20.foeringsroer_ledning_kontrol(
	geom_type text
	,x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.foeringsroer_ledning_kontrol(
	geom_type text
	,x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) TO PUBLIC;





CREATE OR REPLACE FUNCTION ler20.foeringsroer_ledning_linje(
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

		-- LedningEllerLedningstrace
		,driftsstatus text
		,ejerskabsforhold text
		,etableringstidspunkt text
		,fareklasse text
		,id text
		,indtegningsmetode text
		,noejagtighedsklasse text
		,noejagtighedsklassevertikal text
		,registreringfra text
		,sikkerhedshensyn text
		,vejledendedybde text
		,bilag text
		,kontaktprofiltiltekniskespoergsmaal text

		-- Ledning
		,geometri geometry(LineStringZ, 25832)
		,niveau text
		,indeholderledninger text
		,ledningsetableringsmetode text
		,liggeriledning text
		,udvendigdiameter text
		,udvendigfarve text
		,udvendigmateriale text
		,indeholdtledning text
		,startkomponent text
		,slutkomponent text

		-- Rørledning
		,tvaersnitsform text
		,udnyttelsesgrad text
		,udvendigbredde text
		,udvendighoejde text

		-- Føringsrør
		,forsyningsart text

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

		-- LedningEllerLedningstrace
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id
		,k.indtegningsmetode
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra
		,k.sikkerhedshensyn
		,k.vejledendedybde
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal

		-- Ledning
		,k.geometri::geometry(LineStringZ, 25832)
		,k.niveau
		,k.indeholderledninger
		,k.ledningsetableringsmetode
		,k.liggeriledning
		,k.udvendigdiameter
		,k.udvendigfarve
		,k.udvendigmateriale
		,k.indeholdtledning
		,k.startkomponent
		,k.slutkomponent

		-- Rørledning
		,k.tvaersnitsform
		,k.udnyttelsesgrad -- NY
		,k.udvendigbredde
		,k.udvendighoejde

		-- Føringsrør
		,k.forsyningsart

		-- Kontaktprofil
		,k.kontaktnavn
		,k.kontakttelefonnummer
		,k.kontaktmailadresse
FROM ler20.foeringsroer_ledning_kontrol(
	'ST_LineString'
	,x_min
	,y_min
	,x_max
	,y_max
) k
WHERE k.fejl_ler_major IS NULL;

END $BODY$;


ALTER FUNCTION ler20.foeringsroer_ledning_linje(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.foeringsroer_ledning_linje(
	x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision
) TO PUBLIC;



-- DROP VIEW IF EXISTS ler20.v__fejl_foeringsroer_ledning_linje;
CREATE OR REPLACE VIEW ler20.v__fejl_foeringsroer_ledning_linje AS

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

		-- LedningEllerLedningstrace
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id
		,k.indtegningsmetode
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra
		,k.sikkerhedshensyn
		,k.vejledendedybde
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal

		-- Ledning
		,k.geometri::geometry(LineStringZ, 25832)
		,k.niveau
		,k.indeholderledninger
		,k.ledningsetableringsmetode
		,k.liggeriledning
		,k.udvendigdiameter
		,k.udvendigfarve
		,k.udvendigmateriale
		,k.indeholdtledning
		,k.startkomponent
		,k.slutkomponent

		-- Rørledning
		,k.tvaersnitsform
		,k.udnyttelsesgrad -- NY
		,k.udvendigbredde
		,k.udvendighoejde

		-- Føringsrør
		,k.forsyningsart

		-- Kontaktprofil
		,k.kontaktnavn
		,k.kontakttelefonnummer
		,k.kontaktmailadresse
FROM ler20.foeringsroer_ledning_kontrol('ST_LineString') k
WHERE k.fejl_ler_format IS NOT NULL
	OR k.fejl_ler_minor IS NOT NULL
	OR k.fejl_ler_major IS NOT NULL;

ALTER TABLE ler20.v__fejl_foeringsroer_ledning_linje OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v__fejl_foeringsroer_ledning_linje TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



-- DROP VIEW IF EXISTS ler20.v_foeringsroer_ledning_linje;
CREATE OR REPLACE VIEW ler20.v_foeringsroer_ledning_linje AS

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

		-- LedningEllerLedningstrace
		,k.driftsstatus
		,k.ejerskabsforhold
		,k.etableringstidspunkt
		,k.fareklasse
		,k.id::uuid
		,k.indtegningsmetode
		,k.noejagtighedsklasse
		,k.noejagtighedsklassevertikal -- NY
		,k.registreringfra::timestamp
		,k.sikkerhedshensyn
		,k.vejledendedybde::float
		,k.bilag
		,k.kontaktprofiltiltekniskespoergsmaal

		-- Ledning
		,k.geometri::geometry(LineStringZ, 25832)
		,k.niveau
		,k.indeholderledninger::integer
		,k.ledningsetableringsmetode
		,k.liggeriledning::integer
		,k.udvendigdiameter::float
		,k.udvendigfarve
		,k.udvendigmateriale
		,k.indeholdtledning
		,k.startkomponent
		,k.slutkomponent

		-- Rørledning
		,REPLACE(k.tvaersnitsform, 'other: ', '') AS tvaersnitsform
		,k.udnyttelsesgrad::numeric(10,2)::float -- NY
		,k.udvendigbredde::float
		,k.udvendighoejde::float

		-- Føringsrør
		,REPLACE(k.forsyningsart, 'other: ', '') AS forsyningsart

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
FROM ler20.foeringsroer_ledning_linje() k
RIGHT JOIN (SELECT '1') a ON TRUE;

ALTER TABLE ler20.v_foeringsroer_ledning_linje OWNER TO kgb_prod_ler_admin;

GRANT SELECT ON TABLE ler20.v_foeringsroer_ledning_linje TO kgb_prod_admin, kgb_prod_read, kgb_prod_write, kgb_prod_ler20_write;



