-- The Org reader keeps source names and Babel headers on code blocks.
local labels = {}

function CodeBlock(block)
  local header = ""
  if block.classes:includes("r") then
    local label = block.identifier
    assert(label:match("^[%a][%w_-]*$"), "Name each R block with #+name")
    assert(not labels[label], "Repeated chunk name: " .. label)
    labels[label] = true
    local opts = block.attributes
    assert(not opts.include or opts.include == "no", "Unsupported :include in " .. label)
    assert(not opts.eval or opts.eval == "never-export", "Unsupported :eval in " .. label)
    header = "{r " .. label
    if opts.include == "no" then header = header .. ", include = FALSE" end
    if opts.eval == "never-export" then header = header .. ", eval = FALSE" end
    header = header .. "}"
  end
  return pandoc.RawBlock("markdown", "```" .. header .. "\n" .. block.text .. "```")
end

function Header(h)
  h.level = h.level + 1
  return h
end

function Pandoc(doc)
  local title = pandoc.utils.stringify(assert(doc.meta.title, "Missing #+title"))
  local yaml = [=[---
title: "%s"
output: rmarkdown::html_vignette
vignette: >
  %%\VignetteIndexEntry{%s}
  %%\VignetteEngine{knitr::rmarkdown}
  %%\VignetteEncoding{UTF-8}
---

<!-- Edit the source in org/ and run bash scripts/vignettes.sh. -->]=]
  doc.blocks:insert(1, pandoc.RawBlock("markdown", yaml:format(title, title)))
  return doc
end
