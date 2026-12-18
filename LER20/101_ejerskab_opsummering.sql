-- DROP FUNCTION IF EXISTS ler20.ejerskab_opsummering(
	-- geom geometry('Polygon', 25832)
	-- ,OUT ejer_info text
-- ) CASCADE;

CREATE OR REPLACE FUNCTION ler20.ejerskab_opsummering(
	geom geometry('Polygon', 25832)
	,OUT ejer_info text
)
	RETURNS TEXT
	STABLE
	LANGUAGE plpgsql AS
$BODY$

DECLARE

	i record;
	sql_ text;

BEGIN

	FOR i IN
		WITH

			forsyningstyper(order_, forsyningstype, geom_type, st_geomtype) AS(
				VALUES
					(1, 'ledning', 'linje', 'ST_LineString')
					,(2, 'komponent', 'punkt', 'ST_Point')
					,(3, 'komponent', 'linje', 'ST_LineString')
					,(4, 'komponent', 'polygon', 'ST_Polygon')
			)

			,forsyningsarter(order_, forsyningsart, forsyningsart_pretty) AS(
				VALUES
					(1, 'afloeb', 'Afløb')
					,(2, 'el', 'El')
					,(3, 'termisk', 'Termisk')
					,(4, 'gas', 'Gas')
					,(5, 'olie', 'Olie')
					,(6, 'telekommunikation', 'Telekom.')
					,(7, 'vand', 'Vand')
					,(8, 'anden', 'Anden')
					,(9, 'foeringsroer', 'Føringsrør')
					,(10, 'ukendt', 'Ukendt')
			)

		SELECT
			ROW_NUMBER() OVER(ORDER BY fa.order_, ft.order_) AS order_
			,n.nspname
			,p.proname
			,fa.forsyningsart
			,fa.forsyningsart_pretty
			,ft.forsyningstype
			,ft.geom_type
			,ft.st_geomtype
			,geom
		FROM forsyningsarter fa
		INNER JOIN forsyningstyper ft ON TRUE
		INNER JOIN pg_namespace n ON n.nspname = 'ler20'
		INNER JOIN pg_proc p ON p.pronamespace = n.oid
			AND (
				p.proname = FORMAT('%s_%s_kontrol', forsyningsart, forsyningstype)
				OR p.proname = FORMAT('%s_kontrol', forsyningsart)
			)
	-- INNER JOIN (SELECT ST_GeomFromText('Polygon ((724013.10721201519481838 6177175.97720756754279137, 725588.29169640503823757 6177235.90270425658673048, 725554.04855544003657997 6176970.51836177799850702, 724381.22097738890442997 6176782.18108647037297487, 724424.02490359509829432 6176371.26339489035308361, 724132.95820539270062 6176294.2163277193903923, 724013.10721201519481838 6177175.97720756754279137))', 25832) AS geom) a ON TRUE
	LOOP

		sql_ := COALESCE(sql_ || E'\nUNION ALL\n', '') ||
			FORMAT(
				$$
					SELECT
						%8$s AS order_
						,FORMAT(
$FMT$<b>%9$s, %10$s, %11$s (%%3$s stk.):</b>
&nbsp;&nbsp;Ejerskab:%%1$s%%2$s$FMT$
							,E'\n&nbsp;&nbsp;&nbsp;&nbsp;- ' ||
								string_agg(
									DISTINCT
									-- f.ejerskab
									COALESCE(f.ejerskab, '__ Ingen __')
									,E'\n&nbsp;&nbsp;&nbsp;&nbsp;- '
									ORDER BY COALESCE(f.ejerskab, '__ Ingen __')
								)
							,E'\n\n&nbsp;&nbsp;Sikkerhedshensyn:\n&nbsp;&nbsp;&nbsp;&nbsp;- ' ||
								string_agg(
									DISTINCT
									f.sikkerhedshensyn
									,E'\n&nbsp;&nbsp;&nbsp;&nbsp;- '
									ORDER BY f.sikkerhedshensyn
								)
							,COUNT(*)
						) AS info_
						,COUNT(*) AS ct_
					FROM %1$I.%2$I(
						%12$L
						,%3$s
						,%4$s
						,%5$s
						,%6$s
					) f
					WHERE f.fejl_ler_major IS NULL
						AND ST_Intersects(
							f.geometri
							,ST_GeomFromText(%7$L, 25832)
						)
				$$
				,i.nspname
				,i.proname
				,ST_XMin(i.geom)
				,ST_YMin(i.geom)
				,ST_XMax(i.geom)
				,ST_YMax(i.geom)
				,ST_AsText(i.geom)
				,i.order_
				,i.forsyningsart_pretty
				,i.forsyningstype
				,i.geom_type
				,i.st_geomtype
			);

	END LOOP;

	EXECUTE FORMAT(
		$$SELECT
			regexp_replace(
				string_agg(
					a.info_
					,E'\n\n'
					ORDER BY a.order_
				)
				,E'\n'
				,E'\n<br>'
				,'g'
			)
		FROM (
		%1$s
		) a
		WHERE a.ct_ > 0$$
		,sql_
	)
	INTO ejer_info;

END $BODY$;


ALTER FUNCTION ler20.ejerskab_opsummering(
	geom geometry('Polygon', 25832)
	,OUT ejer_info text
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.ejerskab_opsummering(
	geom geometry('Polygon', 25832)
	,OUT ejer_info text
) TO PUBLIC;