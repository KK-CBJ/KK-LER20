/* DROP FUNCTION IF EXISTS ler20.kontrol_other(
	other_as_text text
) CASCADE;
--*/

CREATE OR REPLACE FUNCTION ler20.kontrol_other(
	other_as_text text
)
	RETURNS TEXT[]
	IMMUTABLE
	LANGUAGE plpgsql AS
$BODY$

DECLARE

	valid boolean := TRUE;

BEGIN

	IF other_as_text IS NULL
		OR other_as_text ~ '^other: [a-zA-ZæøåÆØÅ0-9]{2,}$'
	THEN



	ELSIF other_as_text ~ '^[a-zA-ZæøåÆØÅ0-9]{2,}$' THEN

		other_as_text := 'other: ' || other_as_text;

	ELSIF LENGTH(
			regexp_replace(
				other_as_text
				,'[^a-zæøåA-ZÆØÅ0-9]', '', 'g'
			)
		) > 1
	THEN

		other_as_text := 'other: ' || regexp_replace(
											other_as_text
											,'[^a-zæøåA-ZÆØÅ0-9]', '', 'g'
										);
		valid := FALSE;

	ELSE

		RAISE EXCEPTION '';

	END IF;



	RETURN ARRAY[
		ARRAY[
			'Valid:'
			,CASE
				WHEN other_as_text IS NOT NULL
				THEN valid
			END::text
		]
		,ARRAY[
			'Value as text:'
			,other_as_text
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
		];

END $BODY$;


ALTER FUNCTION ler20.kontrol_other(
	other_as_text text
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.kontrol_other(
	other_as_text text
) TO PUBLIC;