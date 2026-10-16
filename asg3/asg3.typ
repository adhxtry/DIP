#import "../template/pset.typ": pset

#show: pset.with(
  class: "E9 241: Digital Image Processing",
  title: "Assignment 3",
  student: "Adheesh Trivedi",
  date: datetime.today(),
  subproblems: "1. (a). (i)"
)

#set enum(numbering: "(a)")
#show enum.item: it => {
  block(it)
}

#include "reports/problem1.typ"

#include "reports/problem2.typ"

#include "reports/problem3.typ"

#include "reports/problem4.typ"
