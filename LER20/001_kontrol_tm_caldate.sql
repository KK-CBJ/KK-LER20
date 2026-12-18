/* DROP FUNCTION IF EXISTS ler20.kontrol_tm_caldate(
	tm_caldate_as_text text
) CASCADE;
--*/

CREATE OR REPLACE FUNCTION ler20.kontrol_tm_caldate(
	tm_caldate_as_text text
)
	RETURNS TEXT[]
	IMMUTABLE
	LANGUAGE plpgsql AS
$BODY$

DECLARE

	-- _ler_skaering_before text := 'før 1. juli 2023';
	-- _ler_skaering_date date := '2023-07-01'::date;
	-- _ler_skaering_format text := 'YYYY-MM-dd';

	-- _ler_before text := 'før ';
	-- _ler_before_format text := 'Before ';

	format_string text;
	tm_caldate_as_date date;
	-- tm_position_before boolean := FALSE;

BEGIN

	IF tm_caldate_as_text IS NULL THEN



	ELSIF tm_caldate_as_text ~* '^\d{2}[-/\.]\d{2}[-/\.]\d{4}$' THEN

		format_string := 'DD-MM-YYYY';
		tm_caldate_as_date := to_date(tm_caldate_as_text, format_string);

	ELSIF tm_caldate_as_text ~* '^\d{4}[-/\.]\d{2}[-/\.]\d{2}$' THEN

		format_string := 'YYYY-MM-DD';
		tm_caldate_as_date := to_date(tm_caldate_as_text, format_string);

	ELSIF tm_caldate_as_text ~* '^\d{14}$' THEN

		format_string := 'YYYYMMDDHH24MISS';
		tm_caldate_as_date := to_date(tm_caldate_as_text, format_string);

	ELSIF tm_caldate_as_text ~* '^\d{2}[-/\.]\d{4}$' THEN

		format_string := 'MM-YYYY';
		tm_caldate_as_date := to_date(tm_caldate_as_text, format_string);

	ELSIF tm_caldate_as_text ~* '^\d{4}[-/\.]\d{2}$' THEN

		format_string := 'YYYY-MM';
		tm_caldate_as_date := to_date(tm_caldate_as_text, format_string);

	ELSIF tm_caldate_as_text ~* '^\d{4}$' THEN

		format_string := 'YYYY';
		tm_caldate_as_date := to_date(tm_caldate_as_text, format_string);

	ELSE

		RAISE EXCEPTION '';

	END IF;



	RETURN ARRAY[
		ARRAY[
			'Valid:'
			,CASE
				WHEN tm_caldate_as_text IS NULL
				THEN NULL
				ELSE TRUE
			END::text
		]
		,ARRAY[
			'Value as text:'
			,LEFT(TO_CHAR(tm_caldate_as_date, 'YYYY-MM-DD'), LENGTH(format_string))
		]
		,ARRAY[
			'Value as date:'
			,TO_CHAR(tm_caldate_as_date, 'YYYY-MM-DD')
		]
	];


EXCEPTION
	WHEN others THEN

		RETURN ARRAY[
			ARRAY[
				'Valid:'
				,FALSE::text
			]
			,ARRAY[
				'Value as text:'
				,NULL
			]
			,ARRAY[
			'Value as date:'
				,NULL
			]
		];

END $BODY$;


ALTER FUNCTION ler20.kontrol_tm_caldate(
	tm_caldate_as_text text
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.kontrol_tm_caldate(
	tm_caldate_as_text text
) TO PUBLIC;