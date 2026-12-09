#import "/src/lib.typ": *

// German: months, "heute" for an ongoing role, "Note" for the GPA, and section headings.
#show: resume.with(
  author: "Erika Mustermann",
  lang: "de",
  location: "Berlin",
  email: "erika@example.org",
  profile-image: read("/template/assets/profile.svg", encoding: none),
)

#section("education")

#edu(
  institution: "Technische Universität Berlin",
  location: "Berlin",
  dates: dates-helper(start-date: "2019-10", end-date: "2023-03"),
  degree: "Bachelor of Science, Informatik",
  gpa: "1,3",
)

#section("work")

#work(
  title: "Softwareentwicklerin",
  company: "Beispiel GmbH",
  location: "Hamburg",
  dates: dates-helper(start-date: datetime(year: 2023, month: 5, day: 1), end-date: "present"),
)
- Entwicklung einer Plattform für Rechnungen
#work(
  title: "Werkstudentin",
  company: "Muster AG",
  location: "Berlin",
  dates: dates-helper(start-date: "Sommer 2021", end-date: "2022-09"),
)
