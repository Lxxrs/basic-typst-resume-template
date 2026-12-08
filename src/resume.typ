#import "contact.typ": contact-line
#import "i18n.typ": translation

// The header with a circular photo to its right, as high as the header but at
// least 3cm, or `size` across. A header lower than the photo is centered beside it.
#let photo-beside(header, photo, size: auto, stroke: none, alt: none) = layout(region => {
  let gutter = 25pt
  let diameter = size
  if diameter == auto {
    // The text column narrows by the photo's width, which can wrap the
    // text and make it higher, so settle the size in a few passes.
    diameter = 3cm
    for _ in range(3) {
      diameter = calc.max(3cm, measure(header, width: region.width - gutter - diameter).height)
    }
  }
  grid(
    columns: (1fr, diameter),
    column-gutter: gutter,
    align: horizon,
    header,
    box(
      width: diameter,
      height: diameter,
      radius: diameter / 2,
      clip: true,
      stroke: stroke,
      image(photo, width: diameter, height: diameter, fit: "cover", alt: alt),
    ),
  )
})

#let resume(
  author: "",
  jobtitle: "",
  author-position: left,
  personal-info-position: left,
  pronouns: "",
  location: "",
  nationality: "",
  email: "",
  github: "",
  linkedin: "",
  phone: "",
  personal-site: "",
  orcid: "",
  // Further profiles, shown in this order between the fields above
  // (see the README for what each one takes)
  gitlab: "",
  codeberg: "",
  forgejo: "",
  mastodon: "",
  bluesky: "",
  matrix: "",
  signal: "",
  threema: "",
  discord: "",
  google-scholar: "",
  researchgate: "",
  dblp: "",
  accent-color: "#000000",
  // "" keeps links in accent-color.
  link-color: "",
  // An icon before each contact item (see the README). Without icons, items
  // that don't show an address get a label instead, e.g. "Signal: stuxf".
  contact-icons: true,
  font: "New Computer Modern",
  paper: "us-letter",
  // A length for all sides, or a dictionary like (x: 0.6in, y: 0.5in)
  margin: 0.5in,
  author-font-size: 20pt,
  font-size: 10pt,
  lang: "en",
  // Pass `read("your-photo.jpg", encoding: none)` (or `none`).
  profile-image: none,
  // The photo's diameter. `auto` makes it as high as the header text, and at
  // least 3cm.
  profile-image-size: auto,
  // Stretch lines to the full width. Off by default, since justified bullets
  // get wide gaps between words.
  justify: false,
  body,
) = {
  assert(
    profile-image == none or type(profile-image) == bytes,
    message: "profile-image must be bytes, e.g. read(\"your-photo.jpg\", encoding: none)",
  )
  assert(
    profile-image-size == auto or type(profile-image-size) == length,
    message: "profile-image-size must be auto or a length like 3.5cm, got: " + repr(profile-image-size),
  )

  // Sets document metadata
  set document(author: author, title: author)

  // Document-wide formatting, including font and margins
  set text(
    // LaTeX style font
    font: font,
    size: font-size,
    lang: lang,
    // Disable ligatures so ATS systems do not get confused when parsing fonts.
    ligatures: false,
  )

  // Recommended to have 0.5in margin on all sides
  set page(
    margin: margin,
    paper: paper,
  )

  // Links, and the contact icons, take link-color, or accent-color if it's "".
  let link-fill = rgb(if link-color == "" { accent-color } else { link-color })

  // Link styles
  show link: underline

  // Accent Color Styling
  show heading: set text(
    fill: rgb(accent-color),
  )

  show link: set text(fill: link-fill)

  // Name will be aligned left, bold and big
  show heading.where(level: 1): it => [
    #set align(author-position)
    #set text(
      weight: 700,
      size: author-font-size,
    )
    #pad(it.body)
  ]

  let header = {
    // Level 1 Heading
    [= #(author)]
    // Personal Info, with the job title (if any) on the line above it. No
    // extra top padding, so the gap after the name stays small.
    pad(
      align(personal-info-position)[
        #if jobtitle != "" [
          #text(weight: 700, size: 1.2em, fill: rgb(accent-color))[#jobtitle] \
        ]
        #contact-line(
          (
            pronouns: pronouns,
            phone: phone,
            location: location,
            nationality: nationality,
            email: email,
            github: github,
            gitlab: gitlab,
            codeberg: codeberg,
            forgejo: forgejo,
            linkedin: linkedin,
            mastodon: mastodon,
            bluesky: bluesky,
            matrix: matrix,
            signal: signal,
            threema: threema,
            discord: discord,
            personal-site: personal-site,
            google-scholar: google-scholar,
            researchgate: researchgate,
            dblp: dblp,
            orcid: orcid,
          ),
          icons: contact-icons,
          color: link-fill,
          lang: lang,
        )
      ],
    )
  }

  if profile-image == none {
    header
  } else {
    photo-beside(
      header,
      profile-image,
      size: profile-image-size,
      stroke: 1pt + rgb(accent-color),
      alt: translation(lang).photo.replace("{name}", author),
    )
  }

  // Main body.
  set par(justify: justify)

  // Small caps for section titles
  show heading.where(level: 2): it => [
    #pad(top: 0pt, bottom: -10pt, [#smallcaps(it.body)])
    #line(length: 100%, stroke: 1pt)
  ]

  body
}
