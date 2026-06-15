pragma Singleton
import QtQuick

QtObject {
    id: root

    readonly property var months: ["January", "February", "March", "April", "May", "June",
                                    "July", "August", "September", "October", "November", "December"]
    readonly property var monthsShort: ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                                        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    readonly property var days: ["Sunday", "Monday", "Tuesday", "Wednesday",
                                  "Thursday", "Friday", "Saturday"]
    readonly property var daysShort: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    function now() { return new Date() }
    function today() { return new Date() }
    function timestamp() { return new Date().getTime() }
    function unix() { return Math.floor(new Date().getTime() / 1000) }

    function format(date, fmt) {
        if (!date) return ""
        if (typeof date === "number") date = new Date(date)
        if (typeof date === "string") date = new Date(date)
        var map = {
            "yyyy": String(date.getFullYear()),
            "yy": String(date.getFullYear()).slice(-2),
            "MMMM": months[date.getMonth()],
            "MMM": monthsShort[date.getMonth()],
            "MM": ("0" + (date.getMonth() + 1)).slice(-2),
            "M": String(date.getMonth() + 1),
            "dddd": days[date.getDay()],
            "ddd": daysShort[date.getDay()],
            "dd": ("0" + date.getDate()).slice(-2),
            "d": String(date.getDate()),
            "HH": ("0" + date.getHours()).slice(-2),
            "H": String(date.getHours()),
            "hh": ("0" + (date.getHours() % 12 || 12)).slice(-2),
            "h": String(date.getHours() % 12 || 12),
            "mm": ("0" + date.getMinutes()).slice(-2),
            "ss": ("0" + date.getSeconds()).slice(-2),
            "a": date.getHours() < 12 ? "AM" : "PM",
            "A": date.getHours() < 12 ? "am" : "pm"
        }
        var result = fmt || "yyyy-MM-dd HH:mm"
        for (var key in map)
            result = result.replace(key, map[key])
        return result
    }

    function relative(date) {
        if (!date) return ""
        if (typeof date === "number") date = new Date(date)
        if (typeof date === "string") date = new Date(date)
        var now = new Date()
        var diff = now.getTime() - date.getTime()
        var abs = Math.abs(diff)
        var suffix = diff >= 0 ? "ago" : "from now"
        abs = Math.floor(abs / 1000)
        if (abs < 60) return abs + "s " + suffix
        abs = Math.floor(abs / 60)
        if (abs < 60) return abs + "m " + suffix
        abs = Math.floor(abs / 60)
        if (abs < 24) return abs + "h " + suffix
        abs = Math.floor(abs / 24)
        if (abs < 30) return abs + "d " + suffix
        abs = Math.floor(abs / 30)
        if (abs < 12) return abs + "mo " + suffix
        abs = Math.floor(abs / 12)
        return abs + "y " + suffix
    }

    function isToday(date) {
        if (!date) return false
        if (typeof date === "number") date = new Date(date)
        if (typeof date === "string") date = new Date(date)
        var now = new Date()
        return date.getFullYear() === now.getFullYear() &&
               date.getMonth() === now.getMonth() &&
               date.getDate() === now.getDate()
    }

    function isTomorrow(date) {
        if (!date) return false
        if (typeof date === "number") date = new Date(date)
        if (typeof date === "string") date = new Date(date)
        var tomorrow = new Date()
        tomorrow.setDate(tomorrow.getDate() + 1)
        return date.getFullYear() === tomorrow.getFullYear() &&
               date.getMonth() === tomorrow.getMonth() &&
               date.getDate() === tomorrow.getDate()
    }

    function isYesterday(date) {
        if (!date) return false
        if (typeof date === "number") date = new Date(date)
        if (typeof date === "string") date = new Date(date)
        var yesterday = new Date()
        yesterday.setDate(yesterday.getDate() - 1)
        return date.getFullYear() === yesterday.getFullYear() &&
               date.getMonth() === yesterday.getMonth() &&
               date.getDate() === yesterday.getDate()
    }

    function startOfDay(date) {
        if (!date) date = new Date()
        if (typeof date === "number") date = new Date(date)
        var d = new Date(date)
        d.setHours(0, 0, 0, 0)
        return d
    }

    function endOfDay(date) {
        if (!date) date = new Date()
        if (typeof date === "number") date = new Date(date)
        var d = new Date(date)
        d.setHours(23, 59, 59, 999)
        return d
    }

    function addDays(date, days) {
        if (!date) date = new Date()
        if (typeof date === "number") date = new Date(date)
        var d = new Date(date)
        d.setDate(d.getDate() + days)
        return d
    }

    function addMonths(date, months) {
        if (!date) date = new Date()
        if (typeof date === "number") date = new Date(date)
        var d = new Date(date)
        d.setMonth(d.getMonth() + months)
        return d
    }

    function daysBetween(a, b) {
        if (!a || !b) return 0
        if (typeof a === "number") a = new Date(a)
        if (typeof b === "number") b = new Date(b)
        return Math.floor((b.getTime() - a.getTime()) / 86400000)
    }

    function isSameDay(a, b) {
        if (!a || !b) return false
        if (typeof a === "number") a = new Date(a)
        if (typeof b === "number") b = new Date(b)
        return a.getFullYear() === b.getFullYear() &&
               a.getMonth() === b.getMonth() &&
               a.getDate() === b.getDate()
    }

    function friendly(date) {
        if (!date) return ""
        if (typeof date === "number") date = new Date(date)
        if (typeof date === "string") date = new Date(date)
        if (isToday(date)) return "Today " + format(date, "hh:mm a")
        if (isTomorrow(date)) return "Tomorrow " + format(date, "hh:mm a")
        if (isYesterday(date)) return "Yesterday " + format(date, "hh:mm a")
        var now = new Date()
        if (date.getFullYear() === now.getFullYear())
            return format(date, "MMM d, hh:mm a")
        return format(date, "MMM d yyyy, hh:mm a")
    }
}
