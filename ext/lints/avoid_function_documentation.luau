-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const query = require(`@std/syntax/query`)
const syntax = require(`@std/syntax`)
const trivia = require(`@std/syntax/utils/trivia`)
const utils = require(`@std/syntax/utils`)

const name = `function_documentation`
const message =
	`Use \`--[=[...]=]\` for function documentation; plain \`--\` is allowed, but \`---\` and \`--[[...]]\` are not.`

type FunctionStatement =
	syntax.CstStatFunction
	| syntax.CstStatLocalFunction
	| syntax.CstStatTypeFunction
type DocumentationComment =
	syntax.SingleLineComment
	| syntax.MultiLineComment

--[=[
	ai generated implementation
]=]
const function is_function_statement(
	node: syntax.CstNode
): FunctionStatement?
	const function_statement = utils.isStatFunction(node)
	if function_statement ~= nil then
		return function_statement
	end

	const local_function_statement = utils.isStatLocalFunction(node)
	if local_function_statement ~= nil then
		return local_function_statement
	end

	return utils.isStatTypeFunction(node)
end

--[=[
	ai generated implementation
]=]
const function documentation_comment(
	comment: syntax.Trivia
): DocumentationComment?
	if
		comment.tag == `comment`
		and string.sub(comment.text, 1, 3) == `---`
	then
		return comment
	elseif comment.tag == `blockcomment` then
		return comment
	end

	return nil
end

--[=[
	ai generated implementation
]=]
const function attached_documentation(
	node: syntax.CstNode
): { DocumentationComment }
	const comments: { DocumentationComment } = {}
	local next_line = node.location.beginLine

	for _, comment in trivia.leftmostTrivia(node) do
		const documentation = documentation_comment(comment)
		if documentation ~= nil then
			table.insert(comments, documentation)
		end
	end

	const attached: { DocumentationComment } = {}
	for index = #comments, 1, -1 do
		const comment = comments[index]
		if comment.location.endLine + 1 ~= next_line then
			break
		end

		table.insert(attached, 1, comment)
		next_line = comment.location.beginLine
	end

	return attached
end

--[=[
	ai generated implementation
]=]
const function is_invalid_function_comment(
	comment: DocumentationComment
): boolean
	return comment.tag == `comment`
		or string.sub(comment.text, 1, 4) == `--[[`
end

--[=[
	ai generated implementation
]=]
const function documentation_fix(
	comment: DocumentationComment
): string
	local body: string
	if comment.tag == `comment` then
		body = string.sub(comment.text, 4)
		const separator = string.sub(body, 1, 1)
		if separator == ` ` or separator == `\t` then
			body = string.sub(body, 2)
		end
	else
		body = string.sub(comment.text, 5, -3)
	end

	local equals = 1

	while
		string.find(
			body,
			`]` .. string.rep(`=`, equals) .. `]`,
			1,
			true
		) ~= nil
	do
		equals += 1
	end

	const separator = string.rep(`=`, equals)
	return `--[`
		.. separator
		.. `[`
		.. body
		.. `]`
		.. separator
		.. `]`
end

--[=[
	ai generated implementation
]=]
const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	return query.findAllFromRoot(cst, is_function_statement):flatMap(
		--[=[
				ai generated implementation
			]=]
		function(
			function_statement: FunctionStatement
		): { lint_types.LintViolation }
			const violations: { lint_types.LintViolation } = {}

			for _, comment in
				attached_documentation(function_statement)
			do
				if is_invalid_function_comment(comment) then
					const violation: lint_types.LintViolation = {
						lintname = name,
						location = comment.location,
						message = message,
						severity = `warning`,
						sourcepath = sourcepath,
						suggestedfix = {
							location = comment.location,
							fix = documentation_fix(comment),
						},
					}
					table.insert(violations, violation)
				end
			end

			return violations
		end
	).nodes
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
