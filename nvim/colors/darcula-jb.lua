-- darcula-jb: JetBrains IntelliJ "Darcula" 재현
--
-- 색 출처 (값을 그대로 옮김):
--   에디터: intellij-community platform/platform-resources/src/DefaultColorSchemesManager.xml 의 <scheme name="Darcula">
--   UI(팝업·상태줄·패널): platform/platform-resources/src/themes/darcula.theme.json
-- 원본에 대응 항목이 없는 Neovim 전용 그룹만 같은 팔레트 안에서 골랐다.
--
-- Java 의미 강조는 jdtls semantic token(@lsp.*)으로 맞춘다:
--   메서드 호출은 기본색, 선언만 노랑 / 필드 보라, static은 이탤릭 / 어노테이션 노랑 / 타입 파라미터 청록

vim.cmd("hi clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.g.colors_name = "darcula-jb"

local c = {
  -- 에디터 (Darcula scheme)
  bg = "#2B2B2B", -- TEXT background
  fg = "#A9B7C6", -- TEXT foreground
  caret = "#BBBBBB", -- CARET_COLOR
  caret_row = "#323232", -- CARET_ROW_COLOR
  gutter = "#313335", -- GUTTER_BACKGROUND
  line_nr = "#606366", -- LINE_NUMBERS_COLOR
  line_nr_cur = "#A4A3A3", -- LINE_NUMBER_ON_CARET_ROW_COLOR
  selection = "#214283", -- SELECTION_BACKGROUND
  indent = "#373737", -- INDENT_GUIDE
  indent_sel = "#505050", -- SELECTED_INDENT_GUIDE
  margin = "#4D4D4D", -- RIGHT_MARGIN_COLOR
  whitespace = "#606060", -- WHITESPACES
  tearline = "#555555", -- TEARLINE_COLOR

  keyword = "#CC7832", -- DEFAULT_KEYWORD (, ; 도 같은 색)
  string = "#6A8759", -- DEFAULT_STRING
  number = "#6897BB", -- DEFAULT_NUMBER
  comment = "#808080", -- DEFAULT_LINE/BLOCK_COMMENT
  doc = "#629755", -- DEFAULT_DOC_COMMENT (italic)
  doc_tag_value = "#8A653B", -- DEFAULT_DOC_COMMENT_TAG_VALUE
  doc_markup = "#77B767", -- DEFAULT_DOC_MARKUP
  func_decl = "#FFC66D", -- DEFAULT_FUNCTION_DECLARATION
  field = "#9876AA", -- DEFAULT_INSTANCE_FIELD / STATIC_FIELD(italic) / CONSTANT(italic)
  metadata = "#BBB529", -- DEFAULT_METADATA (어노테이션)
  type_param = "#507874", -- TYPE_PARAMETER_NAME_ATTRIBUTES
  class_ref = "#769AA5", -- DEFAULT_CLASS_REFERENCE (Java 외 언어)
  unused = "#72737A", -- NOT_USED_ELEMENT_ATTRIBUTES
  todo = "#A8C023", -- TODO_DEFAULT_ATTRIBUTES (italic)
  link = "#287BDE", -- HYPERLINK_ATTRIBUTES
  tag = "#E8BF6A", -- XML/HTML 태그
  tag_attr = "#BABABA", -- XML/HTML 속성

  error = "#BC3F3C", -- ERRORS_ATTRIBUTES / WRONG_REFERENCES
  error_text = "#FF6B68", -- CONSOLE_ERROR_OUTPUT
  warning = "#BE9117", -- WARNING stripe
  warning_bg = "#52503A", -- WARNING_ATTRIBUTES background
  info = "#AEAE80", -- INFO_ATTRIBUTES effect
  typo = "#659C6B", -- TYPO

  search = "#32593D", -- TEXT_SEARCH_RESULT_ATTRIBUTES
  search_cur = "#155221", -- SEARCH_RESULT_ATTRIBUTES
  ref_read = "#344134", -- IDENTIFIER_UNDER_CARET_ATTRIBUTES
  ref_write = "#532B2E", -- WRITE_SEARCH_RESULT_ATTRIBUTES
  brace_fg = "#FFEF28", -- MATCHED_BRACE_ATTRIBUTES
  brace_bg = "#3B514D",
  brace_bad = "#D1243B", -- UNMATCHED_BRACE_ATTRIBUTES
  fold_fg = "#8C8C8C", -- FOLDED_TEXT_ATTRIBUTES
  fold_bg = "#3A3A3A",
  hint_fg = "#787878", -- INLAY_DEFAULT
  hint_bg = "#3B3B3B",
  hint_cur_fg = "#ACACAC", -- INLINE_PARAMETER_HINT_CURRENT
  hint_cur_bg = "#305D78",
  breakpoint = "#3A2323", -- BREAKPOINT_ATTRIBUTES
  exec_point = "#2D6099", -- EXECUTIONPOINT_ATTRIBUTES

  diff_add = "#294436", -- DIFF_INSERTED
  diff_del = "#484A4A", -- DIFF_DELETED
  diff_change = "#385570", -- DIFF_MODIFIED
  diff_text = "#43698D", -- DIFF_MODIFIED stripe (줄 안 변경 부분)
  diff_conflict = "#45302B", -- DIFF_CONFLICT
  git_add = "#629755", -- FILESTATUS_ADDED
  git_change = "#6897BB", -- FILESTATUS_MODIFIED
  git_delete = "#6C6C6C", -- FILESTATUS_DELETED

  -- UI (darcula.theme.json)
  panel = "#3C3F41", -- *.background (팝업·상태줄·패널)
  panel_fg = "#BBBBBB", -- *.foreground
  lookup = "#46484A", -- LOOKUP_COLOR (자동완성 목록)
  lookup_sel = "#113A5C", -- CompletionPopup.selectionBackground
  match = "#589DF6", -- CompletionPopup.matchForeground
  popup_border = "#616161", -- Popup.borderColor
  separator = "#515151", -- Separator.separatorColor
  tab_active = "#4E5254", -- EditorTabs.underlinedTabBackground
  tab_underline = "#4A88C7", -- TabbedPane.underlineColor
  list_inactive = "#0D293E", -- *.selectionInactiveBackground
  dim = "#777777", -- *.disabledForeground
}

local function hl(group, spec)
  vim.api.nvim_set_hl(0, group, spec)
end

local groups = {
  -- ── 에디터 기본 ───────────────────────────────────────────────────────
  Normal = { fg = c.fg, bg = c.bg },
  NormalNC = { fg = c.fg, bg = c.bg },
  NormalFloat = { fg = c.panel_fg, bg = c.panel },
  FloatBorder = { fg = c.popup_border, bg = c.panel },
  FloatTitle = { fg = c.panel_fg, bg = c.panel, bold = true },
  FloatFooter = { fg = c.comment, bg = c.panel },
  Cursor = { fg = c.bg, bg = c.caret },
  lCursor = { link = "Cursor" },
  CursorIM = { link = "Cursor" },
  TermCursor = { link = "Cursor" },
  CursorLine = { bg = c.caret_row },
  CursorColumn = { bg = c.caret_row },
  ColorColumn = { bg = c.caret_row },
  LineNr = { fg = c.line_nr, bg = c.gutter },
  LineNrAbove = { link = "LineNr" },
  LineNrBelow = { link = "LineNr" },
  CursorLineNr = { fg = c.line_nr_cur, bg = c.gutter },
  SignColumn = { bg = c.gutter },
  CursorLineSign = { bg = c.gutter },
  FoldColumn = { fg = c.line_nr, bg = c.gutter },
  CursorLineFold = { fg = c.line_nr, bg = c.gutter },
  Folded = { fg = c.fold_fg, bg = c.fold_bg },
  Visual = { bg = c.selection },
  VisualNOS = { bg = c.selection },
  Search = { bg = c.search },
  CurSearch = { bg = c.search_cur },
  IncSearch = { bg = c.search_cur },
  Substitute = { bg = c.ref_write },
  MatchParen = { fg = c.brace_fg, bg = c.brace_bg, bold = true },
  NonText = { fg = c.whitespace },
  Whitespace = { fg = c.indent_sel },
  SpecialKey = { fg = c.whitespace },
  EndOfBuffer = { fg = c.bg },
  Conceal = { fg = c.comment },
  WinSeparator = { fg = c.separator, bg = c.bg },
  VertSplit = { link = "WinSeparator" },
  StatusLine = { fg = c.panel_fg, bg = c.panel },
  StatusLineNC = { fg = c.dim, bg = c.panel },
  WinBar = { fg = c.panel_fg, bg = c.bg },
  WinBarNC = { fg = c.dim, bg = c.bg },
  TabLine = { fg = c.dim, bg = c.panel },
  TabLineFill = { bg = c.panel },
  TabLineSel = { fg = c.panel_fg, bg = c.tab_active, underline = true, sp = c.tab_underline },
  Pmenu = { fg = c.panel_fg, bg = c.lookup },
  PmenuSel = { bg = c.lookup_sel },
  PmenuKind = { fg = c.comment, bg = c.lookup },
  PmenuKindSel = { fg = c.comment, bg = c.lookup_sel },
  PmenuExtra = { fg = c.comment, bg = c.lookup },
  PmenuExtraSel = { fg = c.comment, bg = c.lookup_sel },
  PmenuMatch = { fg = c.match, bold = true },
  PmenuMatchSel = { fg = c.match, bold = true },
  PmenuSbar = { bg = c.lookup },
  PmenuThumb = { bg = c.separator },
  WildMenu = { link = "PmenuSel" },
  QuickFixLine = { bg = c.selection },
  Directory = { fg = c.number },
  Title = { fg = c.func_decl, bold = true },
  ErrorMsg = { fg = c.error_text },
  WarningMsg = { fg = c.warning },
  MoreMsg = { fg = c.string },
  ModeMsg = { fg = c.panel_fg, bold = true },
  Question = { fg = c.number },
  MsgArea = { fg = c.fg },
  SpellBad = { undercurl = true, sp = c.typo },
  SpellCap = { undercurl = true, sp = c.typo },
  SpellLocal = { undercurl = true, sp = c.typo },
  SpellRare = { undercurl = true, sp = c.typo },

  -- ── 레거시 syntax ─────────────────────────────────────────────────────
  Comment = { fg = c.comment },
  Constant = { fg = c.field, italic = true },
  String = { fg = c.string },
  Character = { fg = c.string },
  Number = { fg = c.number },
  Float = { fg = c.number },
  Boolean = { fg = c.keyword },
  Identifier = { fg = c.fg },
  Function = { fg = c.func_decl },
  Statement = { fg = c.keyword },
  Conditional = { fg = c.keyword },
  Repeat = { fg = c.keyword },
  Label = { fg = c.fg },
  Operator = { fg = c.fg },
  Keyword = { fg = c.keyword },
  Exception = { fg = c.keyword },
  PreProc = { fg = c.metadata },
  Include = { fg = c.keyword },
  Define = { fg = c.keyword },
  Macro = { fg = c.metadata },
  PreCondit = { fg = c.metadata },
  Type = { fg = c.fg },
  StorageClass = { fg = c.keyword },
  Structure = { fg = c.keyword },
  Typedef = { fg = c.keyword },
  Special = { fg = c.keyword },
  SpecialChar = { fg = c.keyword },
  Tag = { fg = c.tag },
  Delimiter = { fg = c.fg },
  SpecialComment = { fg = c.doc, italic = true },
  Debug = { fg = c.keyword },
  Underlined = { fg = c.link, underline = true },
  Ignore = { fg = c.comment },
  Error = { fg = c.error_text },
  Todo = { fg = c.todo, italic = true },
  Added = { fg = c.git_add },
  Changed = { fg = c.git_change },
  Removed = { fg = c.git_delete },

  -- ── treesitter ───────────────────────────────────────────────────────
  ["@variable"] = { fg = c.fg },
  ["@variable.builtin"] = { fg = c.keyword }, -- this, super
  ["@variable.parameter"] = { fg = c.fg },
  ["@variable.member"] = { fg = c.field },
  ["@constant"] = { fg = c.field, italic = true },
  ["@constant.builtin"] = { fg = c.keyword }, -- null, true, false
  ["@constant.macro"] = { fg = c.field, italic = true },
  ["@module"] = { fg = c.fg },
  ["@label"] = { fg = c.fg },
  ["@string"] = { fg = c.string },
  ["@string.documentation"] = { fg = c.doc, italic = true },
  ["@string.escape"] = { fg = c.keyword },
  ["@string.regexp"] = { fg = c.string },
  ["@string.special"] = { fg = c.keyword },
  ["@string.special.url"] = { fg = c.link, underline = true },
  ["@character"] = { fg = c.string },
  ["@character.special"] = { fg = c.keyword },
  ["@boolean"] = { fg = c.keyword },
  ["@number"] = { fg = c.number },
  ["@number.float"] = { fg = c.number },
  ["@type"] = { fg = c.fg }, -- Darcula Java: 클래스 이름은 기본색
  ["@type.builtin"] = { fg = c.keyword }, -- int, void, var …
  ["@type.definition"] = { fg = c.fg },
  ["@attribute"] = { fg = c.metadata }, -- @Override 등
  ["@attribute.builtin"] = { fg = c.metadata },
  ["@property"] = { fg = c.field },
  ["@function"] = { fg = c.func_decl }, -- 선언
  ["@function.builtin"] = { fg = c.fg },
  ["@function.call"] = { fg = c.fg }, -- 호출은 기본색
  ["@function.macro"] = { fg = c.metadata },
  ["@function.method"] = { fg = c.func_decl },
  ["@function.method.call"] = { fg = c.fg },
  ["@constructor"] = { fg = c.fg },
  ["@operator"] = { fg = c.fg },
  ["@keyword"] = { fg = c.keyword },
  ["@punctuation.delimiter"] = { fg = c.fg }, -- . 은 기본색
  ["@punctuation.delimiter.separator"] = { fg = c.keyword }, -- , ; 은 주황 (after/queries/java)
  ["@punctuation.bracket"] = { fg = c.fg },
  ["@punctuation.special"] = { fg = c.keyword },
  ["@comment"] = { fg = c.comment },
  ["@comment.documentation"] = { fg = c.doc, italic = true },
  ["@comment.error"] = { fg = c.error_text, bold = true },
  ["@comment.warning"] = { fg = c.warning, bold = true },
  ["@comment.todo"] = { fg = c.todo, italic = true },
  ["@comment.note"] = { fg = c.todo, italic = true },
  ["@tag"] = { fg = c.tag },
  ["@tag.builtin"] = { fg = c.tag },
  ["@tag.attribute"] = { fg = c.tag_attr },
  ["@tag.delimiter"] = { fg = c.tag },
  ["@markup.heading"] = { fg = c.keyword, bold = true },
  ["@markup.strong"] = { bold = true },
  ["@markup.italic"] = { italic = true },
  ["@markup.strikethrough"] = { strikethrough = true },
  ["@markup.underline"] = { underline = true },
  ["@markup.quote"] = { fg = c.comment, italic = true },
  ["@markup.raw"] = { fg = c.string },
  ["@markup.link"] = { fg = c.link },
  ["@markup.link.url"] = { fg = c.link, underline = true },
  ["@markup.link.label"] = { fg = c.number },
  ["@markup.list"] = { fg = c.keyword },
  ["@diff.plus"] = { fg = c.git_add },
  ["@diff.minus"] = { fg = c.error_text },
  ["@diff.delta"] = { fg = c.git_change },
  -- 설정 파일: IntelliJ는 YAML/properties 키를 주황, 값을 초록으로 표시
  ["@property.yaml"] = { fg = c.keyword },
  ["@property.properties"] = { fg = c.keyword },
  ["@property.json"] = { fg = c.field },

  -- ── LSP semantic tokens (jdtls) ─────────────────────────────────────
  ["@lsp.type.class"] = {},
  ["@lsp.type.interface"] = {},
  ["@lsp.type.enum"] = {},
  ["@lsp.type.record"] = {},
  ["@lsp.type.type"] = {},
  ["@lsp.type.namespace"] = { fg = c.fg },
  ["@lsp.type.typeParameter"] = { fg = c.type_param },
  ["@lsp.type.enumMember"] = { fg = c.field, italic = true },
  ["@lsp.type.property"] = { fg = c.field },
  ["@lsp.type.recordComponent"] = { fg = c.field },
  ["@lsp.type.method"] = { fg = c.fg }, -- 호출
  ["@lsp.type.annotation"] = { fg = c.metadata },
  ["@lsp.type.annotationMember"] = { fg = c.fg },
  ["@lsp.type.parameter"] = { fg = c.fg },
  ["@lsp.type.variable"] = { fg = c.fg },
  ["@lsp.type.modifier"] = { fg = c.keyword },
  ["@lsp.type.keyword"] = { fg = c.keyword },
  ["@lsp.typemod.method.declaration"] = { fg = c.func_decl }, -- 메서드·생성자 선언
  ["@lsp.typemod.method.static"] = { italic = true }, -- static 메서드
  ["@lsp.typemod.property.static"] = { fg = c.field, italic = true }, -- static 필드·상수
  ["@lsp.typemod.variable.static"] = { fg = c.field, italic = true },
  ["@lsp.mod.deprecated"] = { strikethrough = true },

  -- ── 진단 ─────────────────────────────────────────────────────────────
  DiagnosticError = { fg = c.error_text },
  DiagnosticWarn = { fg = c.warning },
  DiagnosticInfo = { fg = c.number },
  DiagnosticHint = { fg = c.comment },
  DiagnosticOk = { fg = c.string },
  DiagnosticUnderlineError = { undercurl = true, sp = c.error },
  DiagnosticUnderlineWarn = { undercurl = true, sp = c.warning },
  DiagnosticUnderlineInfo = { undercurl = true, sp = c.info },
  DiagnosticUnderlineHint = { underline = true, sp = c.comment },
  DiagnosticUnnecessary = { fg = c.unused },
  DiagnosticDeprecated = { strikethrough = true },
  DiagnosticVirtualTextError = { fg = c.error_text, bg = c.caret_row },
  DiagnosticVirtualTextWarn = { fg = c.warning, bg = c.caret_row },
  DiagnosticVirtualTextInfo = { fg = c.number, bg = c.caret_row },
  DiagnosticVirtualTextHint = { fg = c.comment, bg = c.caret_row },
  DiagnosticSignError = { fg = c.error_text, bg = c.gutter },
  DiagnosticSignWarn = { fg = c.warning, bg = c.gutter },
  DiagnosticSignInfo = { fg = c.number, bg = c.gutter },
  DiagnosticSignHint = { fg = c.comment, bg = c.gutter },

  -- ── LSP UI ───────────────────────────────────────────────────────────
  LspReferenceText = { bg = c.ref_read },
  LspReferenceRead = { bg = c.ref_read },
  LspReferenceWrite = { bg = c.ref_write },
  LspInlayHint = { fg = c.hint_fg, bg = c.hint_bg },
  LspSignatureActiveParameter = { fg = c.hint_cur_fg, bg = c.hint_cur_bg },
  LspCodeLens = { fg = c.hint_fg },
  LspInfoBorder = { link = "FloatBorder" },

  -- ── diff / git ───────────────────────────────────────────────────────
  DiffAdd = { bg = c.diff_add },
  DiffDelete = { fg = c.git_delete, bg = c.diff_del },
  DiffChange = { bg = c.diff_change },
  DiffText = { bg = c.diff_text },
  GitSignsAdd = { fg = c.git_add, bg = c.gutter },
  GitSignsChange = { fg = c.git_change, bg = c.gutter },
  GitSignsDelete = { fg = c.git_delete, bg = c.gutter },
  GitSignsAddInline = { bg = c.diff_add },
  GitSignsChangeInline = { bg = c.diff_text },
  GitSignsDeleteInline = { bg = c.diff_del },
  DiffviewFilePanelTitle = { fg = c.panel_fg, bold = true },
  DiffviewFilePanelCounter = { fg = c.number },
  DiffviewStatusAdded = { fg = c.git_add },
  DiffviewStatusModified = { fg = c.git_change },
  DiffviewStatusDeleted = { fg = c.git_delete },
  DiffviewDiffAddAsDelete = { bg = c.diff_conflict },

  -- ── 디버거 ───────────────────────────────────────────────────────────
  DapBreakpoint = { fg = c.error_text, bg = c.gutter },
  DapBreakpointLine = { bg = c.breakpoint },
  DapStopped = { fg = c.func_decl, bg = c.gutter },
  DapStoppedLine = { bg = c.exec_point },
  NvimDapVirtualText = { fg = c.hint_fg, bg = c.hint_bg },

  -- ── 플러그인 ─────────────────────────────────────────────────────────
  SnacksIndent = { fg = c.indent },
  SnacksIndentScope = { fg = c.indent_sel },
  SnacksPickerMatch = { fg = c.match, bold = true },
  SnacksPickerListCursorLine = { bg = c.lookup_sel },
  SnacksPickerDir = { fg = c.comment },
  SnacksDashboardHeader = { fg = c.keyword },
  SnacksDashboardKey = { fg = c.func_decl },
  SnacksDashboardIcon = { fg = c.number },
  SnacksDashboardDesc = { fg = c.fg },
  SnacksDashboardFooter = { fg = c.comment },
  BlinkCmpMenu = { link = "Pmenu" },
  BlinkCmpMenuBorder = { fg = c.popup_border, bg = c.lookup },
  BlinkCmpMenuSelection = { link = "PmenuSel" },
  BlinkCmpLabelMatch = { fg = c.match, bold = true },
  BlinkCmpLabelDeprecated = { fg = c.comment, strikethrough = true },
  BlinkCmpKind = { fg = c.comment },
  BlinkCmpDoc = { fg = c.panel_fg, bg = c.panel },
  BlinkCmpDocBorder = { fg = c.popup_border, bg = c.panel },
  BlinkCmpSignatureHelp = { fg = c.panel_fg, bg = c.panel },
  BlinkCmpSignatureHelpBorder = { fg = c.popup_border, bg = c.panel },
  BlinkCmpSignatureHelpActiveParameter = { fg = c.hint_cur_fg, bg = c.hint_cur_bg },
  WhichKey = { fg = c.func_decl },
  WhichKeyGroup = { fg = c.number },
  WhichKeyDesc = { fg = c.panel_fg },
  WhichKeySeparator = { fg = c.comment },
  WhichKeyNormal = { bg = c.panel },
  FlashLabel = { fg = c.bg, bg = c.keyword, bold = true },
  FlashMatch = { bg = c.search },
  FlashCurrent = { bg = c.search_cur },
  FlashBackdrop = { fg = c.comment },
  TreesitterContext = { bg = c.caret_row },
  TreesitterContextLineNumber = { fg = c.line_nr, bg = c.gutter },
  TreesitterContextBottom = { underline = true, sp = c.separator },
  TodoFgTODO = { fg = c.todo },
  TodoBgTODO = { fg = c.bg, bg = c.todo, bold = true },
  NoiceCmdlinePopupBorder = { fg = c.popup_border },
  NoiceCmdlinePopupTitle = { fg = c.panel_fg },
  NoiceCmdlineIcon = { fg = c.keyword },
  TroubleNormal = { fg = c.fg, bg = c.bg },
  TroubleNormalNC = { fg = c.fg, bg = c.bg },
  BufferLineFill = { bg = c.panel },
  BufferLineIndicatorSelected = { fg = c.tab_underline },
  MiniIconsAzure = { fg = c.number },
  MiniIconsBlue = { fg = c.number },
  MiniIconsCyan = { fg = c.class_ref },
  MiniIconsGreen = { fg = c.string },
  MiniIconsGrey = { fg = c.panel_fg },
  MiniIconsOrange = { fg = c.keyword },
  MiniIconsPurple = { fg = c.field },
  MiniIconsRed = { fg = c.error_text },
  MiniIconsYellow = { fg = c.func_decl },
}

for group, spec in pairs(groups) do
  hl(group, spec)
end

-- 내장 터미널 색: IntelliJ Reworked(기본) 터미널 팔레트 (BLOCK_TERMINAL_*), kitty Darcula-JB 와 같음
-- Classic 터미널 팔레트(CONSOLE_*_OUTPUT):
--   #000000 #F0524F #5C962C #A68A0D #3993D4 #A771BF #00A3A3 #808080
--   #595959 #FF4050 #4FC414 #E5BF00 #1FB0FF #ED7EED #00E5E5 #FFFFFF
-- 8번만 예외: 원래 #4E5157 대신 IntelliJ 가 최소 대비 4.5 보정으로 실제 그리는 #989A9E
local term = {
  "#000000", "#F27481", "#6BCC62", "#E0CE70", "#5594FA", "#C092FA", "#47CCBD", "#CED0D6",
  "#989A9E", "#FF6B7A", "#67FF59", "#FFEC1A", "#3399FF", "#D970FF", "#40FFE9", "#FFFFFF",
}
for i, color in ipairs(term) do
  vim.g["terminal_color_" .. (i - 1)] = color
end
