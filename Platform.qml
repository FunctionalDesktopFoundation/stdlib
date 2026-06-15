pragma Singleton
import QtQuick

QtObject {
    id: root

    function _n() {
        try { return TrashPlatform } catch(e) { return null }
    }

    readonly property string os: _os()
    readonly property string osVersion: _val("osVersion")
    readonly property string kernel: _val("kernel")
    readonly property string arch: _val("arch")
    readonly property string hostname: _val("hostname")
    readonly property string homeDir: _val("homeDir")
    readonly property string tempDir: _val("tempDir")
    readonly property string desktop: _val("desktop")
    readonly property string sessionType: _val("sessionType")
    readonly property int screenWidth: _valInt("screenWidth")
    readonly property int screenHeight: _valInt("screenHeight")
    readonly property real screenRatio: _valReal("screenRatio")

    function _os() {
        try { return TrashPlatform.os } catch(e) { return "" }
    }
    function _val(p) {
        var n = _n()
        return n ? n[p] : ""
    }
    function _valInt(p) {
        var n = _n()
        return n ? n[p] : 0
    }
    function _valReal(p) {
        var n = _n()
        return n ? n[p] : 1.0
    }

    function screenNames() {
        var n = _n()
        return n ? n.screenNames() : []
    }

    readonly property bool isLinux: os.indexOf("linux") >= 0 || os === "nixos"
    readonly property bool isMac: os.indexOf("osx") >= 0 || os.indexOf("mac") >= 0
    readonly property bool isWindows: os.indexOf("windows") >= 0
    readonly property bool isWayland: sessionType === "wayland"
    readonly property bool isX11: sessionType === "x11"
    readonly property bool isNixOS: os === "nixos"

    signal screenChanged()
}
