/* DROP FUNCTION IF EXISTS ler20.fejl_tmp_table(
	forsyningsart text
	,ler_type text
	,geom_type text

	,x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision

	,OUT tmp_schema text
	,OUT tmp_table text
) CASCADE;
-- */

CREATE OR REPLACE FUNCTION ler20.fejl_tmp_table(
	forsyningsart text
	,ler_type text
	,geom_type text

	,x_min double precision DEFAULT NULL
	,y_min double precision DEFAULT NULL
	,x_max double precision DEFAULT NULL
	,y_max double precision DEFAULT NULL

	,OUT tmp_schema text
	,OUT tmp_table text
)
	RETURNS RECORD
	VOLATILE
	SECURITY DEFINER
	LANGUAGE plpgsql AS
$BODY$

DECLARE

	ler_schema text := 'ler20';
	ler_fnc text := forsyningsart || COALESCE('_' || NULLIF(TRIM(ler_type), ''), '') || '_kontrol';

BEGIN

	IF ler_fnc IS NULL
		OR geom_type IS NULL THEN

		RETURN;

	END IF;



	IF NOT EXISTS(
		SELECT
			'1'
		FROM pg_proc p
		INNER JOIN pg_namespace n ON n.oid = p.pronamespace
			AND n.nspname = ler_schema
		WHERE p.proname = ler_fnc
	) THEN

		RETURN;

	END IF;



	tmp_schema := ler_schema;
	tmp_table := 'tmp_' || REPLACE(uuid_generate_v4()::text, '-', '');



	EXECUTE FORMAT(
		$$
			CREATE TABLE %1$I.%2$I AS

			SELECT
				k.*
			FROM %3$I.%4$I(
					geom_type := %5$L

					,x_min := %6$L::double precision
					,y_min := %7$L::double precision
					,x_max := %8$L::double precision
					,y_max := %9$L::double precision
				) k
			WHERE k.fejl_ler_format IS NOT NULL
				OR k.fejl_ler_minor IS NOT NULL
				OR k.fejl_ler_major IS NOT NULL;


			GRANT SELECT ON TABLE %1$I.%2$I TO PUBLIC;
		$$

		,tmp_schema
		,tmp_table

		,ler_schema
		,ler_fnc

		,geom_type

		,x_min
		,y_min
		,x_max
		,y_max
	);



	IF geom_type = 'ST_NoGeometry' THEN

		EXECUTE FORMAT(
			$$
				ALTER TABLE %1$I.%2$I
					DROP COLUMN geometri;
			$$

			,tmp_schema
			,tmp_table
		);

	ELSE

		EXECUTE FORMAT(
			$$
				ALTER TABLE %1$I.%2$I
					ALTER COLUMN geometri TYPE geometry(%3$L, 25832);
			$$

			,tmp_schema
			,tmp_table

			,RIGHT(geom_type, -3) || 'Z'
		);

	END IF;

	RETURN;

END $BODY$;


ALTER FUNCTION ler20.fejl_tmp_table(
	forsyningsart text
	,ler_type text
	,geom_type text

	,x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision

	,OUT tmp_schema text
	,OUT tmp_table text
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.fejl_tmp_table(
	forsyningsart text
	,ler_type text
	,geom_type text

	,x_min double precision
	,y_min double precision
	,x_max double precision
	,y_max double precision

	,OUT tmp_schema text
	,OUT tmp_table text
) TO PUBLIC;





/* DROP FUNCTION IF EXISTS ler20.fejl_tmp_table_clear(
	tmp_schema text
	,tmp_table text
) CASCADE;
-- */

CREATE OR REPLACE FUNCTION ler20.fejl_tmp_table_clear(
	tmp_schema text
	,tmp_table text
)
	RETURNS VOID
	VOLATILE
	STRICT
	SECURITY DEFINER
	LANGUAGE plpgsql AS
$BODY$

BEGIN

	IF NOT EXISTS(
		SELECT
			'1'
		FROM pg_class c
		INNER JOIN pg_namespace n ON n.oid = c.relnamespace
			AND n.nspname = tmp_schema
		WHERE c.relname = tmp_table
			AND c.relname ~* '^tmp_'
			AND LENGTH(c.relname) = 36
	) THEN

		RETURN;

	END IF;



	EXECUTE FORMAT(
		$$
			DROP TABLE IF EXISTS %I.%I CASCADE;
		$$

		,tmp_schema
		,tmp_table
	);

	RETURN;

END $BODY$;


ALTER FUNCTION ler20.fejl_tmp_table_clear(
	tmp_schema text
	,tmp_table text
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.fejl_tmp_table_clear(
	tmp_schema text
	,tmp_table text
) TO PUBLIC;




