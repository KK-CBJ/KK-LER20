''' ERROR CONTROL '''
''' Fejl kontrol '''
import psycopg2
from qgis.utils import (
    iface
)
from qgis.core import (
    QgsProject
    ,QgsCoordinateReferenceSystem
    ,QgsCoordinateTransform
    ,QgsGeometry
)


''' PARAMETER SETTINGS '''

layerUriHost = 'localhost'
layerUriPort = '5432'
layerUriDatabase = 'localDB'
layerUriUser = (os.environ['USERNAME']).lower()
layerUriPw = ''

lerSchema = 'ler20'
lerFunction = 'fejl_tmp_table'
lerFunctionClear = 'fejl_tmp_table_clear'

destCRS = 'EPSG:25832'
useBbox = 0



# Definér forsyningsarter
sqlBasePrettyName = [
     ["FORSYNINGSART", "PÆNT NAVN I QGIS", "0: Ingen komponenter"]
    ,["ukendt", "Ukendt", "0"]
    ,["informationsressource", "Informationsres.", "0"]
    ,["anden", "Anden", "1"]
    ,["vand", "Vand", "1"]
    ,["telekommunikation", "Telekom.", "1"]
    ,["olie", "Olie", "1"]
    ,["gas", "Gas", "1"]
    ,["termisk", "Termisk", "1"]
    ,["el", "El", "1"]
    ,["afloeb", "Afløb", "1"]
    ,["foeringsroer", "Føringsrør", "0"]
]





''' START OF SCRIPT '''

if useBbox == 1:
    # Extent
    canvasCRS = QgsProject.instance().crs().authid()

    mapExtent = iface.mapCanvas().extent()
    mapExtent = QgsGeometry.fromRect(mapExtent)

    # Transformer til UTM
    if not canvasCRS == destCRS:
        sourceCrs = QgsCoordinateReferenceSystem(canvasCRS)
        destCrs = QgsCoordinateReferenceSystem(destCRS)
        tr = QgsCoordinateTransform(sourceCrs, destCrs, QgsProject.instance())
        mapExtent.transform(tr)

    mapExtent = mapExtent.boundingBox()

    minX = mapExtent.xMinimum()
    minY = mapExtent.yMinimum()
    maxX = mapExtent.xMaximum()
    maxY = mapExtent.yMaximum()




dbConnection = psycopg2.connect(
    host=layerUriHost
    ,port=layerUriPort
    ,database=layerUriDatabase
    ,user=layerUriUser
    ,password=layerUriPw
)

dbCursor = dbConnection.cursor()


try:
    # Loop gennem forsyningsarter
    for i in range(1, len(sqlBasePrettyName)):

        forsyningsartType = sqlBasePrettyName[i][0]
        qgsLayerName = sqlBasePrettyName[i][1]
        getComponents = sqlBasePrettyName[i][2]

        if forsyningsartType == "informationsressource":

            lerTypes = [
                ["LER_TYPE", "PÆNT NAVN I QGIS", "ST_GEOMETRYTYPE"]
                ,["", "Fl.", "ST_Polygon"]
                ,["", "Li.", "ST_LineString"]
                ,["", "Pkt.", "ST_Point"]
                ,["", "Uden geometri", "ST_NoGeometry"]
            ]



        elif getComponents == "1":

            lerTypes = [
                ["LER_TYPE", "PÆNT NAVN I QGIS", "ST_GEOMETRYTYPE"]
                ,["komponent", "Komponent Fl.", "ST_Polygon"]
                ,["komponent", "Komponent Li.", "ST_LineString"]
                ,["komponent", "Komponent Pkt.", "ST_Point"]
                ,["ledning", "Ledning Li.", "ST_LineString"]
            ]

        else:

            lerTypes = [
                ["LER_TYPE", "PÆNT NAVN I QGIS", "ST_GEOMETRYTYPE"]
                ,["ledning", "Ledning Li.", "ST_LineString"]
            ]


        # Loop gennem hver type pr. forsyningsart
        for j in range(1, len(lerTypes)):

            lerType = lerTypes[j][0]
            lerTypePretty = lerTypes[j][1]
            STGeometryType = lerTypes[j][2]

            layerName = qgsLayerName + ', ' + lerTypePretty



            # Opret TMP tabel
            if useBbox == 1:
                dbSql = f'''SELECT
                                *
                            FROM {lerSchema}.{lerFunction}(
                                    forsyningsart := '{forsyningsartType}'
                                    ,ler_type := '{lerType}'
                                    ,geom_type := '{STGeometryType}'

                                    ,x_min := {minX}
                                    ,y_min := {minY}
                                    ,x_max := {maxX}
                                    ,y_max := {maxY}
                                )
                            WHERE tmp_table IS NOT NULL;'''
            else:
                dbSql = f'''SELECT
                                *
                            FROM {lerSchema}.{lerFunction}(
                                    forsyningsart := '{forsyningsartType}'
                                    ,ler_type := '{lerType}'
                                    ,geom_type := '{STGeometryType}'
                                )
                            WHERE tmp_table IS NOT NULL;'''


            dbCursor.execute(dbSql)
            dbConnection.commit()


            dbResult = dbCursor.fetchall()


            if dbResult == []:
                iface.messageBar().pushMessage("Ingen tabel oprettet for", layerName, level=Qgis.Warning)


            else:
                for i in dbResult:
                    dsSchemaName = i[0]
                    dsTableName = i[1]


                    # Lav memory layer
                    if STGeometryType == 'ST_NoGeometry':
                        uriGeom = None
                    else:
                        uriGeom = "geometri"

                    uri = QgsDataSourceUri()
                    uri.setConnection(layerUriHost, layerUriPort, layerUriDatabase, layerUriUser, layerUriPw)

                    uri.setDataSource(dsSchemaName, dsTableName, uriGeom, '', 'fid')


                    layer = QgsVectorLayer(uri.uri(), layerName, 'postgres')
                    layerRequest = QgsFeatureRequest().setFilterFids(layer.allFeatureIds())
                    memoryLayer = layer.materialize(layerRequest)
                    QgsProject.instance().addMapLayer(memoryLayer)

                    memoryLayer.loadNamedStyle(QgsProject.instance().homePath() + '/kontrol_qml/ler20_kontrol_fejl_' + STGeometryType + '.qml')

                    qgsRoot = QgsProject.instance().layerTreeRoot()
                    layerNode = qgsRoot.findLayer(memoryLayer.id())

                    layerNode.setCustomProperty("showFeatureCount", True)
                    layerNode.setItemVisibilityChecked(True)
                    layerNode.setExpanded(False)



                    dbSql = f'''SELECT {lerSchema}.{lerFunctionClear}(
                                    tmp_schema := '{dsSchemaName}'
                                    ,tmp_table := '{dsTableName}'
                                );'''


                    dbCursor.execute(dbSql)
                    dbConnection.commit()


except psycopg2.Error as e:
    print(e.pgerror)
    iface.messageBar().pushMessage("Fejl", e.pgerror, level=Qgis.Warning)


finally:
    dbCursor.close()
    dbConnection.close()
