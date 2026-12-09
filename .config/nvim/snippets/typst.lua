return {
  {
    prefix = "zettel",
    body = {
      '#import ".utility/style.typ": style',
      "#show: style",
      "",
      '#let title = "${1:Title}"',
      "",
      "",
      "${2::ghost:}",
      "",
      "= #title",
      "$0",
      "",
      "= Links",
      "",
      "",
      '#bibliography(".utility/sources.yaml")',
    },
  },
}
