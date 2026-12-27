import QtQml.Models

ListModel {
    id: root
    property var values: []
    property string objectProp
    dynamicRoles: true
    function refill() { clear(); for (const v of values ?? []) append({ modelData: v }); }
    onValuesChanged: refill()
}
