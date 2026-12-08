// The words the package prints itself, in the resume's language (`lang`).
// Each language is a TOML file in lang/, named by its code, and listed here.
// A word a language leaves out comes from English, as do all the words of a
// language without a file.
#let languages = ("en", "de", "id")
#let english = toml("lang/en.toml")
#let translations = {
  let all = (:)
  for code in languages {
    let words = english
    for (key, value) in toml("lang/" + code + ".toml") {
      let unknown(name) = "lang/" + code + ".toml: " + name + " is not a key of lang/en.toml"
      assert(key in english, message: unknown(key))
      if type(value) == dictionary {
        // A table, such as [sections], fills in word by word.
        for name in value.keys() { assert(name in english.at(key), message: unknown(key + "." + name)) }
        value = english.at(key) + value
      }
      words.insert(key, value)
    }
    all.insert(code, words)
  }
  all
}
#let translation(lang) = translations.at(lang, default: english)

// A date in the resume's language: a datetime or "YYYY-MM" becomes month and
// year ("Aug 2023", "Aug. 2023", "Agu 2023"), and "present" (any case) the
// word for an ongoing role. Other text, like "Summer 2024", stays as typed,
// and so does content, like a date written with tr().
#let iso-month = regex("^(\\d{4})-(0[1-9]|1[0-2])$")
#let localized-date(date) = (
  type(date) == datetime or type(date) == str and (lower(date) == "present" or date.match(iso-month) != none)
)
#let format-date(date, words) = {
  if type(date) == datetime { return words.months.at(date.month() - 1) + " " + str(date.year()) }
  if type(date) != str { return date }
  if lower(date) == "present" { return words.present }
  let iso = date.match(iso-month)
  if iso == none { return date }
  let (year, month) = iso.captures.map(int)
  words.months.at(month - 1) + " " + str(year)
}

// Your own text in the resume's language: tr(en: [Skills], de: [Kenntnisse])
// shows the text given for `lang`. A language without its own text gets the
// English one, or else the first one given. In a resume kept in several
// languages, whatever reads the same in all of them is written once.
#let pick(texts, lang) = texts.at(lang, default: texts.at("en", default: texts.values().first()))
#let tr(..texts) = {
  assert(
    texts.pos().len() == 0 and texts.named().len() > 0,
    message: "tr takes the text in each language by its code, e.g. tr(en: [Skills], de: [Kenntnisse])",
  )
  context pick(texts.named(), text.lang)
}

// A section heading in the resume's language. section("work") prints "Work
// Experience", "Berufserfahrung" or "Pengalaman Kerja", for the keys of
// [sections] in lang/en.toml. Any other heading takes its text in each
// language, as tr does: section(en: "Hobbies", de: "Hobbys"). (A heading of
// == #tr(...) would have no title for its bookmark and for PDF/UA.)
#let section(..args) = {
  let (keys, texts) = (args.pos(), args.named())
  let known = english.sections.keys()
  let usage = (
    "section takes one of "
      + known.map(repr).join(", ")
      + ", or the heading in each language, e.g. section(en: \"Hobbies\", de: \"Hobbys\")"
  )
  if texts.len() > 0 {
    assert(keys.len() == 0, message: usage)
    context heading(level: 2, pick(texts, text.lang))
  } else {
    let got = if keys.len() > 0 { ", got " + keys.map(repr).join(", ") } else { "" }
    assert(keys.len() == 1 and keys.first() in known, message: usage + got)
    context heading(level: 2, translation(text.lang).sections.at(keys.first()))
  }
}
