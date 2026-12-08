// The rules behind tr, section and the package's words in each language.
#import "/src/i18n.typ": languages, pick, translation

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
