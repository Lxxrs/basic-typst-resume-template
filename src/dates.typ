#import "i18n.typ": translation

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

// Cannot just use normal -- ligature because ligatures are disabled for good reasons
#let dates-helper(
  start-date: "",
  end-date: "",
) = {
  // Replace em dash with en dash but keep spaces otherwise it looks pretty cramped.
  let join(start, end) = if start == "" { end } else { start + " " + sym.dash.en + " " + end }
  if localized-date(start-date) or localized-date(end-date) {
    context {
      let words = translation(text.lang)
      join(if start-date == "" { "" } else { format-date(start-date, words) }, format-date(end-date, words))
    }
  } else {
    // Plain text stays a string, as before.
    join(start-date, end-date)
  }
}
