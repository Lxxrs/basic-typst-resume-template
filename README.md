# Basic Resume with photo

<div align="center">Version 0.2.10</div>

A simple, ATS-friendly resume template for [Typst](https://typst.app). It builds on [stuxf's basic-resume](https://github.com/stuxf/basic-typst-resume-template), which took its inspiration from [Jake's Resume](https://github.com/jakegut/resume) and [guided-resume-starter-cgc](https://typst.app/universe/package/guided-resume-starter-cgc/). I hope it's useful to others as well.

This fork adds:

- An optional round photo beside the header, and an optional job title below your name ([Profile Photo Header](#profile-photo-header)).
- An icon before each contact item, and more contact fields, from GitLab and Mastodon to Google Scholar and dblp ([Contact Fields](#contact-fields)).
- English, German and Indonesian. Dates, section headings and the package's other words follow `lang`, and `tr` keeps one resume in several languages ([Languages](#languages)).
- Several degrees or roles at one school or employer ([Several Degrees or Roles at One Place](#several-degrees-or-roles-at-one-place)).
- Smaller things: the GPA shows next to the degree, links get a color of their own, margins and justified text are settings ([Page Layout](#page-layout)), and date ranges use an en dash.
- Checks of what an ATS reads. Every change is tested against the text that pdftotext and pdfminer extract, and the template compiles as accessible PDF/UA-1 (`typst compile --pdf-standard ua-1`).

Install this fork locally by running `just install`, then import it as `@local/basic-resume:0.2.10` instead of `@preview/basic-resume:0.2.10`. The official package from Typst Universe stays untouched.

## Sample Resume

![Example resume rendered from the starter template](./example-resume.svg)

Also available as [PDF](./example-resume.pdf).

## Quick Start

`typst init @preview/basic-resume:0.2.10` creates the starter template:

- `main.typ` holds your details and settings, and the order of the sections.
- `sections/` holds a file per section with its entries: the text of your resume.
- `assets/` holds the photo beside the header. Put yours there and name it in
  `main.typ`, in place of the placeholder `profile.svg`.
- `package.typ` imports the package for all the other files, so a new version is
  one line to change.

The template is written in English, German and Indonesian at once: `lang` in
`main.typ` picks the language, and `tr(en: …, de: …, id: …)` holds the text
that differs (see [Languages](#languages)). For a resume in one language, write
the text without `tr`.

A resume in a single file needs no more than this:

```typst
#import "@preview/basic-resume:0.2.10": *

#show: resume.with(
  author: "Stephen Xu",
  location: "San Diego, CA",
  email: "stxu@hmc.edu",
  github: "stuxf",
  accent-color: "#26428b",
)

#section("work")

#work(
  title: "Software Engineer",
  company: "Acme Corp",
  location: "San Diego, CA",
  dates: dates-helper(start-date: "2024-05", end-date: "present"),
)
- Built the billing platform for two million customers
```

## Reference

Options and the parts of an entry are named, and all of them are optional. A
text left out, or given as `""`, doesn't show.

### Options of `resume`

| Option | Default | Sets |
|---|---|---|
| `author` | `""` | Your name: the resume's heading, and the PDF's title and author |
| `jobtitle` | `""` | A line below your name |
| `pronouns`, `phone`, `location`, `email`, `github`, … | `""` | Your contact details, see [Contact Fields](#contact-fields) |
| `contact-icons` | `true` | An icon before each contact detail |
| `profile-image`, `profile-image-size` | `none`, `auto` | A round photo beside the header, see [Profile Photo Header](#profile-photo-header) |
| `lang` | `"en"` | The language of dates, headings and labels, see [Languages](#languages) |
| `accent-color` | `"#000000"` | The color of your name, the job title and the section headings |
| `link-color` | `""` | The color of links and contact icons; `""` takes `accent-color` |
| `font` | `"New Computer Modern"` | The font |
| `font-size` | `10pt` | The size of the text |
| `author-font-size` | `20pt` | The size of your name |
| `author-position` | `left` | Where your name sits: `left`, `center` or `right` |
| `personal-info-position` | `left` | Where the job title and contact details sit |
| `paper` | `"us-letter"` | The paper size, see [Page Layout](#page-layout) |
| `margin` | `0.5in` | A length for all sides, or one per direction like `(x: 2cm, y: 1.5cm)` |
| `justify` | `false` | Whether lines stretch to the full width |

### Entries

An entry is one function. Its bullets follow it as a list (`- …`).

| Entry | Parts | Shows |
|---|---|---|
| `edu` | `institution`, `location`, `degree`, `gpa`, `dates`, `consistent: false` | The institution, with the location on the right; below, the degree and GPA, with the dates. `consistent: true` swaps the dates and the location, as in `work` |
| `degree` | `degree`, `gpa`, `dates` | A further degree below an `edu`, see [Several Degrees or Roles at One Place](#several-degrees-or-roles-at-one-place) |
| `work` | `title`, `company`, `location`, `dates`, `company-first: false` | The title, with the dates on the right; below, the company, with the location. `company-first: true` puts the company on top, for several `role`s |
| `role` | `title`, `dates` | A further role below a `work` with `company-first: true` |
| `project` | `name`, `role`, `url`, `dates` | The name (after the role, if given), with the dates on the right. The URL follows the name, or stands on the right when there are no dates |
| `certificates` | `name`, `issuer`, `url`, `date` | The name, issuer and URL, with the date on the right |
| `extracurriculars` | `activity`, `dates` | The activity, with the dates on the right |
| `generic-two-by-two` | `top-left`, `top-right`, `bottom-left`, `bottom-right` | Two lines, each with text on the left and on the right, without formatting |
| `generic-one-by-two` | `left`, `right` | One such line |

### Dates, Headings and Your Own Text

| Function | Gives |
|---|---|
| `dates-helper(start-date: "2023-08", end-date: "present")` | A date range with an en dash in the resume's language: Aug 2023 – Present |
| `section("work")` | A section heading in the resume's language; `section(en: "Hobbies", de: "Hobbys")` for any other heading |
| `tr(en: [Skills], de: [Kenntnisse])` | Your own text in the resume's language |

[Languages](#languages) explains all three.

## Page Layout

The page is US Letter with 0.5 in margins. For A4, as used in most of Europe,
set `paper: "a4"`; wider margins such as `margin: (x: 2cm, y: 1.5cm)` suit its
narrower page. Text is left-aligned; `justify: true` stretches each line to
the full width, which can leave wide gaps between words in short lines.

## Languages

`lang` sets the resume's language: `"en"` (English, the default), `"de"`
(German) or `"id"` (Indonesian). It translates the words the package prints
itself:

| | `"en"` | `"de"` | `"id"` |
| --- | --- | --- | --- |
| Dates | Aug 2023 – Present | Aug. 2023 – heute | Agu 2023 – Sekarang |
| GPA label | GPA: 3.9 | Note: 1,3 | IPK: 3,85 |

Dates are translated when you give `dates-helper` a `"YYYY-MM"` string, a
`datetime`, or `"present"`, as in `dates-helper(start-date: "2023-08", end-date:
"present")`. Any other text, such as `"Summer 2024"` or `"2025"`, prints as
you typed it. For such text in several languages, write it with `tr`:
`dates-helper(start-date: tr(en: "Summer 2024", de: "Sommer 2024"), end-date:
"present")`.

`section` prints a section heading in the resume's language, in place of
`== Heading`: `#section("work")` is Work Experience, Berufserfahrung or
Pengalaman Kerja. It takes these keys:

| Key | `"en"` | `"de"` | `"id"` |
| --- | --- | --- | --- |
| `"summary"` | Summary | Profil | Ringkasan |
| `"education"` | Education | Ausbildung | Pendidikan |
| `"work"` | Work Experience | Berufserfahrung | Pengalaman Kerja |
| `"projects"` | Projects | Projekte | Proyek |
| `"skills"` | Skills | Kenntnisse | Keahlian |
| `"languages"` | Languages | Sprachen | Bahasa |
| `"certificates"` | Certificates | Zertifikate | Sertifikat |
| `"publications"` | Publications | Publikationen | Publikasi |
| `"awards"` | Awards | Auszeichnungen | Penghargaan |
| `"volunteering"` | Volunteering | Ehrenamt | Pengalaman Relawan |
| `"extracurriculars"` | Extracurricular Activities | Außeruniversitäres Engagement | Kegiatan Ekstrakurikuler |

Any other heading takes its text in each language, as in
`#section(en: "Hobbies", de: "Hobbys")`; in a resume in one language,
`== Hobbies` works as well. The alt text of the photo and the contact icons,
which screen readers read, follows `lang` too. Other languages get the English
words, while hyphenation and quotation marks still follow `lang`.

`tr` does the same for your own text, so you can keep one resume in several
languages. Whatever reads the same in all of them, such as names, places and
dates, you write once:

```typst
#work(
  title: tr(en: "Software Engineer", de: "Softwareentwickler"),
  company: "Acme Corp",
  location: "Berlin",
  dates: dates-helper(start-date: "2023-08", end-date: "present"),
)
#tr(
  en: [
    - Built the billing platform for two million customers
  ],
  de: [
    - Aufbau der Abrechnungsplattform für zwei Millionen Kunden
  ],
)
```

A language without its own text gets the English one, or else the first one
given. The starter template is written this way, in all three languages.

Each language is one file in `src/lang/`. To add one, translate `en.toml` into
`src/lang/<code>.toml` and add the code to `languages` in `src/i18n.typ`.

## Contact Fields

Every contact field is optional and shown only when set, in the order of this table.
Profile fields accept a bare username or ID, or a full address. Addresses show
without `https://`, and every item links to the full address.

| Field | Example value | Shown as |
|---|---|---|
| `pronouns` | `"they/them"` | they/them |
| `phone` | `"+1 (xxx) xxx-xxxx"` | +1 (xxx) xxx-xxxx (linked as `tel:`) |
| `location`, `nationality` | `"San Diego, CA"` | San Diego, CA |
| `email` | `"stxu@hmc.edu"` | stxu@hmc.edu (linked as `mailto:`) |
| `github`, `gitlab`, `codeberg` | `"stuxf"` or `"github.com/stuxf"` | github.com/stuxf |
| `forgejo` | `"git.example.org/stuxf"` (self-hosted, so with the address) | git.example.org/stuxf |
| `linkedin` | `"stuxf"` or `"linkedin.com/in/stuxf"` | linkedin.com/in/stuxf |
| `mastodon` | `"@stuxf@mastodon.social"` or `"mastodon.social/@stuxf"` | @stuxf@mastodon.social |
| `bluesky` | `"stuxf.bsky.social"` | @stuxf.bsky.social |
| `matrix` | `"@stuxf:matrix.org"` | @stuxf:matrix.org |
| `signal` | `"stuxf.01"`, or `("stuxf.01", "https://signal.me/#eu/…")` for a link | stuxf.01 |
| `threema` | `"ABCD1234"` | ABCD1234 |
| `discord` | `"stuxf"`, or `("stuxf", "https://discord.com/users/<id>")` for a link | stuxf |
| `personal-site` | `"stuxf.dev"` or `"https://stuxf.dev/"` | stuxf.dev |
| `google-scholar` | the user ID, or the profile address | AbC123xyz |
| `researchgate` | `"Stephen-Xu"` | researchgate.net/profile/Stephen-Xu |
| `dblp` | the PID, e.g. `"l/YannLeCun"` | dblp.org/pid/l/YannLeCun |
| `orcid` | `"0000-0002-1825-0097"` | orcid.org/0000-0002-1825-0097 |

Each item has an icon in the link color (or the accent color), which names the
service. Messenger usernames and the Google Scholar ID show without their long
links, which stay behind the text. Signal and Discord links can't be built from
a username: pass the name and the link from the app as a pair.

`contact-icons: false` leaves out the icons. Signal, Threema, Discord and Google
Scholar then get a label, e.g. "Signal: stuxf.01".

The icons are images, so they add no text that an ATS would have to read, and
the PDF's text reads the same with and without them: "+1 (xxx) xxx-xxxx |
San Diego, CA | …", in order. For that, the bar between items is drawn, and the
text "|" sits invisibly beside the icon. Without it, the gap an icon leaves
would make text extraction split the contact line into separate blocks.

## Several Degrees or Roles at One Place

Further degrees at the same institution go on extra lines below `edu`. Write each
`degree` directly below the `edu` or the previous `degree`, with no blank line in
between; bullets for the institution follow the last one.

```typst
#edu(
  institution: "Example University",
  location: "Example City",
  degree: "Master of Science, Computer Science",
  dates: dates-helper(start-date: "2020", end-date: "2022"),
)
#degree(degree: "Bachelor of Science, Computer Science", dates: dates-helper(start-date: "2017", end-date: "2020"))
- Dean's List
```

For several roles at one employer, `company-first: true` puts the company on top,
and each further `role` gets its own title, dates and bullets.

```typst
#work(
  company: "Acme Corp",
  location: "Berlin",
  title: "Senior Engineer",
  dates: dates-helper(start-date: "2022", end-date: "present"),
  company-first: true,
)
- Led the platform team
#role(title: "Software Engineer", dates: dates-helper(start-date: "2019", end-date: "2022"))
- Built the billing service
```

## Publications

Typst's built-in bibliography lists publications from a BibTeX file, e.g. one
exported from Zotero or Google Scholar. `full: true` shows every entry, not
only cited ones, and a show rule puts your own name in bold:

```typst
#section("publications")

#show "S. Xu": strong
#bibliography("publications.bib", full: true, title: none, style: "ieee")
```

`style` takes any [built-in citation style](https://typst.app/docs/reference/model/bibliography/#parameters-style)
(e.g. `"apa"`, `"chicago-author-date"`) or a CSL file.

## Profile Photo Header

`profile-image` adds a circular photo to the right of the header. It is as
high as the text next to it, and at least 3 cm; `profile-image-size: 4cm` sets
the diameter instead. Text lower than the photo is centered beside it.

```typst
#show: resume.with(
  author: name,
  jobtitle: "Software Engineer",
  profile-image: read("assets/photo.jpg", encoding: none),
  // ... the rest of your options
)
```

`profile-image` defaults to `none` (no photo). The starter template sets it to
a placeholder, `assets/profile.svg`: put your photo in `assets/` and name it
there instead, or remove the line.

## License

The package is released under the [Unlicense](LICENSE), except for these bundled icons:

- `src/assets/icons/*.svg` except `dblp.svg`: [Font Awesome Free](https://fontawesome.com) 7.3.1 icons by
  Fonticons, Inc., licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
  ([Font Awesome Free license](https://fontawesome.com/license/free)). Each file keeps its attribution comment.
- `src/assets/icons/dblp.svg`: the dblp icon from [Simple Icons](https://simpleicons.org), under
  [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).
