pragma Singleton
import QtQuick
import Quickshell
import "Kept.js" as K

// Days, times and choices in words.
Singleton {
  function day(d) {
    if (!d) return Look.t("someday")
    var n = K.daysBetween(Store.today, d)
    return n === 0 ? Look.t("today") : n === 1 ? Look.t("tomorrow") : n === -1 ? Look.t("yesterday") : n > 1 && n < 7 ? Look.day(d, "dddd") : Look.day(d, d.slice(0, 4) === Store.today.slice(0, 4) || Math.abs(n) < 200 ? "d MMM" : "d MMM yyyy")
  }
  function time(t) { return t ? K.clock(t, Store.h12) : Look.t("anytime") }
  function remind(m) { return m === null ? Look.t("remind.none") : m === 0 ? Look.t("remind.at") : m % 1440 === 0 ? Look.tn("remind.days", m / 1440) : m % 60 === 0 ? Look.tn("remind.hours", m / 60) : Look.tn("remind.minutes", m) }
  function ago(at) {
    var d = new Date(at), k = K.ymd(d), hm = K.clock(K.pad(d.getHours()) + ":" + K.pad(d.getMinutes()), Store.h12)
    return k === Store.today ? hm : day(k) + " " + hm
  }
  function left(s) { return Math.floor(s / 60) + ":" + K.pad(s % 60) }
}
