#import "contact.typ": (
  bluesky-item, contact-icon, contact-separator, google-scholar-item, mastodon-item, matrix-item, messenger-item,
  profile-item, threema-item,
)
#import "i18n.typ": translation
#import "links.typ": web-link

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

  // Link styles
  show link: underline

  // Accent Color Styling
  show heading: set text(
    fill: rgb(accent-color),
  )

  show link: set text(
    fill: rgb(if link-color == "" { accent-color } else { link-color }),
  )

  // Name will be aligned left, bold and big
  show heading.where(level: 1): it => [
    #set align(author-position)
    #set text(
      weight: 700,
      size: author-font-size,
    )
    #pad(it.body)
  ]

  // Personal Info Helper
  let contact-item(value, link-type: "") = {
    if value != "" {
      if link-type != "" {
        link(link-type + value, value)
      } else {
        value
      }
    }
  }

  // Each contact item with the name of its icon. Without icons, labels name the
  // services whose text doesn't.
  let labeled = not contact-icons
  let items = (
    ("pronouns", contact-item(pronouns)),
    ("phone", contact-item(phone, link-type: "tel:")),
    ("location", contact-item(location)),
    ("nationality", contact-item(nationality)),
    ("email", contact-item(email, link-type: "mailto:")),
    ("github", profile-item(github, "github.com/")),
    ("gitlab", profile-item(gitlab, "gitlab.com/")),
    ("codeberg", profile-item(codeberg, "codeberg.org/")),
    ("forgejo", web-link(forgejo)),
    ("linkedin", profile-item(linkedin, "linkedin.com/in/")),
    ("mastodon", mastodon-item(mastodon)),
    ("bluesky", bluesky-item(bluesky)),
    ("matrix", matrix-item(matrix)),
    ("signal", messenger-item("Signal", signal, labeled: labeled)),
    ("threema", threema-item(threema, labeled: labeled)),
    ("discord", messenger-item("Discord", discord, labeled: labeled)),
    ("personal-site", web-link(personal-site)),
    ("google-scholar", google-scholar-item(google-scholar, labeled: labeled)),
    ("researchgate", profile-item(researchgate, "researchgate.net/profile/")),
    ("dblp", profile-item(dblp, "dblp.org/pid/")),
    (
      "orcid",
      profile-item(orcid, "orcid.org/"),
    ),
  )
    .filter(((name, item)) => item != none)
    .enumerate()
    .map(((i, (name, item))) => {
      if not contact-icons {
        item
      } else {
        let color = rgb(if link-color == "" { accent-color } else { link-color })
        [#contact-icon(name, color, translation(lang).icons.at(name), separator: i > 0)#item]
      }
    })

  let author-block = {
    // Level 1 Heading
    [= #(author)]
    // Personal Info, with the job title (if any) on the line above it. No
    // extra top padding, so the gap after the name stays small.
    pad(
      align(personal-info-position)[
        #if jobtitle != "" [
          #text(weight: 700, size: 1.2em, fill: rgb(accent-color))[#jobtitle] \
        ]
        #{
          // A line can break only after a separator, so a wrapped line ends
          // with "|" (or the bar) instead of starting with it.
          let shown = items.map(box)
          if contact-icons {
            shown.join(contact-separator)
          } else {
            shown.join("\u{a0}\u{a0}|  ")
          }
        }
      ],
    )
  }

  // An optional profile photo to the right of the header, as high as the text
  // next to it but at least 3cm, or of the size given. Text lower than the
  // photo is centered beside it.
  if profile-image != none {
    layout(size => {
      let gutter = 25pt
      let photo-size = profile-image-size
      if photo-size == auto {
        // The text column narrows by the photo's width, which can wrap the
        // text and make it higher, so settle the size in a few passes.
        photo-size = 3cm
        for _ in range(3) {
          photo-size = calc.max(3cm, measure(author-block, width: size.width - gutter - photo-size).height)
        }
      }
      grid(
        columns: (1fr, photo-size),
        column-gutter: gutter,
        align: horizon,
        author-block,
        box(
          width: photo-size,
          height: photo-size,
          radius: photo-size / 2,
          clip: true,
          stroke: 1pt + rgb(accent-color),
          image(
            profile-image,
            width: photo-size,
            height: photo-size,
            fit: "cover",
            alt: translation(lang).photo.replace("{name}", author),
          ),
        ),
      )
    })
  } else {
    author-block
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
