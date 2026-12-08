// Which dates dates-helper translates into the resume's language, and that
// everything else stays as given.
#import "/src/dates.typ": format-date
#import "/src/i18n.typ": translation
#import "/src/lib.typ": dates-helper, tr

#assert.eq(format-date("2023-08", translation("de")), "Aug. 2023")
#assert.eq(format-date(datetime(year: 2023, month: 3, day: 1), translation("id")), "Mar 2023")
#assert.eq(format-date("PRESENT", translation("id")), "Sekarang")
#assert.eq(format-date("Summer 2024", translation("de")), "Summer 2024")

// A range of other text comes back unchanged, as a string.
#assert.eq(dates-helper(end-date: "2024"), "2024")

// Content, such as a date written with tr, stays as given, also next to a
// date that is translated.
#assert.eq(format-date([Fall 2024], translation("de")), [Fall 2024])
#dates-helper(start-date: tr(en: "Summer 2024", de: "Sommer 2024"), end-date: "present")
#dates-helper(start-date: "2023-08", end-date: [Fall 2024])
