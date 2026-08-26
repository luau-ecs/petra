-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const query = require(`@std/syntax/query`)
const syntax = require(`@std/syntax`)
const trivia = require(`@std/syntax/utils/trivia`)
const utils = require(`@std/syntax/utils`)

const name = `require_control_flow_after_raise`
const message =
	`A raise must stop the current path with 'continue', 'return', or 'break'. Add '--no-effect' directly above an intentional fallthrough.`
const severity: lint_types.severity = `warning`

type BlockOwner =
	{ read kind: "function" }
	| { read kind: "loop" }
	| { read kind: "statement", read statement: syntax.CstStat }

type StatementPosition = {
	read block: syntax.CstStatBlock,
	read index: number,
}

--[=[
	ai generated implementation
]=]
const function contains_raise_member(
	expression: syntax.CstExpr
): boolean
	local cursor = expression
	while true do
		if cursor.tag == `group` then
			cursor = cursor.expression
		elseif cursor.tag == `cast` then
			cursor = cursor.operand
		elseif cursor.tag == `instantiate` then
			cursor = cursor.expr
		elseif cursor.tag == `indexname` then
			if cursor.index.text == `raise` then
				return true
			end
			cursor = cursor.expression
		elseif cursor.tag == `index` then
			if
				cursor.index.tag == `string`
				and cursor.index.value.text == `raise`
			then
				return true
			end
			cursor = cursor.expression
		elseif cursor.tag == `local` then
			return cursor.token.text == `raise`
		elseif cursor.tag == `global` then
			return cursor.name.text == `raise`
		else
			return false
		end
	end
end

--[=[
	ai generated implementation
]=]
const function raise_call(
	statement: syntax.CstStat
): syntax.CstExprCall?
	const expression_statement = utils.isStatExpr(statement)
	if expression_statement == nil then
		return nil
	end

	local expression = expression_statement.expression
	while expression.tag == `group` or expression.tag == `cast` do
		expression = if expression.tag == `group`
			then expression.expression
			else expression.operand
	end

	const call = utils.isExprCall(expression)
	if call == nil or not contains_raise_member(call.func) then
		return nil
	end

	return call
end

--[=[
	ai generated implementation
]=]
const function is_suppressed(statement: syntax.CstStat): boolean
	for _, item in trivia.leftmostTrivia(statement) do
		if
			item.tag == `comment`
			and item.location.endLine + 1 == statement.location.beginLine
			and string.match(item.text, `^%-%-no%-effect%s*$`)
				~= nil
		then
			return true
		end
	end

	return false
end

--[=[
	ai generated implementation
]=]
const function stops_path(statement: syntax.CstStat): boolean
	return utils.isStatContinue(statement) ~= nil
		or utils.isStatReturn(statement) ~= nil
		or utils.isStatBreak(statement) ~= nil
end

--[=[
	ai generated implementation
]=]
const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	const violations: { lint_types.LintViolation } = {}
	const owners: { [syntax.CstStatBlock]: BlockOwner } = {
		[cst] = { kind = `function` },
	}
	const positions: { [syntax.CstStat]: StatementPosition } = {}

	for _, block in
		query.findAllFromRoot(cst, utils.isStatBlock).nodes
	do
		for index, statement in block.statements do
			positions[statement] = { block = block, index = index }
		end
	end

	for _, expression in
		query.findAllFromRoot(cst, utils.isExprFunction).nodes
	do
		owners[expression.body] = { kind = `function` }
	end

	for _, statement in
		query.findAllFromRoot(cst, utils.isStatIf).nodes
	do
		owners[statement.thenBlock] = {
			kind = `statement`,
			statement = statement,
		}
		for _, elseif_clause in statement.elseifs do
			owners[elseif_clause.thenBlock] = {
				kind = `statement`,
				statement = statement,
			}
		end
		if statement.elseBlock ~= nil then
			owners[statement.elseBlock] = {
				kind = `statement`,
				statement = statement,
			}
		end
	end

	for _, statement in
		query.findAllFromRoot(cst, utils.isStatDo).nodes
	do
		owners[statement.body] = {
			kind = `statement`,
			statement = statement,
		}
	end

	for _, statement in
		query.findAllFromRoot(cst, utils.isStatWhile).nodes
	do
		owners[statement.body] = { kind = `loop` }
	end
	for _, statement in
		query.findAllFromRoot(cst, utils.isStatRepeat).nodes
	do
		owners[statement.body] = { kind = `loop` }
	end
	for _, statement in
		query.findAllFromRoot(cst, utils.isStatFor).nodes
	do
		owners[statement.body] = { kind = `loop` }
	end
	for _, statement in
		query.findAllFromRoot(cst, utils.isStatForIn).nodes
	do
		owners[statement.body] = { kind = `loop` }
	end

	--[=[
		ai generated implementation
	]=]
	const function following_statement(
		statement: syntax.CstStat
	): syntax.CstStat?
		local current = statement
		while true do
			const position = positions[current]
			if position == nil then
				return nil
			end

			const following =
				position.block.statements[position.index + 1]
			if following ~= nil then
				return following
			end

			const owner = owners[position.block]
			if owner == nil or owner.kind ~= `statement` then
				return nil
			end
			current = owner.statement
		end
	end

	for statement in positions do
		const call = raise_call(statement)
		if call == nil or is_suppressed(statement) then
			continue
		end

		const following = following_statement(statement)
		if following == nil or stops_path(following) then
			continue
		end

		table.insert(violations, {
			lintname = name,
			location = call.location,
			message = message,
			severity = severity,
			sourcepath = sourcepath,
		})
	end

	table.sort(
		violations,
		function(
			left: lint_types.LintViolation,
			right: lint_types.LintViolation
		): boolean
			return left.location < right.location
		end
	)

	return violations
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
