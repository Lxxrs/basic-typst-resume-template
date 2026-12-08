// The rules behind tr, section and the package's words in each language.
#import "../../src/dates.typ": format-date
#import "../../src/i18n.typ": languages, pick, translation
#import "../../src/lib.typ": dates-helper, tr

// tr and section(en: ...) pick the resume's language, else English, else the
// first text given.
#assert.eq(pick((en: "Skills", de: "Kenntnisse"), "de"), "Kenntnisse")
#assert.eq(pick((en: "Skills", de: "Kenntnisse"), "fr"), "Skills")
#assert.eq(pick((de: "Kenntnisse", id: "Keahlian"), "fr"), "Kenntnisse")

// A language file fills in the words it leaves out from English, also inside
// a table, and a language without a file is English.
#assert.eq(translation("de").icons.github, "GitHub")
#assert.eq(translation("de").icons.phone, "Telefon")
#assert.eq(translation("fr"), translation("en"))

// Every language has twelve months.
#for code in languages { assert.eq(translation(code).months.len(), 12, message: code) }

#assert.eq(format-date("2023-08", translation("de")), "Aug. 2023")
#assert.eq(format-date(datetime(year: 2023, month: 3, day: 1), translation("id")), "Mar 2023")
#assert.eq(format-date("PRESENT", translation("id")), "Sekarang")
#assert.eq(format-date("Summer 2024", translation("de")), "Summer 2024")

// Content, such as a date written with tr, stays as given, also next to a
// date that is translated.
#assert.eq(format-date([Fall 2024], translation("de")), [Fall 2024])
#dates-helper(start-date: tr(en: "Summer 2024", de: "Sommer 2024"), end-date: "present")
#dates-helper(start-date: "2023-08", end-date: [Fall 2024])
