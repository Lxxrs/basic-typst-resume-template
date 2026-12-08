// The package's public interface: every name a resume can import, and
// nothing else. Each comes from the module that holds its code.
#import "resume.typ": resume
#import "entries.typ": (
  certificates, degree, edu, extracurriculars, generic-one-by-two, generic-two-by-two, project, role, work,
)
#import "dates.typ": dates-helper
#import "i18n.typ": section, tr
