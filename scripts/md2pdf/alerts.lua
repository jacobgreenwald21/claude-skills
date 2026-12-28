-- GitHub alerts (> [!NOTE] etc.) -> callout() from style.typ.
-- Pandoc's typst writer otherwise drops the alert type and its styling.
local kinds = { note = true, tip = true, important = true, warning = true, caution = true }

function Div(el)
  local kind = el.classes[1]
  if not kinds[kind] then return nil end
  local body = {}
  for _, b in ipairs(el.content) do
    if not (b.t == "Div" and b.classes:includes("title")) then table.insert(body, b) end
  end
  local out = { pandoc.RawBlock("typst", '#callout("' .. kind .. '")[') }
  for _, b in ipairs(body) do table.insert(out, b) end
  table.insert(out, pandoc.RawBlock("typst", "]"))
  return out
end
