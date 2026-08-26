-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const syntax = require(`@std/syntax`)
const syntax_types = require(`@std/syntax/types`)
const visitor = require(`@std/syntax/visitor`)

const name = `no_constant_non_table_return`
const message =
	`Avoid returning a constant non-table value from a module.`
const severity: lint_types.severity = `warning`

type ConstInitializers = { [syntax.CstLocal]: syntax.CstExpr }

--[=[
	ai generated implementation
]=]
const function skip_function_bodies(walker: visitor.Visitor): ()
	walker.visitStatFunction = function(
		_statement: syntax.CstStatFunction
	): boolean
		return false
	end
	walker.visitStatLocalFunction = function(
		_statement: syntax.CstStatLocalFunction
	): boolean
		return false
	end
	walker.visitStatTypeFunction = function(
		_statement: syntax.CstStatTypeFunction
	): boolean
		return false
	end
	walker.visitExprFunction = function(
		_expression: syntax.CstExprFunction
	): boolean
		return false
	end
end

--[=[
	ai generated implementation
]=]
const function collect_const_initializers(
	cst: syntax.CstStatBlock
): ConstInitializers
	const initializers: ConstInitializers = {}
	const walker = visitor.create()
	skip_function_bodies(walker)

	walker.visitStatConstDeclaration = function(
		statement: syntax_types.CstStatConst
	): boolean
		for index, binding in statement.variables do
			const value = statement.values[index]
			if value ~= nil then
				initializers[binding] = value
			end
		end
		return true
	end

	visitor.visitBlock(cst, walker)
	return initializers
end

--[=[
	ai generated implementation
]=]
const function is_constant_non_table(
	expression: syntax.CstExpr,
	initializers: ConstInitializers
): boolean
	local current = expression
	const seen: { [syntax.CstExpr]: true? } = {}

	while seen[current] ~= true do
		seen[current] = true

		if current.tag == `group` then
			current = current.expression
		elseif current.tag == `cast` then
			current = current.operand
		elseif current.tag == `local` then
			const initializer = initializers[current[`local`]]
			if initializer == nil then
				return false
			end
			current = initializer
		else
			return current.tag == `nil`
				or current.tag == `boolean`
				or current.tag == `number`
				or current.tag == `integer`
				or current.tag == `string`
				or current.tag == `function`
		end
	end

	return false
end

--[=[
	ai generated implementation
]=]
const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	const initializers = collect_const_initializers(cst)
	const violations: { lint_types.LintViolation } = {}
	const walker = visitor.create()
	skip_function_bodies(walker)

	walker.visitStatReturn = function(
		statement: syntax.CstStatReturn
	): boolean
		const expression = statement.expressions[1]
		if
			expression == nil
			or is_constant_non_table(expression, initializers)
		then
			table.insert(violations, {
				lintname = name,
				location = if expression == nil
					then statement.returnKeyword.location
					else expression.location,
				message = message,
				severity = severity,
				sourcepath = sourcepath,
			})
		end
		return false
	end

	visitor.visitBlock(cst, walker)
	return violations
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
