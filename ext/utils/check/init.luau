const check_parser = require(`@self/lute_check_parser`)
const lute_lint_parser = require(`@self/lute_lint_parser`)
const typedef = require(`@self/typedef`)
const fs = require(`@std/fs`)
const path = require(`@std/path`)
const process = require(`@lute/process`)
const system = require(`@std/system`)

const tmpdir = system.tmpdir()
const lute_executable = process.execPath()
const module_name_characters = `abcdefghijklmnopqrstuvwxyz`
const module_name_length = 24

const check = {}

export type CheckOpts = typedef.CheckOpts
export type TypeError = typedef.TypeError
export type Lint = typedef.Lint
export type CheckResult = typedef.CheckResult

--[=[
	ai generated implementation
]=]
const function random_module_name(): string
	const characters = table.create(module_name_length)
	for index = 1, module_name_length do
		const character_index =
			math.random(1, #module_name_characters)
		characters[index] = string.sub(
			module_name_characters,
			character_index,
			character_index
		)
	end
	return table.concat(characters)
end

--[=[
	ai generated implementation
]=]
const function make_temporary_module_path(
	parent: path.Pathlike
): path.Path
	local module_path: path.Path
	repeat
		module_path = path.join(parent, `{random_module_name()}.luau`)
	until not fs.exists(module_path)

	return module_path
end

--[=[
	ai generated implementation
]=]
const function process_options(
	working_directory: path.Pathlike?
): process.ProcessRunOptions?
	return if working_directory == nil
		then nil
		else { cwd = path.format(working_directory) }
end

--[=[
	ai generated implementation
]=]
const function basename(input_path: path.Pathlike): string
	const name = path.basename(input_path)
	if name == nil then
		return (error)(
			`path has no basename: {path.format(input_path)}`
		)
	end
	return name
end

--[=[
	ai generated implementation
]=]
const function has_diagnostics(result: typedef.CheckResult): boolean
	return #result.type_errors > 0
		or #result.lint_warnings > 0
		or #result.lint_errors > 0
end

--[=[
	ai generated implementation
]=]
const function raise_command_error(
	command_name: string,
	command_result: process.ProcessResult
): never
	local command_output = command_result.stderr
		.. command_result.stdout
	if command_output == `` then
		command_output =
			`{command_name} exited with code {command_result.exitcode}`
	end
	return (error)(command_output, 3)
end

--[=[
	ai generated implementation
]=]
const function run_check(
	paths: path.Pathlike,
	working_directory: path.Pathlike?
): typedef.CheckResult
	const command_result = process.run(
		{ lute_executable, `check`, path.format(paths) },
		process_options(working_directory)
	)
	const result = check_parser.parse(
		command_result.stdout .. command_result.stderr
	)
	if not command_result.ok and not has_diagnostics(result) then
		raise_command_error(`lute check`, command_result)
	end

	return result
end

--[=[
	ai generated implementation
]=]
const function run_check_many(
	paths: { path.Path },
	working_directory: path.Pathlike
): typedef.CheckResult
	const command: { string } = { lute_executable, `check` }
	for _, input_path in paths do
		table.insert(command, basename(input_path))
	end

	const command_result =
		process.run(command, process_options(working_directory))
	const result = check_parser.parse(
		command_result.stdout .. command_result.stderr
	)
	if not command_result.ok and not has_diagnostics(result) then
		raise_command_error(`lute check`, command_result)
	end
	return result
end

--[=[
	ai generated implementation
]=]
const function run_lint(
	paths: path.Pathlike,
	working_directory: path.Pathlike?
): typedef.CheckResult
	const command_result = process.run(
		{ lute_executable, `lint`, `--json`, path.format(paths) },
		process_options(working_directory)
	)
	if not command_result.ok then
		raise_command_error(`lute lint`, command_result)
	end
	return lute_lint_parser.parse(command_result.stdout)
end

--[=[
	ai generated implementation
]=]
const function append_result(
	result: typedef.CheckResult,
	additional_result: typedef.CheckResult
): ()
	for _, type_error in additional_result.type_errors do
		table.insert(result.type_errors, type_error)
	end
	for _, lint_warning in additional_result.lint_warnings do
		table.insert(result.lint_warnings, lint_warning)
	end
	for _, lint_error in additional_result.lint_errors do
		table.insert(result.lint_errors, lint_error)
	end
end

--[=[
	ai generated implementation
]=]
const function run_checks(
	paths: path.Pathlike,
	working_directory: path.Pathlike?,
	run_lint_checks: boolean
): typedef.CheckResult
	const result = run_check(paths, working_directory)
	if run_lint_checks then
		append_result(result, run_lint(paths, working_directory))
	end
	return result
end

--[=[
	Writes source into a temporary module beneath `parent`, checks it, and removes
	the module before returning or propagating an error from the check.
]=]
--[=[
	ai generated implementation
]=]
const function check_temporary_module(
	source: string,
	parent: path.Pathlike,
	run_lint_checks: boolean
): typedef.CheckResult
	const resolved_parent = path.resolve(parent)
	const module_path = make_temporary_module_path(resolved_parent)
	fs.writeStringToFile(module_path, source)

	const success, result = pcall(
		run_checks,
		module_path,
		resolved_parent,
		run_lint_checks
	)
	fs.remove(module_path)
	if not success then
		return (error)(result, 2)
	end
	return result
end

--[=[
	ai generated implementation
]=]
const function check_temporary_modules(
	sources: { string },
	parent: path.Pathlike
): { typedef.CheckResult }
	const resolved_parent = path.resolve(parent)
	const module_paths: { path.Path } = {}
	const results: { typedef.CheckResult } = {}
	const result_by_name: { [string]: typedef.CheckResult } = {}

	for _, source in sources do
		const module_path =
			make_temporary_module_path(resolved_parent)
		const result: typedef.CheckResult = {
			type_errors = {},
			lint_warnings = {},
			lint_errors = {},
		}
		fs.writeStringToFile(module_path, source)
		table.insert(module_paths, module_path)
		table.insert(results, result)
		result_by_name[basename(module_path)] = result
	end

	const success, combined =
		pcall(run_check_many, module_paths, resolved_parent)
	for _, module_path in module_paths do
		fs.remove(module_path)
	end
	if not success then
		return (error)(combined, 2)
	end

	for _, type_error in combined.type_errors do
		const source_path = type_error.source_path
		const result = if source_path == nil
			then nil
			else result_by_name[basename(source_path)]
		if result ~= nil then
			table.insert(result.type_errors, type_error)
		end
	end
	return results
end

--[=[
	ai generated implementation
]=]
function check.code(
	source: string,
	options: CheckOpts?
): typedef.CheckResult
	const virtual_parent = if options == nil
		then nil
		else options.virtual_parent
	const run_lint_checks = options ~= nil
		and options.run_lint_checks == true
	return check_temporary_module(
		source,
		virtual_parent or tmpdir,
		run_lint_checks
	)
end

--[=[
	Checks generated source beneath `virtual_parent` when supplied, or beside
	`source_path` otherwise, preserving relative module resolution.
]=]
--[=[
	ai generated implementation
]=]
function check.code_at(
	source: string,
	source_path: path.Pathlike,
	options: CheckOpts?
): typedef.CheckResult
	const virtual_parent = if options == nil
		then nil
		else options.virtual_parent
	const run_lint_checks = options ~= nil
		and options.run_lint_checks == true
	return check_temporary_module(
		source,
		virtual_parent or path.dirname(source_path),
		run_lint_checks
	)
end

--[=[
	Checks generated source variants in one checker process. Each result corresponds
	to the source at the same array index.
]=]
--[=[
	ai generated implementation
]=]
function check.codes(sources: { string }): { typedef.CheckResult }
	if #sources == 0 then
		return {}
	end
	return check_temporary_modules(sources, tmpdir)
end

--[=[
	Checks generated source variants beside `source_path` in one checker process,
	preserving relative module resolution.
]=]
--[=[
	ai generated implementation
]=]
function check.codes_at(
	sources: { string },
	source_path: path.Pathlike
): { typedef.CheckResult }
	if #sources == 0 then
		return {}
	end
	return check_temporary_modules(sources, path.dirname(source_path))
end

--[=[
	Checks an existing file or directory, optionally including dedicated lint checks.
]=]
--[=[
	ai generated implementation
]=]
function check.frompaths(
	paths: path.Pathlike,
	options: CheckOpts?
): typedef.CheckResult
	const virtual_parent = if options == nil
		then nil
		else options.virtual_parent
	const input_path = if virtual_parent ~= nil
			and not path.isAbsolute(paths)
		then path.join(virtual_parent, paths)
		else paths
	if not fs.exists(input_path) then
		return (error)(
			`input path does not exist: {path.format(input_path)}`,
			2
		)
	end
	return run_checks(
		paths,
		virtual_parent,
		options ~= nil and options.run_lint_checks == true
	)
end

return table.freeze(check)
