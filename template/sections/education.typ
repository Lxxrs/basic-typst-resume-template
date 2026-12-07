#import "../package.typ": *

#section("education")

#edu(
  institution: "Harvey Mudd College",
  location: "Claremont, CA",
  dates: dates-helper(start-date: "2023-08", end-date: "2027-05"),
  degree: tr(
    en: "Bachelor's of Science, Computer Science and Mathematics",
    de: "Bachelor of Science, Informatik und Mathematik",
    id: "Sarjana Sains, Ilmu Komputer dan Matematika",
  ),

  // Uncomment the line below if you want edu formatting to be consistent with everything else
  // consistent: true
)
- #tr(en: [Cumulative GPA], de: [Notendurchschnitt (GPA)], id: [IPK Kumulatif]): 4.0\/4.0 | Dean's List, Harvey S. Mudd Merit Scholarship, National Merit Scholarship
- #tr(
    en: [Relevant Coursework: Data Structures, Program Development, Microprocessors, Abstract Algebra I: Groups and Rings, Linear Algebra, Discrete Mathematics, Multivariable & Single Variable Calculus, Principles and Practice of Comp Sci],
    de: [Relevante Kurse: Datenstrukturen, Programmentwicklung, Mikroprozessoren, Abstrakte Algebra I: Gruppen und Ringe, Lineare Algebra, Diskrete Mathematik, Analysis I und II, Grundlagen und Praxis der Informatik],
    id: [Mata Kuliah Terkait: Struktur Data, Pengembangan Program, Mikroprosesor, Aljabar Abstrak I: Grup dan Ring, Aljabar Linear, Matematika Diskret, Kalkulus Peubah Tunggal & Peubah Banyak, Prinsip dan Praktik Ilmu Komputer],
  )
