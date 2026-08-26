-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const syntax = require(`@std/syntax`)
const syntax_types = require(`@std/syntax/types`)
const utils = require(`@std/syntax/utils`)
const visitor = require(`@std/syntax/visitor`)

const name = `unused_variables`
const severity: lint_types.severity = `warning`
const unnecessary_tag: lint_types.tag = `unnecessary`

type ArgumentSet = { [number]: true? }
type WriteOnlyApis = { [string]: ArgumentSet? }
type ScopedBinding = {
	binding: syntax.CstLocal,
	name: string,
}

--[=[
	ai generated implementation
]=]
const function write_only_apis(
	options: { [string]: unknown }
): WriteOnlyApis
	const apis: WriteOnlyApis = {
		[`table.insert`] = { [1] = true },
		[`table.clear`] = { [1] = true },
		[`table.sort`] = { [1] = true },
	}

	for api, raw_indices in options do
		const error_message =
			`Expected options for API '{api}' to be an array of positive argument indices.`
		if type(raw_indices) ~= `table` then
			(error)(error_message)
		end

		const first_dot = string.find(api, `.`, 1, true)
		if
			api == ``
			or (
				first_dot ~= nil
				and (
					first_dot == 1
					or first_dot == #api
					or string.find(api, `.`, first_dot + 1, true)
						~= nil
				)
			)
		then
			(error)(
				`Invalid API '{api}' in options. Only APIs up to two non-empty levels are supported.`
			)
		end

		const indices: ArgumentSet = {}
		for option_index, argument_index in raw_indices do
			if
				type(option_index) ~= `number`
				or option_index <= 0
				or math.floor(option_index) ~= option_index
				or type(argument_index) ~= `number`
				or argument_index <= 0
				or math.floor(argument_index) ~= argument_index
			then
				(error)(error_message)
			end
			indices[argument_index] = true
		end
		apis[api] = indices
	end

	return apis
end

--[=[
	ai generated implementation
]=]
const function call_path(expression: syntax.CstExpr): string?
	if expression.tag == `global` then
		return expression.name.text
	elseif
		expression.tag == `indexname`
		and expression.expression.tag == `global`
	then
		return `{expression.expression.name.text}.{expression.index.text}`
	elseif
		expression.tag == `index`
		and expression.expression.tag == `global`
		and expression.index.tag == `string`
	then
		return `{expression.expression.name.text}.{expression.index.value.text}`
	end
	return nil
end

--[=[
	ai generated implementation
]=]
const function is_fresh_table(expression: syntax.CstExpr): boolean
	local cursor = expression
	while cursor.tag == `group` or cursor.tag == `cast` do
		cursor = if cursor.tag == `group`
			then cursor.expression
			else cursor.operand
	end
	return cursor.tag == `table`
end

--[=[
	ai generated implementation
]=]
const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	context: lint_types.RuleContext
): { lint_types.LintViolation }
	const configured_apis = write_only_apis(context.options)
	const declarations: { syntax.CstLocal } = {}
	const declared: { [syntax.CstLocal]: true? } = {}
	const used: { [syntax.CstLocal]: true? } = {}
	const ignored: { [syntax.CstLocal]: true? } = {}
	const required_modules: { [syntax.CstLocal]: true? } = {}
	const fresh_tables: { [syntax.CstLocal]: true? } = {}
	local value_is_discarded = false

	-- Type prefixes are tokens rather than CstLocal references. This is the
	-- only feature here that still needs lexical name tracking.
	const visible: { [string]: syntax.CstLocal? } = {}
	const scope_bindings: { { ScopedBinding } } = {}
	const walker = visitor.create()

	--[=[
		ai generated implementation
	]=]
	const function push_scope(): ()
		const bindings: { ScopedBinding } = {}
		table.insert(scope_bindings, bindings)
	end

	--[=[
		ai generated implementation
	]=]
	const function bind(
		binding: syntax.CstLocal,
		name_override: string?
	): ()
		const binding_name = name_override or binding.name.text
		visible[binding_name] = binding
		const scope = (assert)(scope_bindings[#scope_bindings])
		scope[#scope + 1] = {
			binding = binding,
			name = binding_name,
		}
	end

	--[=[
		ai generated implementation
	]=]
	const function pop_scope(): ()
		const bindings = (assert)(table.remove(scope_bindings))
		for index = #bindings, 1, -1 do
			const scoped = bindings[index]
			visible[scoped.name] = scoped.binding.shadows
		end
	end

	--[=[
		ai generated implementation
	]=]
	const function declare(binding: syntax.CstLocal): ()
		if declared[binding] ~= true then
			declared[binding] = true
			table.insert(declarations, binding)
		end
		bind(binding)
	end

	--[=[
		ai generated implementation
	]=]
	const function mark_used(binding: syntax.CstLocal): ()
		used[binding] = true
	end

	--[=[
		ai generated implementation
	]=]
	const function visit_declaration(
		variables: syntax.CstPunctuated<
			syntax.CstLocal
		>,
		values: syntax.CstPunctuated<
			syntax.CstExpr
		>
	): ()
		for index, binding in variables do
			if binding.annotation ~= nil then
				visitor.visitType(binding.annotation, walker)
			end
			const value = values[index]
			if value ~= nil then
				fresh_tables[binding] = if is_fresh_table(value)
					then true
					else nil
				if utils.isRequireCall(value) then
					required_modules[binding] = true
				else
					ignored[binding] = true
				end
				visitor.visitExpression(value, walker)
				ignored[binding] = nil
			end
		end
		for index = #variables + 1, #values do
			visitor.visitExpression(values[index], walker)
		end
		for _, binding in variables do
			declare(binding)
		end
	end

	--[=[
		ai generated implementation
	]=]
	const function visit_write_target(
		target: syntax.CstExpr,
		depth: number
	): ()
		local cursor = target
		local cursor_depth = depth
		while true do
			if cursor.tag == `local` then
				if
					cursor_depth > 0
					and (
						cursor_depth > 1
						or fresh_tables[cursor[`local`]] ~= true
					)
				then
					mark_used(cursor[`local`])
				end
				return
			elseif cursor.tag == `indexname` then
				cursor = cursor.expression
				cursor_depth += 1
			elseif cursor.tag == `index` then
				visitor.visitExpression(cursor.index, walker)
				cursor = cursor.expression
				cursor_depth += 1
			else
				return
			end
		end
	end

	--[=[
		ai generated implementation
	]=]
	const function stored_closure_binding(
		target: syntax.CstExpr,
		value: syntax.CstExpr
	): syntax.CstLocal?
		local closure = value
		while closure.tag == `group` or closure.tag == `cast` do
			closure = if closure.tag == `group`
				then closure.expression
				else closure.operand
		end
		if closure.tag ~= `function` then
			return nil
		end

		if target.tag ~= `indexname` and target.tag ~= `index` then
			return nil
		end
		const receiver = target.expression
		if receiver.tag ~= `local` then
			return nil
		end

		const binding = receiver[`local`]
		return if fresh_tables[binding] == true then binding else nil
	end

	--[=[
		ai generated implementation
	]=]
	const function visit_assigned_value(
		target: syntax.CstExpr,
		value: syntax.CstExpr
	): ()
		const binding = stored_closure_binding(target, value)
		const was_ignored = if binding == nil
			then nil
			else ignored[binding]
		if binding ~= nil then
			ignored[binding] = true
		end
		visitor.visitExpression(value, walker)
		if binding ~= nil then
			ignored[binding] = was_ignored
		end
	end

	--[=[
		ai generated implementation
	]=]
	walker.visitStatBlock = function(
		_block: syntax.CstStatBlock
	): boolean
		push_scope()
		return true
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatBlockEnd = function(
		_block: syntax.CstStatBlock
	): ()
		pop_scope()
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatLocalDeclaration = function(
		statement: syntax.CstStatLocal
	): boolean
		visit_declaration(statement.variables, statement.values)
		return false
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatConstDeclaration = function(
		statement: syntax_types.CstStatConst
	): boolean
		visit_declaration(statement.variables, statement.values)
		return false
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatFor = function(
		statement: syntax.CstStatFor
	): boolean
		push_scope()
		declare(statement.variable)
		return true
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatForEnd = function(
		_statement: syntax.CstStatFor
	): ()
		pop_scope()
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatForIn = function(
		statement: syntax.CstStatForIn
	): boolean
		push_scope()
		for _, binding in statement.variables do
			declare(binding)
		end
		return true
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatForInEnd = function(
		_statement: syntax.CstStatForIn
	): ()
		pop_scope()
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatAssign = function(
		statement: syntax.CstStatAssign
	): boolean
		const paired_count =
			math.min(#statement.variables, #statement.values)
		local call_found = false
		for index = 1, paired_count do
			const target = statement.variables[index]
			const value = statement.values[index]
			if target.tag == `local` and not call_found then
				ignored[target[`local`]] = true
				visitor.visitExpression(value, walker)
				ignored[target[`local`]] = nil
			else
				visit_write_target(target, 0)
				visit_assigned_value(target, value)
			end
			if target.tag == `local` then
				fresh_tables[target[`local`]] = if is_fresh_table(
						value
					)
					then true
					else nil
			end
			call_found = call_found or value.tag == `call`
		end
		for index = paired_count + 1, #statement.variables do
			const target = statement.variables[index]
			visit_write_target(target, 0)
			if target.tag == `local` then
				fresh_tables[target[`local`]] = nil
			end
		end
		for index = paired_count + 1, #statement.values do
			visitor.visitExpression(statement.values[index], walker)
		end
		return false
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatCompoundAssign = function(
		statement: syntax.CstStatCompoundAssign
	): boolean
		if statement.variable.tag == `local` then
			ignored[statement.variable[`local`]] = true
		else
			visit_write_target(statement.variable, 0)
		end
		visitor.visitExpression(statement.value, walker)
		if statement.variable.tag == `local` then
			ignored[statement.variable[`local`]] = nil
		end
		return false
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatFunction = function(
		statement: syntax.CstStatFunction
	): boolean
		if statement.name.tag == `local` then
			ignored[statement.name[`local`]] = true
		else
			visit_write_target(statement.name, 0)
		end
		if statement.name.tag == `local` then
			visitor.visitExpression(statement.func, walker)
		else
			visit_assigned_value(statement.name, statement.func)
		end
		if statement.name.tag == `local` then
			ignored[statement.name[`local`]] = nil
		end
		return false
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatLocalFunction = function(
		statement: syntax.CstStatLocalFunction
	): boolean
		bind(statement.name)
		ignored[statement.name] = true
		visitor.visitExpression(statement.func, walker)
		ignored[statement.name] = nil
		return false
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatRepeat = function(
		statement: syntax.CstStatRepeat
	): boolean
		push_scope()
		for _, body_statement in statement.body.statements do
			visitor.visitStatement(body_statement, walker)
		end
		visitor.visitExpression(statement.condition, walker)
		pop_scope()
		return false
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitStatExpr = function(
		statement: syntax.CstStatExpr
	): boolean
		value_is_discarded = true
		visitor.visitExpression(statement.expression, walker)
		value_is_discarded = false
		return false
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitExprLocal = function(
		expression: syntax.CstExprLocal
	): boolean
		const binding = expression[`local`]
		if ignored[binding] ~= true then
			mark_used(binding)
		end
		return false
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitExprFunction = function(
		expression: syntax.CstExprFunction
	): boolean
		push_scope()
		if expression.self ~= nil then
			bind(expression.self, `self`)
		end
		for _, parameter in expression.parameters do
			bind(parameter)
		end
		return true
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitExprFunctionEnd = function(
		_expression: syntax.CstExprFunction
	): ()
		pop_scope()
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitTypeReference = function(
		type_reference: syntax.CstTypeReference
	): boolean
		const prefix = type_reference.prefix
		if prefix ~= nil then
			const binding = visible[prefix.text]
			if
				binding ~= nil
				and required_modules[binding] == true
			then
				mark_used(binding)
			end
		end
		return true
	end
	--[=[
		ai generated implementation
	]=]
	walker.visitExprCall = function(call: syntax.CstExprCall): boolean
		const api = call_path(call.func)
		local write_only_arguments = if api == nil
			then nil
			else configured_apis[api]
		if api == `table.freeze` and not value_is_discarded then
			write_only_arguments = nil
		end

		const call_result_is_discarded = value_is_discarded
		value_is_discarded = false
		visitor.visitExpression(call.func, walker)
		for index, argument in call.arguments do
			if
				write_only_arguments ~= nil
				and write_only_arguments[index] == true
				and argument.tag == `local`
			then
				continue
			end
			visitor.visitExpression(argument, walker)
		end
		value_is_discarded = call_result_is_discarded
		return false
	end

	visitor.visitBlock(cst, walker)

	const violations: { lint_types.LintViolation } = {}
	for _, binding in declarations do
		if
			used[binding] == true
			or string.sub(binding.name.text, 1, 1) == `_`
		then
			continue
		end
		table.insert(violations, {
			lintname = name,
			location = binding.name.location,
			message = `Variable '{binding.name.text}' is never used; prefix with '_' to silence.`,
			severity = severity,
			sourcepath = sourcepath,
			tags = { unnecessary_tag },
			suggestedfix = { fix = `_{binding.name.text}` },
		})
	end
	return violations
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
