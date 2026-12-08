#import "package.typ": *

// Put your personal information here, replacing mine
#let name = "Stephen Xu"
#let location = "San Diego, CA"
#let email = "stxu@hmc.edu"
// Addresses show without https://; their links in the PDF always carry it.
#let github = "github.com/stuxf"
#let linkedin = "linkedin.com/in/stuxf"
#let phone = "+1 (xxx) xxx-xxxx"
#let personal-site = "stuxf.dev"

#show: resume.with(
  author: name,
  // All the lines below are optional.
  // For example, if you want to to hide your phone number:
  // feel free to comment those lines out and they will not show.
  location: location,
  email: email,
  github: github,
  linkedin: linkedin,
  phone: phone,
  personal-site: personal-site,
  // More contact fields (gitlab, mastodon, orcid, …) are listed in the package README.
  // Each contact item has an icon. Set this to false for no icons; labels such
  // as "Signal: name" then name the services instead.
  contact-icons: true,
  accent-color: "#26428b",
  link-color: "#26428b",
  font: "New Computer Modern",
  // The resume's language: "en", "de" (German) or "id" (Indonesian). It picks
  // the text of each tr(en: …, de: …, id: …) in the sections, and translates
  // the dates and section headings.
  lang: "en",
  paper: "us-letter",
  margin: 0.5in,
  author-position: left,
  personal-info-position: left,
  // A circular profile photo to the right of the header. Replace assets/profile.jpg
  // with your own photo, or remove this line for a resume without one.
  profile-image: read("assets/profile.jpg", encoding: none),
  // Uncomment for a job title below your name.
  // jobtitle: tr(en: "Software Engineer", de: "Softwareentwickler", id: "Pengembang Perangkat Lunak"),
)

/*
 * Each section is a file in sections/, and starts with its heading:
 * #section("education") prints Education, Ausbildung or Pendidikan.
 * Text that differs by language goes in tr(en: …, de: …, id: …): a title, a
 * part of a line, or an entry's bullets. A language without its own text gets
 * the English one. In a resume in one language, write the text without tr.
 * You can use the specific formatting functions if needed
 * The following formatting functions are listed below
 * #edu(dates: "", degree: "", gpa: "", institution: "", location: "", consistent: false)
 * #degree(dates: "", degree: "", gpa: "") for a further degree, directly below an edu
 * #work(company: "", dates: "", location: "", title: "", company-first: false)
 * #role(dates: "", title: "") for a further role, below a company-first work
 * #project(dates: "", name: "", role: "", url: "")
 * certificates(name: "", issuer: "", url: "", date: "")
 * #extracurriculars(activity: "", dates: "")
 * #dates-helper(start-date: "2023-08", end-date: "present") gives "Aug 2023 – Present" in the resume's language
 * There are also the following generic functions that don't apply any formatting
 * #generic-two-by-two(top-left: "", top-right: "", bottom-left: "", bottom-right: "")
 * #generic-one-by-two(left: "", right: "")
 */

// The sections, in this order. Uncomment a line for one more section.
#include "sections/education.typ"
#include "sections/work.typ"
#include "sections/projects.typ"
// #include "sections/extracurriculars.typ"
// #include "sections/certificates.typ"
#include "sections/skills.typ"
