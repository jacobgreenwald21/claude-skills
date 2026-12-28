-- Keep "field" lines apart. Markdown joins consecutive lines into one
-- paragraph, so a block like
--   **Project:** x
--   **Skill misfires:** none
-- renders as one run-on line. A soft break followed by a bold label ending
-- in a colon (**Label:** or **Label**:) becomes a real line break.
-- Ordinary wrapped prose is left alone.

local function ends_with_colon(inl)
  if inl == nil then return false end
  local s = pandoc.utils.stringify(inl)
  return s:match(":%s*$") ~= nil
end

local function is_label(inlines, i)
  local el = inlines[i]
  if el == nil or el.t ~= "Strong" then return false end
  if ends_with_colon(el) then return true end
  local nxt = inlines[i + 1]
  return nxt ~= nil and nxt.t == "Str" and nxt.text:match("^:") ~= nil
end

local function fix(inlines)
  for i = 1, #inlines - 1 do
    if inlines[i].t == "SoftBreak" and is_label(inlines, i + 1) then
      inlines[i] = pandoc.LineBreak()
    end
  end
  return inlines
end

function Para(el) el.content = fix(el.content); return el end
function Plain(el) el.content = fix(el.content); return el end

-- A field line right after a list ("- last item\n**Next:** ...") is a lazy
-- continuation, so markdown puts it inside the last bullet. Cut it out and
-- put it back after the list as its own paragraph.
local function split_tail(list)
  local items = list.content
  local last = items[#items]
  if last == nil then return nil end
  local blk = last[#last]
  if blk == nil then return nil end
  if blk.t == "BulletList" or blk.t == "OrderedList" then return split_tail(blk) end
  if blk.t ~= "Plain" and blk.t ~= "Para" then return nil end
  local inl = blk.content
  for i = 1, #inl - 1 do
    if (inl[i].t == "LineBreak" or inl[i].t == "SoftBreak") and is_label(inl, i + 1) then
      local keep, rest = pandoc.Inlines({}), pandoc.Inlines({})
      for j = 1, i - 1 do keep:insert(inl[j]) end
      for j = i + 1, #inl do rest:insert(inl[j]) end
      blk.content = keep
      return pandoc.Para(rest)
    end
  end
  return nil
end

function Blocks(blocks)
  local out = pandoc.Blocks({})
  for _, b in ipairs(blocks) do
    out:insert(b)
    if b.t == "BulletList" or b.t == "OrderedList" then
      local tail = split_tail(b)
      if tail then out:insert(tail) end
    end
  end
  return out
end
