-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const query = require(`@std/syntax/query`)
const syntax = require(`@std/syntax`)
const utils = require(`@std/syntax/utils`)

const name = `no_trivial_assertions`
const message = `Replace this assertion; it always succeeds.`
const severity: lint_types.severity = `warning`

type Constant =
	{ read kind: "nil" }
	| { read kind: "boolean", read value: boolean }
	| { read kind: "number", read value: number }
	| { read kind: "string", read value: string }

type Assertion = {
	read actual: syntax.CstExpr,
	read expected: syntax.CstExpr?,
	read instances: syntax.CstExpr?,
	read negated: boolean,
	read tag: "equality" | "string_contains" | "truthiness",
}

type ConstantInitializers = { [syntax.CstLocal]: syntax.CstExpr }

type ExpressionPair = {
	read left: syntax.CstExpr,
	read right: syntax.CstExpr,
}

type StaticTableEntries = { [string]: syntax.CstExpr }

--[=[
	ai generated implementation
]=]
const function unwrapped_expression(
	expression: syntax.CstExpr
): syntax.CstExpr
	local current = expression
	while current.tag == `group` or current.tag == `cast` do
		if current.tag == `group` then
			current = current.expression
		else
			current = current.operand
		end
	end
	return current
end

--[=[
	ai generated implementation
]=]
const function expression_identifier(
	expression: syntax.CstExpr
): string?
	const current = unwrapped_expression(expression)
	const local_expression = utils.isExprLocal(current)
	if local_expression ~= nil then
		return local_expression.token.text
	end

	const global_expression = utils.isExprGlobal(current)
	if global_expression ~= nil then
		return global_expression.name.text
	end

	return nil
end

--[=[
	ai generated implementation
]=]
const function assertion_from_call(
	call: syntax.CstExprCall
): Assertion?
	const member = utils.isExprIndexName(call.func)
	if member == nil or member.accessor.text ~= `.` then
		return nil
	end

	const method = member.index.text
	local receiver = member.expression
	local negated = false
	const negation = utils.isExprIndexName(receiver)
	if
		negation ~= nil
		and negation.accessor.text == `.`
		and negation.index.text == `never`
	then
		receiver = negation.expression
		negated = true
	end

	if expression_identifier(receiver) ~= `asserts` then
		return nil
	end

	const actual = call.arguments[1]
	if actual == nil then
		return nil
	end

	if method == `that` then
		return {
			actual = actual,
			expected = nil,
			instances = nil,
			negated = negated,
			tag = `truthiness`,
		}
	end

	if method == `strContains` or method == `strNotContains` then
		if negated and method ~= `strContains` then
			return nil
		end

		const expected = call.arguments[2]
		if expected == nil then
			return nil
		end

		return {
			actual = actual,
			expected = expected,
			instances = call.arguments[3],
			negated = negated or method == `strNotContains`,
			tag = `string_contains`,
		}
	end

	if negated and method ~= `eq` then
		return nil
	end

	if method ~= `eq` and method ~= `neq` then
		return nil
	end

	const expected = call.arguments[2]
	if expected == nil then
		return nil
	end

	return {
		actual = actual,
		expected = expected,
		instances = nil,
		negated = negated or method == `neq`,
		tag = `equality`,
	}
end

--[=[
	ai generated implementation
]=]
const function constant_leaf(expression: syntax.CstExpr): Constant?
	const nil_expression = utils.isExprConstantNil(expression)
	if nil_expression ~= nil then
		return { kind = `nil` }
	end

	const boolean_expression = utils.isExprConstantBool(expression)
	if boolean_expression ~= nil then
		return {
			kind = `boolean`,
			value = boolean_expression.value,
		}
	end

	const number_expression = utils.isExprConstantNumber(expression)
	if number_expression ~= nil then
		return {
			kind = `number`,
			value = number_expression.value,
		}
	end

	const integer_expression = utils.isExprConstantInteger(expression)
	if integer_expression ~= nil then
		return {
			kind = `number`,
			value = integer_expression.value,
		}
	end

	const string_expression = utils.isExprConstantString(expression)
	if string_expression ~= nil then
		return {
			kind = `string`,
			value = string_expression.value.text,
		}
	end

	return nil
end

--[=[
	ai generated implementation
]=]
const function is_truthy(constant: Constant): boolean
	return constant.kind ~= `nil`
		and not (
			constant.kind == `boolean` and constant.value == false
		)
end

--[=[
	ai generated implementation
]=]
const function apply_unary(
	constant: Constant,
	operator: string
): Constant?
	if operator == `not` then
		return {
			kind = `boolean`,
			value = not is_truthy(constant),
		}
	end

	if constant.kind ~= `number` then
		return nil
	end

	if operator == `-` then
		return {
			kind = `number`,
			value = -constant.value,
		}
	elseif operator == `+` then
		return constant
	end

	return nil
end

--[=[
	ai generated implementation
]=]
const function resolve_constant(
	expression: syntax.CstExpr,
	initializers: ConstantInitializers
): Constant?
	local current = expression
	const operators: { string } = {}
	const seen: { [syntax.CstExpr]: true? } = {}

	while not seen[current] do
		seen[current] = true

		if current.tag == `group` then
			current = current.expression
			continue
		elseif current.tag == `cast` then
			current = current.operand
			continue
		elseif current.tag == `unary` then
			table.insert(operators, current.operator.text)
			current = current.operand
			continue
		end

		const local_expression = utils.isExprLocal(current)
		if local_expression ~= nil then
			const initializer =
				initializers[local_expression[`local`]]
			if initializer == nil then
				return nil
			end
			current = initializer
			continue
		end

		local constant = constant_leaf(current)
		if constant == nil then
			return nil
		end

		for index = #operators, 1, -1 do
			const applied = apply_unary(constant, operators[index])
			if applied == nil then
				return nil
			end
			constant = applied
		end

		return constant
	end

	return nil
end

--[=[
	ai generated implementation
]=]
const function constants_equal(
	left: Constant,
	right: Constant
): boolean
	if left.kind ~= right.kind then
		return false
	elseif left.kind == `nil` and right.kind == `nil` then
		return true
	elseif left.kind == `boolean` and right.kind == `boolean` then
		return left.value == right.value
	elseif left.kind == `number` and right.kind == `number` then
		return left.value == right.value
	elseif left.kind == `string` and right.kind == `string` then
		return left.value == right.value
	end

	return false
end

--[=[
	ai generated implementation
]=]
const function string_table_key(value: string): string
	return `string:{#value}:{value}`
end

--[=[
	ai generated implementation
]=]
const function constant_table_key(constant: Constant): string?
	if constant.kind == `boolean` then
		return if constant.value
			then `boolean:true`
			else `boolean:false`
	elseif constant.kind == `number` then
		if constant.value ~= constant.value then
			return nil
		end
		const value = if constant.value == 0
			then 0
			else constant.value
		return `number:{string.format(`%.17g`, value)}`
	elseif constant.kind == `string` then
		return string_table_key(constant.value)
	end
	return nil
end

--[=[
	ai generated implementation
]=]
const function static_table_entries(
	table_expression: syntax.CstExprTable,
	initializers: ConstantInitializers
): StaticTableEntries?
	const entries: StaticTableEntries = {}
	local list_index = 0

	for _, item in table_expression.entries do
		local key: string?
		if item.kind == `list` then
			list_index += 1
			key = `number:{list_index}`
		elseif item.kind == `record` then
			key = string_table_key(item.key.text)
		else
			const constant_key =
				resolve_constant(item.key, initializers)
			if constant_key == nil then
				return nil
			end
			key = constant_table_key(constant_key)
		end

		if key == nil then
			return nil
		end

		const value = item.value
		const constant_value = resolve_constant(value, initializers)
		if constant_value ~= nil then
			if constant_value.kind == `nil` then
				entries[key] = nil
			else
				entries[key] = value
			end
		else
			const unwrapped = unwrapped_expression(value)
			if
				unwrapped.tag ~= `table`
				and unwrapped.tag ~= `function`
				and unwrapped.tag ~= `interpolatedstring`
			then
				return nil
			end
			entries[key] = value
		end
	end

	return entries
end

--[=[
	ai generated implementation
]=]
const function fresh_structural_equality(
	left: syntax.CstExpr,
	right: syntax.CstExpr,
	initializers: ConstantInitializers
): boolean?
	const left_root = unwrapped_expression(left)
	const right_root = unwrapped_expression(right)
	if
		left_root.tag ~= `table`
		and left_root.tag ~= `function`
		and right_root.tag ~= `table`
		and right_root.tag ~= `function`
	then
		return nil
	end

	local unknown = false
	const pending: { ExpressionPair } = {
		{
			left = left,
			right = right,
		},
	}

	while #pending > 0 do
		const pair = table.remove(pending)
		if pair == nil then
			continue
		end

		const left_expression = unwrapped_expression(pair.left)
		const right_expression = unwrapped_expression(pair.right)
		const left_constant =
			resolve_constant(left_expression, initializers)
		const right_constant =
			resolve_constant(right_expression, initializers)

		if left_constant ~= nil and right_constant ~= nil then
			if not constants_equal(left_constant, right_constant) then
				return false
			end
			continue
		elseif left_constant ~= nil or right_constant ~= nil then
			const other = if left_constant == nil
				then left_expression
				else right_expression
			if other.tag == `table` or other.tag == `function` then
				return false
			end
			unknown = true
			continue
		end

		if
			left_expression.tag == `function`
			or right_expression.tag == `function`
		then
			return false
		elseif
			left_expression.tag == `table`
			and right_expression.tag == `table`
		then
			const left_entries =
				static_table_entries(left_expression, initializers)
			const right_entries =
				static_table_entries(right_expression, initializers)
			if left_entries == nil or right_entries == nil then
				unknown = true
				continue
			end

			for key, left_value in left_entries do
				const right_value = right_entries[key]
				if right_value == nil then
					return false
				end
				table.insert(pending, {
					left = left_value,
					right = right_value,
				})
			end
			for key in right_entries do
				if left_entries[key] == nil then
					return false
				end
			end
		elseif
			left_expression.tag == `table`
			or right_expression.tag == `table`
		then
			const other = if left_expression.tag == `table`
				then right_expression
				else left_expression
			if other.tag == `interpolatedstring` then
				return false
			end
			unknown = true
		else
			unknown = true
		end
	end

	return if unknown then nil else true
end

--[=[
	ai generated implementation
]=]
const function occurrence_count(
	haystack: string,
	needle: string
): number?
	if needle == `` then
		return nil
	end

	local count = 0
	local cursor = 1
	while true do
		const found_start, found_end =
			string.find(haystack, needle, cursor, true)
		if found_start == nil or found_end == nil then
			break
		end
		count += 1
		cursor = found_end + 1
	end
	return count
end

--[=[
	ai generated implementation
]=]
const function string_assertion_always_succeeds(
	assertion: Assertion,
	initializers: ConstantInitializers
): boolean
	const expected_expression = assertion.expected
	if expected_expression == nil then
		return false
	end

	const haystack = resolve_constant(assertion.actual, initializers)
	const needle = resolve_constant(expected_expression, initializers)
	if
		haystack == nil
		or haystack.kind ~= `string`
		or needle == nil
		or needle.kind ~= `string`
	then
		return false
	end

	local holds: boolean
	const instances_expression = assertion.instances
	if instances_expression == nil then
		holds = string.find(haystack.value, needle.value, 1, true)
			~= nil
	else
		const instances =
			resolve_constant(instances_expression, initializers)
		if
			instances == nil
			or instances.kind ~= `number`
			or instances.value <= 0
		then
			return false
		end

		const count = occurrence_count(haystack.value, needle.value)
		if count == nil then
			return false
		end
		holds = count == instances.value
	end

	return holds ~= assertion.negated
end

--[=[
	ai generated implementation
]=]
const function directly_truthy(expression: syntax.CstExpr): boolean
	const current = unwrapped_expression(expression)
	return current.tag == `table`
		or current.tag == `function`
		or current.tag == `interpolatedstring`
		or (current.tag == `unary` and current.operator.text == `#`)
end

--[=[
	ai generated implementation
]=]
const function constant_initializers(
	cst: syntax.CstStatBlock
): ConstantInitializers
	const initializers: ConstantInitializers = {}

	for _, statement in
		query.findAllFromRoot(cst, utils.isStatConst).nodes
	do
		for index, variable in statement.variables do
			const initializer = statement.values[index]
			if initializer ~= nil then
				initializers[variable] = initializer
			end
		end
	end

	return initializers
end

--[=[
	ai generated implementation
]=]
const function assertion_always_succeeds(
	assertion: Assertion,
	initializers: ConstantInitializers
): boolean
	if assertion.tag == `string_contains` then
		return string_assertion_always_succeeds(
			assertion,
			initializers
		)
	end

	const actual = resolve_constant(assertion.actual, initializers)
	if assertion.tag == `truthiness` then
		if actual ~= nil then
			return is_truthy(actual) ~= assertion.negated
		elseif directly_truthy(assertion.actual) then
			return not assertion.negated
		end
		return false
	end

	const expected_expression = assertion.expected
	if expected_expression == nil then
		return false
	end

	const structural = fresh_structural_equality(
		assertion.actual,
		expected_expression,
		initializers
	)
	if structural ~= nil then
		return structural ~= assertion.negated
	elseif actual == nil then
		return false
	end

	const expected =
		resolve_constant(expected_expression, initializers)
	if expected == nil then
		return false
	end

	return constants_equal(actual, expected) ~= assertion.negated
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
	const initializers = constant_initializers(cst)

	for _, call in query.findAllFromRoot(cst, utils.isExprCall).nodes do
		const assertion = assertion_from_call(call)
		if
			assertion == nil
			or not assertion_always_succeeds(assertion, initializers)
		then
			continue
		end

		table.insert(violations, {
			lintname = name,
			location = assertion.actual.location,
			message = message,
			severity = severity,
			sourcepath = sourcepath,
		})
	end

	return violations
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
