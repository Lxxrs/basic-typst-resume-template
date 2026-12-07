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
// word for an ongoing role. Other text, like "Summer 2024", stays as typed.
#let iso-month = regex("^(\\d{4})-(0[1-9]|1[0-2])$")
#let localized-date(date) = type(date) == datetime or lower(date) == "present" or date.match(iso-month) != none
#let format-date(date, words) = {
  if type(date) == datetime { return words.months.at(date.month() - 1) + " " + str(date.year()) }
  if lower(date) == "present" { return words.present }
  let iso = date.match(iso-month)
  if iso == none { return date }
  let (year, month) = iso.captures.map(int)
  words.months.at(month - 1) + " " + str(year)
}

// A section heading in the resume's language: section("work") prints "Work
// Experience", "Berufserfahrung" or "Pengalaman Kerja". It takes the keys of
// [sections] in lang/en.toml; for any other heading, write == Heading.
#let section(key) = {
  let keys = english.sections.keys()
  assert(
    key in keys,
    message: "section takes one of "
      + keys.map(repr).join(", ")
      + ", got "
      + repr(key)
      + "; for another heading, write == Heading",
  )
  context heading(level: 2, translation(text.lang).sections.at(key))
}
