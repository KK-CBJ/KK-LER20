import os

# Basis info
uriGet = QgsDataSourceUri()
uriGet.setConnection("localhost", "5432", "localDB", (os.environ['USERNAME']).lower(), '')
uriGetGeom = None
uriGetFid = "fid"
uriSQL = "SELECT 1 AS fid, ejer_info FROM ler20.ejerskab_opsummering('[%geom_to_wkt($geometry)%]'::geometry('Polygon', 25832))"

uriGet.setDataSource('', f'({uriSQL})', uriGetGeom, '', uriGetFid)
layerGet = QgsVectorLayer(uriGet.uri(), 'selection', 'postgres')


# Layer info
layerId = '[%@layer_id%]'
layer = QgsProject().instance().mapLayer(layerId)
layerFid = [%$id%]
layerField = layer.fields().lookupField('info')


for feature in layerGet.getFeatures():
    attributes = feature.attributes()
    attributeIdx = feature.fieldNameIndex('ejer_info')
    # print(attributes[attributeIdx])
    if layer.isEditable():
        layer.changeAttributeValue(layerFid, layerField, attributes[attributeIdx])
    else:
        with edit(layer):
            layer.changeAttributeValue(layerFid, layerField, attributes[attributeIdx])
    break

qgis.utils.iface.messageBar().pushMessage("Oversigt hentet", "Klik ok og åben igen..", level=Qgis.Info)