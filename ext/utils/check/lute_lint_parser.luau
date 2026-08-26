-- ai generated code

const typedef = require(`@ext/utils/check/typedef`)
const json = require(`@std/json`)
const syntax = require(`@std/syntax`)

const lute_lint_parser = {}

--[=[
	ai generated implementation
]=]
const function extract_json_payload(command_output: string): string
	const payload_start =
		string.find(command_output, `%\{%s*"items"%s*:`)
	if payload_start == nil then
		return (error)(
			`invalid lute lint output: missing JSON diagnostic report`,
			3
		)
	end
	return string.sub(command_output, payload_start)
end

--[=[
	ai generated implementation
]=]
const function expect_object(
	value: json.Value,
	name: string
): json.Object
	const object = json.asObject(value)
	if object == nil then
		return (error)(
			`invalid lute lint JSON: expected {name} to be an object`,
			3
		)
	end
	return object
end

--[=[
	ai generated implementation
]=]
const function expect_array(
	value: json.Value,
	name: string
): json.Array
	const array = json.asArray(value)
	if array == nil then
		return (error)(
			`invalid lute lint JSON: expected {name} to be an array`,
			3
		)
	end
	return array
end

--[=[
	ai generated implementation
]=]
const function expect_string(value: json.Value, name: string): string
	if typeof(value) ~= `string` then
		return (error)(
			`invalid lute lint JSON: expected {name} to be a string`,
			3
		)
	end
	return value
end

--[=[
	ai generated implementation
]=]
const function expect_number(value: json.Value, name: string): number
	if typeof(value) ~= `number` then
		return (error)(
			`invalid lute lint JSON: expected {name} to be a number`,
			3
		)
	end
	return value
end

--[=[
	ai generated implementation
]=]
const function expect_nonnegative_integer(
	value: json.Value,
	name: string
): number
	const number_value = expect_number(value, name)
	if number_value < 0 or number_value % 1 ~= 0 then
		return (error)(
			`invalid lute lint JSON: expected {name} to be a nonnegative integer`,
			3
		)
	end
	return number_value
end

--[=[
	ai generated implementation
]=]
const function parse_position(
	value: json.Value,
	name: string
): (number, number)
	const position = expect_object(value, name)
	const line =
		expect_nonnegative_integer(position.line, `{name}.line`)
	const character = expect_nonnegative_integer(
		position.character,
		`{name}.character`
	)
	return line + 1, character + 1
end

--[=[
	ai generated implementation
]=]
const function parse_diagnostic(
	value: json.Value,
	result: typedef.CheckResult,
	diagnostic_name: string
): ()
	const diagnostic = expect_object(value, diagnostic_name)
	const lint_name =
		expect_string(diagnostic.code, `{diagnostic_name}.code`)
	const reason =
		expect_string(diagnostic.message, `{diagnostic_name}.message`)
	const severity = expect_nonnegative_integer(
		diagnostic.severity,
		`{diagnostic_name}.severity`
	)
	if severity < 1 or severity > 4 then
		(error)(
			`invalid lute lint JSON: {diagnostic_name}.severity must be between 1 and 4`,
			3
		)
	end

	const range =
		expect_object(diagnostic.range, `{diagnostic_name}.range`)
	const begin_line, begin_column =
		parse_position(range.start, `{diagnostic_name}.range.start`)
	const end_line, end_column =
		parse_position(range[`end`], `{diagnostic_name}.range.end`)
	const lint: typedef.Lint = {
		span = syntax.span.create({
			-- todo(dev, linter): do we really want this to be the
			-- silencing path for member casing lints
			-- also see: ./lute_check_parser.luau
			[`beginLine`] = begin_line,
			[`beginColumn`] = begin_column,
			[`endLine`] = end_line,
			[`endColumn`] = end_column,
		}),
		reason = reason,
		lint_name = lint_name,
	}

	if severity == 1 then
		table.insert(result.lint_errors, lint)
	else
		table.insert(result.lint_warnings, lint)
	end
end

--[=[
	ai generated implementation
]=]
function lute_lint_parser.parse(
	command_output: string
): typedef.CheckResult
	const root = expect_object(
		json.deserialize(extract_json_payload(command_output)),
		`root`
	)
	const documents = expect_array(root.items, `root.items`)
	const result: typedef.CheckResult = {
		type_errors = {},
		lint_warnings = {},
		lint_errors = {},
	}

	for document_index, document_value in documents do
		const document_name = `root.items[{document_index}]`
		const document = expect_object(document_value, document_name)
		const diagnostics =
			expect_array(document.items, `{document_name}.items`)
		for diagnostic_index, diagnostic in diagnostics do
			parse_diagnostic(
				diagnostic,
				result,
				`{document_name}.items[{diagnostic_index}]`
			)
		end
	end

	return result
end

return table.freeze(lute_lint_parser)
