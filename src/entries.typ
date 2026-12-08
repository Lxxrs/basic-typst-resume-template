#import "i18n.typ": translation
#import "links.typ": web-link

// Generic two by two component for resume
#let generic-two-by-two(
  top-left: "",
  top-right: "",
  bottom-left: "",
  bottom-right: "",
) = {
  [
    #top-left #h(1fr) #top-right \
    #bottom-left #h(1fr) #bottom-right
  ]
}

// Generic one by two component for resume
#let generic-one-by-two(
  left: "",
  right: "",
) = {
  [
    #left #h(1fr) #right
  ]
}

// The GPA follows the degree on its line, e.g. "Bachelor of Science, GPA: 3.9/4.0".
#let degree-with-gpa(degree, gpa) = {
  if gpa == "" {
    degree
  } else {
    context {
      let label = translation(text.lang).gpa
      if degree == "" [#label: #gpa] else [#degree, #label: #gpa]
    }
  }
}

// Section components below
#let edu(
  institution: "",
  dates: "",
  degree: "",
  gpa: "",
  location: "",
  // Makes dates on upper right like rest of components
  consistent: false,
) = {
  let degree = degree-with-gpa(degree, gpa)
  if consistent {
    // edu-constant style (dates top-right, location bottom-right)
    generic-two-by-two(
      top-left: strong(institution),
      top-right: dates,
      bottom-left: emph(degree),
      bottom-right: emph(location),
    )
  } else {
    // original edu style (location top-right, dates bottom-right)
    generic-two-by-two(
      top-left: strong(institution),
      top-right: location,
      bottom-left: emph(degree),
      bottom-right: emph(dates),
    )
  }
}

// A further degree at the institution of the edu above it. It continues that
// entry's lines, so write it on the line directly below the edu (or below
// another degree): no blank line, no bullets in between.
#let degree(
  degree: "",
  dates: "",
  gpa: "",
) = {
  [#linebreak()#emph(degree-with-gpa(degree, gpa)) #h(1fr) #emph(dates)]
}

#let work(
  title: "",
  dates: "",
  company: "",
  location: "",
  // Puts the company on top, for an employer with several roles (see role)
  company-first: false,
) = {
  if company-first {
    generic-two-by-two(
      top-left: strong(company),
      top-right: location,
      bottom-left: emph(title),
      bottom-right: emph(dates),
    )
  } else {
    generic-two-by-two(
      top-left: strong(title),
      top-right: dates,
      bottom-left: company,
      bottom-right: emph(location),
    )
  }
}

// A further role at the employer of the work above it (use company-first: true
// there). Each role can have its own bullets.
#let role(
  title: "",
  dates: "",
) = {
  // Always its own paragraph, so it may follow bullets or the work directly.
  [#parbreak()#emph(title) #h(1fr) #emph(dates)]
}

#let project(
  role: "",
  name: "",
  url: "",
  dates: "",
) = {
  generic-one-by-two(
    left: {
      if role == "" {
        [*#name* #if url != "" and dates != "" [ (#web-link(url))]]
      } else {
        [*#role*, #name #if url != "" and dates != "" [ (#web-link(url))]]
      }
    },
    right: {
      if dates == "" and url != "" {
        web-link(url)
      } else {
        dates
      }
    },
  )
}

#let certificates(
  name: "",
  issuer: "",
  url: "",
  date: "",
) = {
  [
    *#name*, #issuer
    #if url != "" {
      [ (#web-link(url))]
    }
    #h(1fr) #date
  ]
}

#let extracurriculars(
  activity: "",
  dates: "",
) = {
  generic-one-by-two(
    left: strong(activity),
    right: dates,
  )
}
