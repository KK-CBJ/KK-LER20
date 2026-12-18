/* DROP FUNCTION IF EXISTS ler20.kontrol_geometri(
	geometri geometry
	,st_geometri_type text
) CASCADE;
--*/

CREATE OR REPLACE FUNCTION ler20.kontrol_geometri(
	geometri geometry
	,st_geometri_type text DEFAULT NULL
)
	RETURNS TEXT[]
	IMMUTABLE
	LANGUAGE plpgsql AS
$BODY$

DECLARE

	valid_reason text;

	_precision integer := 4;
	_srid integer := 25832;

	geometry_as_processed geometry;
	nan_geometry integer;

BEGIN

	PERFORM ST_GeomFromText(ST_AsText(geometri));

	IF geometri IS NULL
		AND LOWER(st_geometri_type) = LOWER('ST_NoGeometry')
	THEN



	ELSE

		SELECT
			COUNT(*)
		FROM ST_DumpPoints(geometri) d
		WHERE ST_Z(d.geom) = 'NaN'::numeric
		INTO nan_geometry;

		SELECT
			ST_GeomFromText( -- Reducer jf. LER-vejledning
				ST_AsText( -- ST_AsText anvendes for også at reducere Z-koordinat
					ST_ReducePrecision( -- ST_ReducePrecision først for at minimere geometri-fejl
						geometri
						,POWER(10,_precision * -1)
					)
					,_precision
				)
				,_srid
			)
		INTO geometry_as_processed;


		IF (geometri IS NOT NULL
				AND LOWER(st_geometri_type) = LOWER('ST_NoGeometry')
			) OR NOT(ST_SRID(geometri) = 25832)

			OR geometry_as_processed IS NULL
			OR ST_IsEmpty(geometry_as_processed)
			OR NOT(LOWER(ST_GeometryType(geometry_as_processed)) = LOWER(COALESCE(st_geometri_type, ST_GeometryType(geometry_as_processed))))
			OR NOT(ST_IsValid(geometry_as_processed))
			OR nan_geometry > 0
			OR (ST_GeometryType(geometry_as_processed) = 'ST_Polygon'
				AND ST_Area(geometry_as_processed) < 0.001
			) OR (ST_GeometryType(geometry_as_processed) = 'ST_LineString'
				AND ST_Length(geometry_as_processed) < 0.001
			)
		THEN

			valid_reason := CASE
								WHEN geometri IS NOT NULL
									AND LOWER(st_geometri_type) = LOWER('ST_NoGeometry')
								THEN 'Angivet som ingen geometri (ST_NoGeometry), men indeholder geometri'
								WHEN NOT(ST_SRID(geometri) = 25832)
								THEN 'SRID er ikke 25832'

								WHEN geometry_as_processed IS NULL
									OR ST_IsEmpty(geometry_as_processed)
								THEN 'Ingen geometri'
								WHEN NOT(LOWER(ST_GeometryType(geometry_as_processed)) = LOWER(COALESCE(st_geometri_type, ST_GeometryType(geometry_as_processed))))
								THEN 'Geometritypen svarer ikke til ' || LOWER(st_geometri_type)
								WHEN NOT(ST_IsValid(geometry_as_processed))
								THEN ST_IsValidReason(geometry_as_processed)
								WHEN nan_geometry > 0
								THEN 'Z-koordinat(er) som NaN (' || nan_geometry || ')'
								WHEN ST_GeometryType(geometry_as_processed) = 'ST_Polygon'
									AND ST_Area(geometry_as_processed) < 0.001
								THEN 'Geometri med areal under 0.001'
								WHEN ST_GeometryType(geometry_as_processed) = 'ST_LineString'
									AND ST_Length(geometry_as_processed) < 0.001
								THEN 'Geometri med længde under 0.001'
							END;

			RAISE EXCEPTION '';

		END IF;

	END IF;



	RETURN ARRAY[
		ARRAY[
			'Valid:'
			,TRUE::text
		]
		,ARRAY[
			'Not valid reason:'
			,NULL::text
		]
		,ARRAY[
			'Processed geom:'
			,ST_AsText(geometry_as_processed)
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
				'Not valid reason:'
				,COALESCE(valid_reason, SQLERRM)
			]
			,ARRAY[
				'Not valid geom:'
				,CASE
					WHEN (
							geometri IS NULL
							OR ST_IsEmpty(geometri)
							OR NULLIF(SQLERRM, '') IS NOT NULL
						) AND st_geometri_type IS NOT NULL
						
					THEN CASE
							WHEN LOWER(st_geometri_type) = 'st_point'
							THEN 'PointZ (731000 6174500 -99)'
							WHEN LOWER(st_geometri_type) = 'st_linestring'
							THEN 'LineStringZ (730000 6175000 -99, 730000 6174000 -99)'
							WHEN LOWER(st_geometri_type) = 'st_polygon'
							THEN 'PolygonZ ((732000 6175000 -99, 732000 6174000 -99, 733000 6174000 -99, 733000 6175000 -99, 732000 6175000 -99))'
						END
					ELSE ST_AsText(geometri)
				END
			]
		];

END $BODY$;


ALTER FUNCTION ler20.kontrol_geometri(
	geometri geometry
	,st_geometri_type text
) OWNER TO kgb_prod_ler_admin;

GRANT EXECUTE ON FUNCTION ler20.kontrol_geometri(
	geometri geometry
	,st_geometri_type text
) TO PUBLIC;