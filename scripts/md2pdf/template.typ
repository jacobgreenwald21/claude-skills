#import "$style$": conf, callout

#let horizontalrule = line(length: 100%, stroke: 0.4pt + rgb("#d0d7de"))

#show terms: it => {
  it.children
    .map(child => [
      #strong[#child.term]
      #block(inset: (left: 1.5em, top: -0.4em))[#child.description]
      ])
    .join()
}

#show: doc => conf(
$if(title)$
  title: [$title$],
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(author)$
  authors: ($for(author)$(name: [$author$]),$endfor$),
$endif$
$if(date)$
  date: [$date$],
$endif$
  toc: $if(toc)$true$else$false$endif$,
  doc,
)

$body$
