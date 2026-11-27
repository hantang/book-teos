#import "config.typ": config, cover, toc

#show: config

#set document(
  title: [The Elements of Style],
  description: [With Revisions, an Introduction, and a (New) Chapter on Writing],
  author: ("William Strunk Jr.", "E. B. White"),
  date: datetime.today(),
)
#show: cover

#include "matters/main_front.typ"

#show: toc

#include "chapters/main_chap.typ"
#include "matters/main_back.typ"
