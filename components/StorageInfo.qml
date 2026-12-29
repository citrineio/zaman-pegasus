import QtQuick 2.12
import QtQuick.XmlListModel 2.0

Item {
    id: info
    visible:false
    property bool active:false
    property var game:null
    readonly property var paths: gamePaths(game)
    readonly property var origin: sourceFor(game)
    readonly property string label: origin ? origin.label : ""
    readonly property bool canMove: !!origin && origin.kind !== "native" && paths.length > 0 && !game.missing && supported(paths,origin.extensions||"")
    property int revision:0
    function gamePaths(value) {
        var result=[];
        for(var i=0;value&&value.files&&i<value.files.count;++i){
            var file=value.files.get(i);var path=String(file?file.path:"");
            if(path.charAt(0)==="/"&&result.indexOf(path)<0)result.push(path);
        }
        return result;
    }
    function sourceFor(value) {
        var refresh=revision;
        if(!value)return null;
        for(var i=0;value.collections&&i<value.collections.count;++i){
            var collection=value.collections.get(i);var id=String(collection.shortName||"").toLowerCase();
            if(id==="steam")return {label:"Steam",kind:"native"};
            if(id==="native")return {label:"Dukkan",kind:"native"};
        }
        var files=gamePaths(value),best=null;
        for(var j=0;j<roots.count;++j){
            var row=roots.get(j),base=row.root.replace(/\/$/,"");
            if(files.length&&files.every(function(p){return p.indexOf(base+"/")===0;})) {
                if(!best||base.length>best.root.length)best={root:base,label:row.kind==="internal"?row.label:row.kind+" · "+row.label,kind:row.kind,extensions:row.extensions};
            }
        }
        if(best)return best;
        if(files.some(function(p){return p.indexOf("/srv/zaman/roms/")===0;}))return {label:"Internal storage",kind:"internal",extensions:""};
        return files.length?{label:"Local storage",kind:"local",extensions:""}:null;
    }
    function supported(files,extensions) {
        var allowed=extensions.split(" ");
        return files.length&&files.every(function(p){var parts=p.toLowerCase().split(".");return parts.length>1&&allowed.indexOf(parts.pop())>=0;});
    }
    XmlListModel {
        id:roots
        source:Qt.resolvedUrl("../storage-info.xml")
        query:"/storage/volume"
        XmlRole{name:"root";query:"@root/string()"}
        XmlRole{name:"label";query:"@label/string()"}
        XmlRole{name:"kind";query:"@kind/string()"}
        XmlRole{name:"extensions";query:"@extensions/string()"}
        onStatusChanged:if(status===XmlListModel.Ready)info.revision++
    }
    Timer{interval:3000;repeat:true;running:info.active;onTriggered:roots.reload()}
    onActiveChanged:if(active)roots.reload()
}
