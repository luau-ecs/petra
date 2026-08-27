const typedef = require(`@ext/utils/check/typedef`)
const syntax = require(`@std/syntax`)

const check_parser = {}

type ParsedDiagnostic = {
	source_path: string,
	begin_line: number,
	begin_column: number,
	end_line: number,
	end_column: number,
	severity: string,
	lint_name: string,
	reason: string,
}

--[=[
	ai generated implementation
]=]
const function parse_diagnostic_line(line: string): ParsedDiagnostic?
	local source_path: string?
	local begin_line_text: string?
	local begin_column_text: string?
	local end_line_text: string?
	local end_column_text: string?
	local diagnostic_text: string?

	source_path, begin_line_text, begin_column_text, end_line_text, end_column_text, diagnostic_text =
		string.match(line, `^(.*):(%d+):(%d+)-(%d+):(%d+): (.*)$`)

	if source_path == nil then
		source_path, begin_line_text, begin_column_text, end_column_text, diagnostic_text =
			string.match(line, `^(.*):(%d+):(%d+)-(%d+): (.*)$`)
		end_line_text = begin_line_text
	end

	if source_path == nil then
		source_path, begin_line_text, begin_column_text, diagnostic_text =
			string.match(line, `^(.*):(%d+):(%d+): (.*)$`)
		end_line_text = begin_line_text
		end_column_text = begin_column_text
	end

	if
		source_path == nil
		or begin_line_text == nil
		or begin_column_text == nil
		or end_line_text == nil
		or end_column_text == nil
		or diagnostic_text == nil
	then
		return nil
	end

	const diagnostic_line = diagnostic_text :: string
	const severity, lint_name, reason =
		string.match(diagnostic_line, `^%((%a)%d+%) ([^:]+): (.*)$`)
	if severity == nil or lint_name == nil or reason == nil then
		return nil
	end

	const begin_line = tonumber(begin_line_text)
	const begin_column = tonumber(begin_column_text)
	const end_line = tonumber(end_line_text)
	const end_column = tonumber(end_column_text)
	if
		begin_line == nil
		or begin_column == nil
		or end_line == nil
		or end_column == nil
	then
		return nil
	end

	return {
		source_path = source_path,
		begin_line = begin_line,
		begin_column = begin_column,
		end_line = end_line,
		end_column = end_column,
		severity = severity,
		lint_name = lint_name,
		reason = reason,
	}
end

const function sanitize_str(str: string): string
	const scary_as_spaces = string.gsub(str, `[\r\n\t ]+`, ` `)

	const without_leading_trailing = string.gsub(
		string.gsub(scary_as_spaces, `^%s`, ``),
		`%s$`,
		``
	)

	return without_leading_trailing
end

--[=[
	ai generated implementation
]=]
const function append_diagnostic(
	result: typedef.CheckResult,
	parsed: ParsedDiagnostic
): ()
	const span = syntax.span.create({
		-- todo(dev, linter): do we really want this to be the
		-- silencing path for member casing lints
		-- also see: ./lute_lint_parser.luau
		[`beginLine`] = parsed.begin_line,
		[`beginColumn`] = parsed.begin_column,
		[`endLine`] = parsed.end_line,
		[`endColumn`] = parsed.end_column,
	})

	const reason = sanitize_str(parsed.reason)

	if
		parsed.lint_name == `TypeError`
		or parsed.lint_name == `SyntaxError`
		or parsed.lint_name == `InternalCompilerError`
	then
		table.insert(result.type_errors, {
			span = span,
			reason = reason,
			source_path = parsed.source_path,
		})
	elseif parsed.severity == `E` then
		table.insert(result.lint_errors, {
			span = span,
			reason = reason,
			lint_name = parsed.lint_name,
			source_path = parsed.source_path,
		})
	else
		table.insert(result.lint_warnings, {
			span = span,
			reason = reason,
			lint_name = parsed.lint_name,
			source_path = parsed.source_path,
		})
	end
end

--[=[
	ai generated implementation
]=]
function check_parser.parse(
	command_output: string
): typedef.CheckResult
	const result: typedef.CheckResult = {
		type_errors = {},
		lint_warnings = {},
		lint_errors = {},
	}

	local pending: ParsedDiagnostic?
	local continuation_lines: { string } = {}
	const normalized_output = string.gsub(
		string.gsub(command_output, `\r\n`, `\n`),
		`\r`,
		`\n`
	)

	for line in string.gmatch(normalized_output .. `\n`, `(.-)\n`) do
		const parsed = parse_diagnostic_line(line)
		if parsed ~= nil then
			if pending ~= nil then
				while continuation_lines[#continuation_lines] == `` do
					table.remove(continuation_lines)
				end
				if #continuation_lines > 0 then
					pending.reason ..= `\n{table.concat(
						continuation_lines,
						`\n`
					)}`
				end
				append_diagnostic(result, pending)
			end
			pending = parsed
			continuation_lines = {}
		elseif pending ~= nil then
			table.insert(continuation_lines, line)
		end
	end

	if pending ~= nil then
		while continuation_lines[#continuation_lines] == `` do
			table.remove(continuation_lines)
		end
		if #continuation_lines > 0 then
			pending.reason ..= `\n{table.concat(
				continuation_lines,
				`\n`
			)}`
		end
		append_diagnostic(result, pending)
	end

	return result
end

return table.freeze(check_parser)
