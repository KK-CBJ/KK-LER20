
-- DROP FUNCTION IF EXISTS ler20.intial_trg() CASCADE;
CREATE OR REPLACE FUNCTION ler20.intial_trg()
	RETURNS trigger
	LANGUAGE plpgsql AS
$BODY$

BEGIN

	IF (TG_OP) = 'UPDATE' THEN

		NEW.oprettet := OLD.oprettet;
		NEW.oprettetaf := OLD.oprettetaf;

		NEW.registreringfra := current_timestamp;
		NEW.registreringaf := session_user;

		-- NEW.id = OLD.id;

	ELSIF (TG_OP = 'INSERT') THEN

		NEW.oprettet := current_timestamp;
		NEW.oprettetaf := session_user;

		NEW.registreringfra := current_timestamp;
		NEW.registreringaf := session_user;

		NEW.id := COALESCE(NEW.id, uuid_generate_v4()::text);

	END IF;

	-- Undgå QGIS udvidelse ved merge
	IF NOT(COALESCE(LENGTH(NEW.id), 0) = 36) THEN

		IF COALESCE((ler20.kontrol_guid(LEFT(NEW.id,36)))[1][2]::boolean, FALSE) IS TRUE THEN

			NEW.id := LEFT(NEW.id, 36);

		ELSE

			NEW.id := uuid_generate_v4()::text;

		END IF;

	END IF;

	RETURN NEW;

END $BODY$;

ALTER FUNCTION ler20.intial_trg() OWNER TO kgb_prod_ler_admin;



-- DROP FUNCTION IF EXISTS ler20.history_trg() CASCADE;
CREATE OR REPLACE FUNCTION ler20.history_trg()
	RETURNS trigger
	SECURITY DEFINER
	LANGUAGE plpgsql AS
$BODY$

DECLARE

	table_hist text := 'hist_' || regexp_replace(TG_TABLE_NAME, '^f_', '');

	ds_table_pk_col text; -- id_1,id_2
	ds_table_pk_col_dollar text; -- $1.id_1,$1.id_2
	ds_table_pk_col_dollar_concat text; -- $1.id_1 || '_' || $1.id_2

	hist_pk_default text;

BEGIN

	SELECT
		string_agg(quote_ident(a.attname), ',' ORDER BY a.attnum)
		,string_agg('$1.' || quote_ident(a.attname), ',' ORDER BY a.attnum)
		,string_agg('$1.' || quote_ident(a.attname), ' || ''_'' || ' ORDER BY a.attnum)
	FROM pg_namespace n
	INNER JOIN pg_class c ON c.relnamespace = n.oid
	INNER JOIN pg_attribute a ON a.attrelid = c.oid
	INNER JOIN pg_constraint co ON co.conrelid = c.oid
		AND co.contype = 'p'
		AND a.attnum = ANY(co.conkey)
	WHERE n.nspname = TG_TABLE_SCHEMA
		AND c.relname = TG_TABLE_NAME
	INTO ds_table_pk_col
		,ds_table_pk_col_dollar
		,ds_table_pk_col_dollar_concat;

	SELECT
		pg_get_expr(ad.adbin, ad.adrelid)
	FROM pg_namespace n
	INNER JOIN pg_class c ON c.relnamespace = n.oid
	INNER JOIN pg_attribute a ON a.attrelid = c.oid
	INNER JOIN pg_attrdef ad ON ad.adrelid = c.oid
		AND ad.adnum = a.attnum
	WHERE n.nspname = TG_TABLE_SCHEMA
		AND c.relname = table_hist
		AND a.attname = '_hid_'
	INTO hist_pk_default;


	IF (TG_OP IN('DELETE', 'UPDATE')) THEN

		EXECUTE FORMAT(
			$$
				UPDATE %I.%I
					SET
						_valid_to_ = current_timestamp::timestamp
						,_deleted_by_ = session_user
				WHERE (%s) = (%s)
					AND _valid_to_ IS NULL;
			$$
			,TG_TABLE_SCHEMA
			,table_hist
			,ds_table_pk_col
			,ds_table_pk_col_dollar
		)
		USING OLD;

	END IF;

	IF (TG_OP IN('INSERT', 'UPDATE')) THEN

		EXECUTE FORMAT(
			$$
				INSERT INTO %I.%I
				SELECT
					%s AS _hid_
					-- ,NULL::int AS _record_closed_
					,current_timestamp::timestamp AS _valid_from_
					,session_user _created_by_
					,NULL::timestamp AS _valid_to_
					,NULL::text _deleted_by_
					,%s AS _pkid_
					,$1.*
			$$
			,TG_TABLE_SCHEMA
			,table_hist
			,hist_pk_default
			,ds_table_pk_col_dollar_concat
		)
		USING NEW;

		RETURN NEW;

	END IF;

	RETURN OLD;

END $BODY$;

ALTER FUNCTION ler20.history_trg() OWNER TO kgb_prod_ler_admin;



/*
WITH

	cte1 AS(
		SELECT
			_hid_
			,_pkid_
			,_valid_from_
			,_valid_to_

			,MAX(COALESCE(_valid_to_, current_timestamp::timestamp)) OVER(PARTITION BY _pkid_, COALESCE(_valid_to_, current_timestamp)::date) = current_timestamp::timestamp AS linked_to_present

			,MIN(_valid_from_) OVER(PARTITION BY _pkid_, _valid_from_::date) AS _valid_from_min -- Earliest from_timestamp on record for the given day
			,MAX(_valid_from_) OVER(PARTITION BY _pkid_, _valid_from_::date) AS _valid_from_max -- Latest from_timestamp on record for the given day
			,MIN(COALESCE(_valid_to_, current_timestamp::timestamp)) OVER(PARTITION BY _pkid_, COALESCE(_valid_to_, current_timestamp)::date) AS _valid_to_min -- Earliest to_timestamp on record for the given day
			,MAX(COALESCE(_valid_to_, current_timestamp::timestamp)) OVER(PARTITION BY _pkid_, COALESCE(_valid_to_, current_timestamp)::date) AS _valid_to_max -- Latest to_timestamp on record for the given day
		FROM ler20.hist_afloeb_ledning_linje a
		WHERE '2026-01-01'::date - _valid_to_::date > 30
				AND _record_closed_ IS NULL
			OR '2026-01-01'::date - _valid_from_::date > 30
				AND _valid_to_ IS NULL
		ORDER BY _pkid_,a._valid_to_ DESC NULLS FIRST
	)

	,cte2 AS(
		SELECT
			_hid_
			,_pkid_
			,_valid_from_
			,_valid_to_

			,linked_to_present

			,(COALESCE(_valid_to_, current_timestamp::timestamp) = _valid_to_min)::int AS first_of_day -- First of day
			,(_valid_from_ = _valid_from_max)::int AS last_of_day -- Last of day

			,_valid_from_min
			,_valid_to_max
		FROM cte1
	)

	,delete_ AS(
		DELETE FROM ler20.hist_afloeb_ledning_linje h
			USING cte2 c
			WHERE h._hid_ = c._hid_
				AND c._valid_to_ IS NOT NULL
				AND c.first_of_day = 0
				AND c.last_of_day = 0
			RETURNING h._hid_
	)

	,update_ AS(
		UPDATE ler20.hist_afloeb_ledning_linje h
			SET
				_record_kept_ = CASE -- Only finish records not linked to present
									WHEN linked_to_present IS FALSE
									THEN 1
								END
				,_valid_from_ = CASE
								WHEN c.last_of_day = 1
									AND c.first_of_day = 0
								THEN c._valid_from_min
								ELSE h._valid_from_
							END
				,_valid_to_ = CASE
								WHEN c.first_of_day = 1
									AND c.last_of_day = 0
								THEN c._valid_to_max
								ELSE h._valid_to_
							END
		FROM cte2 c
		WHERE h._hid_ = c._hid_
			AND (
				c.first_of_day = 1
				OR c.last_of_day = 1
			)
			AND (
				linked_to_present IS FALSE
			)
		RETURNING h._hid_
	)

SELECT
	*
	,'UPDATE' AS action_
FROM update_

UNION ALL

SELECT
	*
	,'DELETE' AS action_
FROM delete_

*/