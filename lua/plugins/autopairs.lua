vim.pack.add({
   "https://github.com/windwp/nvim-autopairs"
})

local autopairs = require("nvim-autopairs")
local Rule = require("nvim-autopairs.rule")
local cond = require("nvim-autopairs.conds")
local ts_conds = require("nvim-autopairs.ts-conds")

autopairs.setup({
   check_ts = true,
   ts_config = {
      rust = {
         "string_content", -- "..." and r#"..."# bodies
         "string_literal",
         "raw_string_literal",
         "char_literal", -- 'x', b'x'
         "line_comment", -- //
         "block_comment", -- /* */
      },
      lua = {
         "string", -- "...", '...', [[...]]
         "string_content",
         "comment", -- -- and --[[...]]
         "comment_content",
      },
   },
})

local no_pair_nodes = {
   "string_content",
   "string_literal",
   "raw_string_literal",
   "char_literal",
   "line_comment",
   "block_comment",
   "string",
   "comment",
   "comment_content",
}
for _, pair in ipairs({ "'", '"', "(", "[", "{", "`" }) do
   for _, rule in ipairs(autopairs.get_rules(pair)) do
      rule:with_pair(ts_conds.is_not_ts_node(no_pair_nodes), 1)
   end
end

local function endwise_rule(pattern, filetype)
   return Rule(pattern, "end", filetype)
      :use_regex(true)
      :end_wise(cond.is_end_line())
      :with_cr(ts_conds.is_not_ts_node(no_pair_nodes))
end

autopairs.add_rules({
   endwise_rule("%f[%w_]then$", "lua"),
   endwise_rule("%f[%w_]function.*%(.*%)$", "lua"),
   endwise_rule("%f[%w_]do$", "lua"),
})

autopairs.add_rule(
   Rule("<", ">", "rust")
      :with_pair(ts_conds.is_not_ts_node({
         "string_content",
         "string_literal",
         "raw_string_literal",
         "char_literal",
         "line_comment",
         "block_comment",
      }), 1)
      :with_pair(cond.before_regex("[%w>:]"))
      :with_pair(cond.not_after_regex("[%w]"))
      :with_move(cond.move_right())
)
