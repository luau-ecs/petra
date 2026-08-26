-- ai generated code

const check = require(`@ext/utils/check`)
const lint_types = require(`@lint`)
const path = require(`@std/path`)
const printer = require(`@std/syntax/printer`)
const query = require(`@std/syntax/query`)
const syntax = require(`@std/syntax`)
const utils = require(`@std/syntax/utils`)

const name = `avoid_string_metatable`

type StringMethod = {
	may_return_multiple_values: boolean,
}

-- `char` is intentionally absent: unlike these functions, its first argument
-- is not a string, so colon-call syntax does not represent a string receiver.
const string_methods: { [string]: StringMethod } = {
	byte = { may_return_multiple_values = true },
	find = { may_return_multiple_values = true },
	format = { may_return_multiple_values = false },
	gmatch = { may_return_multiple_values = false },
	gsub = { may_return_multiple_values = true },
	len = { may_return_multiple_values = false },
	lower = { may_return_multiple_values = false },
	match = { may_return_multiple_values = true },
	pack = { may_return_multiple_values = false },
	packsize = { may_return_multiple_values = false },
	rep = { may_return_multiple_values = false },
	reverse = { may_return_multiple_values = false },
	split = { may_return_multiple_values = false },
	sub = { may_return_multiple_values = false },
	unpack = { may_return_multiple_values = true },
	upper = { may_return_multiple_values = false },
}

type SourceText = {
	text: string,
	line_offsets: { number },
}

type MethodCall = {
	call: syntax.CstExprCall,
	method: syntax.CstExprIndexName,
}

type Candidate = MethodCall & {
	checker_name: string,
	string_marker: string,
	is_string: boolean,
	suggested_fix: string?,
}

type TextReplacement = {
	begin_offset: number,
	end_offset: number,
	text: string,
}

--[=[
	ai generated implementation
]=]
const function source_text(cst: syntax.CstStatBlock): SourceText
	const text = printer.printNode(cst)
	const line_offsets = { 0 }
	local search_from = 1

	while true do
		const newline = string.find(text, `\n`, search_from, true)
		if newline == nil then
			break
		end

		table.insert(line_offsets, newline)
		search_from = newline + 1
	end

	return {
		text = text,
		line_offsets = line_offsets,
	}
end

--[=[
	ai generated implementation
]=]
const function position_offset(source: SourceText, line: number, column: number): number
	const line_offset = source.line_offsets[line]
	if not line_offset then
		return (error)(`source does not contain line {line}`)
	end
	return line_offset + column - 1
end

--[=[
	ai generated implementation
]=]
const function span_offsets(source: SourceText, span: syntax.Span): (number, number)
	return position_offset(source, span.beginLine, span.beginColumn),
		position_offset(source, span.endLine, span.endColumn)
end

--[=[
	ai generated implementation
]=]
const function slice_offsets(
	source: SourceText,
	begin_offset: number,
	end_offset: number
): string
	if begin_offset == end_offset then
		return ``
	end

	return string.sub(source.text, begin_offset + 1, end_offset)
end

--[=[
	ai generated implementation
]=]
const function strictly_contains(
	outer_begin: number,
	outer_end: number,
	inner_begin: number,
	inner_end: number
): boolean
	return outer_begin <= inner_begin
		and inner_end <= outer_end
		and (outer_begin < inner_begin or inner_end < outer_end)
end

--[=[
	ai generated implementation
]=]
const function replacement_comes_before(
	left: TextReplacement,
	right: TextReplacement
): boolean
	if left.begin_offset == right.begin_offset then
		return left.end_offset > right.end_offset
	end

	return left.begin_offset < right.begin_offset
end

--[=[
	ai generated implementation
]=]
const function insert_replacement(
	replacements: { TextReplacement },
	replacement: TextReplacement
): ()
	local index = 1
	while
		index <= #replacements
		and not replacement_comes_before(replacement, replacements[index])
	do
		index += 1
	end

	table.insert(replacements, index, replacement)
end

--[=[
	ai generated implementation
]=]
const function maximal_replacements(
	replacements: { TextReplacement },
	begin_offset: number,
	end_offset: number
): { TextReplacement }
	const maximal: { TextReplacement } = {}
	local covered_until = begin_offset

	for _, replacement in replacements do
		if replacement.begin_offset >= end_offset then
			break
		end

		if
			begin_offset <= replacement.begin_offset
			and replacement.end_offset <= end_offset
			and covered_until <= replacement.begin_offset
		then
			table.insert(maximal, replacement)
			covered_until = replacement.end_offset
		end
	end

	return maximal
end

--[=[
	ai generated implementation
]=]
const function render_with_replacements(
	source: SourceText,
	begin_offset: number,
	end_offset: number,
	replacements: { TextReplacement }
): string
	local rendered = slice_offsets(source, begin_offset, end_offset)

	const maximal = maximal_replacements(replacements, begin_offset, end_offset)
	for index = #maximal, 1, -1 do
		const replacement = maximal[index]
		const relative_begin = replacement.begin_offset - begin_offset
		const relative_end = replacement.end_offset - begin_offset
		rendered = string.sub(rendered, 1, relative_begin)
			.. replacement.text
			.. string.sub(rendered, relative_end + 1)
	end

	return rendered
end

--[=[
	ai generated implementation
]=]
const function method_call(call: syntax.CstExprCall): MethodCall?
	if not call.self then
		return nil
	end

	const method = utils.isExprIndexName(call.func)
	if
		method == nil
		or method.accessor.text ~= `:`
		or string_methods[method.index.text] == nil
	then
		return nil
	end

	if (call.openParens == nil) ~= (call.closeParens == nil) then
		return nil
	end

	if call.openParens == nil and #call.arguments ~= 1 then
		return nil
	end

	return {
		call = call,
		method = method,
	}
end

--[=[
	ai generated implementation
]=]
const function unique_probe_prefix(source: string): string
	local prefix = `__lute_avoid_string_metatable_probe`
	while string.find(source, prefix, 1, true) ~= nil do
		prefix ..= `_`
	end

	return prefix
end

--[=[
	ai generated implementation
]=]
const function candidates(cst: syntax.CstStatBlock, source: SourceText): { Candidate }
	const result: { Candidate } = {}
	const prefix = unique_probe_prefix(source.text)

	for index, call in query.findAllFromRoot(cst, utils.isExprCall).nodes do
		const found = method_call(call)
		if found ~= nil then
			table.insert(result, {
				call = found.call,
				method = found.method,
				checker_name = `{prefix}_{index}`,
				string_marker = `{prefix}_string_{index}`,
				is_string = false,
				suggested_fix = nil,
			})
		end
	end

	return result
end

--[=[
	ai generated implementation
]=]
const function candidate_length(
	source: SourceText,
	candidate: Candidate,
	receiver: boolean
): number
	const span = if receiver
		then candidate.method.expression.location
		else candidate.call.location
	const begin_offset, end_offset = span_offsets(source, span)
	return end_offset - begin_offset
end

--[=[
	ai generated implementation
]=]
const function sorted_by_length(
	source: SourceText,
	input: { Candidate },
	receiver: boolean
): { Candidate }
	const result: { Candidate } = {}
	for _, candidate in input do
		table.insert(result, candidate)
	end

	table.sort(
		result,
		--[=[
			ai generated implementation
		]=]
		function(left: Candidate, right: Candidate): boolean
			const left_length = candidate_length(source, left, receiver)
			const right_length = candidate_length(source, right, receiver)
			if left_length == right_length then
				const left_begin = span_offsets(
					source,
					if receiver
						then left.method.expression.location
						else left.call.location
				)
				const right_begin = span_offsets(
					source,
					if receiver
						then right.method.expression.location
						else right.call.location
				)
				return left_begin > right_begin
			end

			return left_length < right_length
		end
	)
	return result
end

--[=[
	ai generated implementation
]=]
const function probe_definitions(input: { Candidate }): string
	const definitions: { string } = {}

	for _, candidate in input do
		const not_string_marker = `{candidate.string_marker}_not`
		table.insert(
			definitions,
			`type function {candidate.checker_name}(ty: type)\n\z
			\tif ty:issubtypeof(types.string) then\n\z
			\t\tprint("{candidate.string_marker}")\n\z
			\telse\n\z
			\t\tprint("{not_string_marker}")\n\z
			\tend\n\z
			\treturn ty\n\z
			end\n\z
			const function {candidate.checker_name}<T>(value: T): {candidate.checker_name}<T>\n\z
			\treturn value\n\z
			end\n\z`
		)
	end

	return table.concat(definitions, `\n`)
end

--[=[
	ai generated implementation
]=]
const function probe_source(source: SourceText, input: { Candidate }): string
	const replacements: { TextReplacement } = {}

	for _, candidate in sorted_by_length(source, input, true) do
		const begin_offset, end_offset =
			span_offsets(source, candidate.method.expression.location)
		const expression =
			render_with_replacements(source, begin_offset, end_offset, replacements)
		insert_replacement(replacements, {
			begin_offset = begin_offset,
			end_offset = end_offset,
			text = `{candidate.checker_name}({expression})`,
		})
	end

	const transformed = render_with_replacements(source, 0, #source.text, replacements)
	return probe_definitions(input) .. `\n` .. transformed
end

--[=[
	ai generated implementation
]=]
const function identify_strings(
	input: { Candidate },
	source: SourceText,
	sourcepath: path.Path?
): ()
	const transformed = probe_source(source, input)
	const result = if sourcepath == nil
		then check.code(transformed)
		else check.code_at(transformed, sourcepath)
	const markers: { [string]: true } = {}

	for _, type_error in result.type_errors do
		markers[type_error.reason] = true
	end

	for _, candidate in input do
		candidate.is_string = markers[candidate.string_marker] == true
	end
end

--[=[
	ai generated implementation
]=]
const function separator_before(text: string): string
	return if string.match(text, `^%s`) == nil then `, ` else `,`
end

--[=[
	ai generated implementation
]=]
const function can_return_multiple_values(
	expression: syntax.CstExpr,
	accepted: { Candidate }
): boolean
	if utils.isExprVarargs(expression) ~= nil then
		return true
	end

	const call = utils.isExprCall(expression)
	if call == nil then
		return false
	end

	for _, candidate in accepted do
		if candidate.call == call then
			const method = string_methods[candidate.method.index.text]
			if not method then
				return (error)(`candidate must refer to a string method`)
			end
			return method.may_return_multiple_values
		end
	end

	return true
end

--[=[
	ai generated implementation
]=]
const function suggested_fix(
	source: SourceText,
	candidate: Candidate,
	nested_fixes: { TextReplacement },
	accepted: { Candidate }
): string
	const call = candidate.call
	const method = candidate.method
	const receiver_begin, receiver_end = span_offsets(source, method.expression.location)
	const accessor_begin, accessor_end = span_offsets(source, method.accessor.location)
	const method_begin, method_end = span_offsets(source, method.index.location)
	local receiver =
		render_with_replacements(source, receiver_begin, receiver_end, nested_fixes)
	const receiver_trivia = slice_offsets(source, receiver_end, accessor_begin)
		.. slice_offsets(source, accessor_end, method_begin)

	if call.openParens ~= nil then
		const close_parens = call.closeParens
		if not close_parens then
			return (error)(`parenthesized call must have closing parentheses`)
		end

		const open_begin, open_end = span_offsets(source, call.openParens.location)
		const close_begin = span_offsets(source, close_parens.location)
		const before_open = slice_offsets(source, method_end, open_begin)
		const arguments = render_with_replacements(source, open_end, close_begin, nested_fixes)
		if
			#call.arguments == 0
			and can_return_multiple_values(method.expression, accepted)
		then
			receiver = `({receiver})`
		end
		const separator = if #call.arguments == 0 then `` else separator_before(arguments)
		return `string.{method.index.text}{before_open}({receiver}{receiver_trivia}{separator}{arguments})`
	end

	const argument = call.arguments[1]
	if not argument then
		return (error)(`shorthand call must have one argument`)
	end
	const argument_begin, argument_end = span_offsets(source, argument.location)
	const before_argument = slice_offsets(source, method_end, argument_begin)
	const argument_text =
		render_with_replacements(source, argument_begin, argument_end, nested_fixes)
	return `string.{method.index.text}({receiver}{receiver_trivia}{separator_before(
		before_argument
	)}{before_argument}{argument_text})`
end

--[=[
	ai generated implementation
]=]
const function accepted_candidates(input: { Candidate }): { Candidate }
	const accepted: { Candidate } = {}
	for _, candidate in input do
		if candidate.is_string then
			table.insert(accepted, candidate)
		end
	end

	return accepted
end

--[=[
	ai generated implementation
]=]
const function build_fixes(source: SourceText, input: { Candidate }): { TextReplacement }
	const replacements: { TextReplacement } = {}

	for _, candidate in sorted_by_length(source, input, false) do
		const begin_offset, end_offset = span_offsets(source, candidate.call.location)
		const fix = suggested_fix(source, candidate, replacements, input)
		candidate.suggested_fix = fix
		insert_replacement(replacements, {
			begin_offset = begin_offset,
			end_offset = end_offset,
			text = fix,
		})
	end

	return replacements
end

--[=[
	ai generated implementation
]=]
const function is_maximal_candidate(
	source: SourceText,
	candidate: Candidate,
	input: { Candidate }
): boolean
	const candidate_begin, candidate_end = span_offsets(source, candidate.call.location)

	for _, other in input do
		if other ~= candidate then
			const other_begin, other_end = span_offsets(source, other.call.location)
			if strictly_contains(other_begin, other_end, candidate_begin, candidate_end) then
				return false
			end
		end
	end

	return true
end

--[=[
	ai generated implementation
]=]
const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	const source = source_text(cst)
	const found = candidates(cst, source)
	if #found == 0 then
		return {}
	end

	identify_strings(found, source, sourcepath)
	const accepted = accepted_candidates(found)
	build_fixes(source, accepted)

	const violations: { lint_types.LintViolation } = {}
	for _, candidate in accepted do
		if is_maximal_candidate(source, candidate, accepted) then
			const method_name = candidate.method.index.text
			const fix = candidate.suggested_fix
			if not fix then
				return (error)(`accepted candidate must have a suggested fix`)
			end
			table.insert(violations, {
				lintname = name,
				location = candidate.call.location,
				message = `Use string.{method_name}(value, ...) instead of calling '{method_name}' with colon syntax.`,
				severity = `warning` :: "warning",
				sourcepath = sourcepath,
				suggestedfix = {
					fix = fix,
				},
			})
		end
	end

	return violations
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
