-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const syntax = require(`@std/syntax`)
const syntax_types = require(`@std/syntax/types`)
const visitor = require(`@std/syntax/visitor`)

const name = `no_recursive`
const message =
	`Recursion is not allowed (JPL Power of 10). Use iteration instead, like a loop or explicit stack.`
const severity: lint_types.severity = `warning`

type FunctionInfo = {
	read key: string,
	read owner: string?,
	read self_binding: syntax.CstLocal?,
}

type FunctionFrame = {
	read info: FunctionInfo?,
}

type CallSite = {
	read callee: string,
	read caller: string,
	read call: syntax.CstExprCall,
}

type CallGraph = { [string]: { [string]: true? } }

--[=[
	ai generated implementation
]=]
const function binding_key(binding: syntax.CstLocal): string
	const location = binding.location
	return `local:{location.beginLine}:{location.beginColumn}`
end

--[=[
	ai generated implementation
]=]
const function expression_key(
	expression: syntax.CstExpr,
	current: FunctionInfo?
): string?
	local suffix = ``
	local cursor = expression

	while true do
		if cursor.tag == `group` then
			cursor = cursor.expression
		elseif cursor.tag == `cast` then
			cursor = cursor.operand
		elseif cursor.tag == `instantiate` then
			cursor = cursor.expr
		elseif cursor.tag == `indexname` then
			suffix = `.{cursor.index.text}{suffix}`
			cursor = cursor.expression
		elseif cursor.tag == `local` then
			const base = if current ~= nil
					and current.self_binding ~= nil
					and cursor[`local`] == current.self_binding
				then current.owner
				else binding_key(cursor[`local`])

			if base == nil then
				return nil
			end
			return base .. suffix
		elseif cursor.tag == `global` then
			return `global:{cursor.name.text}{suffix}`
		else
			return nil
		end
	end
end

--[=[
	ai generated implementation
]=]
const function registered_function_value(
	expression: syntax.CstExpr
): syntax.CstExprFunction?
	local cursor = expression
	while true do
		if cursor.tag == `group` then
			cursor = cursor.expression
		elseif cursor.tag == `cast` then
			cursor = cursor.operand
		elseif cursor.tag == `instantiate` then
			cursor = cursor.expr
		elseif cursor.tag == `function` then
			return cursor
		else
			return nil
		end
	end
end

--[=[
	ai generated implementation
]=]
const function register_function(
	function_infos: {
		[syntax.CstExprFunction]: FunctionInfo?,
	},
	graph: CallGraph,
	key: string?,
	function_expression: syntax.CstExprFunction
): ()
	if key == nil then
		return
	end

	if graph[key] == nil then
		graph[key] = {}
	end

	function_infos[function_expression] = {
		key = key,
		owner = string.match(key, `^(.*)%.[^.]+$`),
		self_binding = function_expression.self,
	}
end

--[=[
	ai generated implementation
]=]
const function collect_functions(
	cst: syntax.CstStatBlock,
	function_infos: {
		[syntax.CstExprFunction]: FunctionInfo?,
	},
	graph: CallGraph
): ()
	const collector = visitor.create()

	--[=[
		ai generated implementation
	]=]
	collector.visitStatLocalFunction = function(
		statement: syntax.CstStatLocalFunction
	): boolean
		register_function(
			function_infos,
			graph,
			binding_key(statement.name),
			statement.func
		)
		return true
	end

	--[=[
		ai generated implementation
	]=]
	collector.visitStatFunction = function(
		statement: syntax.CstStatFunction
	): boolean
		register_function(
			function_infos,
			graph,
			expression_key(statement.name, nil),
			statement.func
		)
		return true
	end

	--[=[
		ai generated implementation
	]=]
	collector.visitStatLocalDeclaration = function(
		statement: syntax.CstStatLocal
	): boolean
		for index, value in statement.values do
			const binding = statement.variables[index]
			const function_value = registered_function_value(value)
			if binding ~= nil and function_value ~= nil then
				register_function(
					function_infos,
					graph,
					binding_key(binding),
					function_value
				)
			end
		end
		return true
	end

	--[=[
		ai generated implementation
	]=]
	collector.visitStatConstDeclaration = function(
		statement: syntax_types.CstStatConst
	): boolean
		for index, value in statement.values do
			const binding = statement.variables[index]
			const function_value = registered_function_value(value)
			if binding ~= nil and function_value ~= nil then
				register_function(
					function_infos,
					graph,
					binding_key(binding),
					function_value
				)
			end
		end
		return true
	end

	--[=[
		ai generated implementation
	]=]
	collector.visitStatAssign = function(
		statement: syntax.CstStatAssign
	): boolean
		for index, value in statement.values do
			const target = statement.variables[index]
			const function_value = registered_function_value(value)
			if target ~= nil and function_value ~= nil then
				register_function(
					function_infos,
					graph,
					expression_key(target, nil),
					function_value
				)
			end
		end
		return true
	end

	visitor.visitBlock(cst, collector)
end

--[=[
	ai generated implementation
]=]
const function enclosing_function(
	function_stack: { FunctionFrame }
): FunctionInfo?
	for index = #function_stack, 1, -1 do
		const info = function_stack[index].info
		if info ~= nil then
			return info
		end
	end
	return nil
end

--[=[
	ai generated implementation
]=]
const function collect_calls(
	cst: syntax.CstStatBlock,
	function_infos: {
		[syntax.CstExprFunction]: FunctionInfo?,
	},
	graph: CallGraph
): { CallSite }
	const call_sites: { CallSite } = {}
	const function_stack: { FunctionFrame } = {}
	const walker = visitor.create()

	--[=[
		ai generated implementation
	]=]
	walker.visitExprFunction = function(
		function_expression: syntax.CstExprFunction
	): boolean
		table.insert(function_stack, {
			info = function_infos[function_expression],
		})
		return true
	end

	--[=[
		ai generated implementation
	]=]
	walker.visitExprFunctionEnd = function(
		_function_expression: syntax.CstExprFunction
	): ()
		table.remove(function_stack)
	end

	--[=[
		ai generated implementation
	]=]
	walker.visitExprCall = function(call: syntax.CstExprCall): boolean
		const caller = enclosing_function(function_stack)
		if caller == nil then
			return true
		end

		const callee = expression_key(call.func, caller)
		if callee == nil or graph[callee] == nil then
			return true
		end

		local adjacency = graph[caller.key]
		if adjacency == nil then
			adjacency = {}
			graph[caller.key] = adjacency
		end
		adjacency[callee] = true
		table.insert(call_sites, {
			callee = callee,
			caller = caller.key,
			call = call,
		})
		return true
	end

	visitor.visitBlock(cst, walker)
	return call_sites
end

--[=[
	ai generated implementation
]=]
const function can_reach(
	graph: CallGraph,
	start: string,
	target: string
): boolean
	const visited: { [string]: true? } = {}
	const work: { string } = { start }

	while #work > 0 do
		const node = table.remove(work)
		if node == nil then
			continue
		end
		if node == target then
			return true
		end

		if not visited[node] then
			visited[node] = true
			const neighbors = graph[node]
			if neighbors ~= nil then
				for neighbor in neighbors do
					table.insert(work, neighbor)
				end
			end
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
	const function_infos: {
		[syntax.CstExprFunction]: FunctionInfo?,
	} =
		{}
	const graph: CallGraph = {}
	collect_functions(cst, function_infos, graph)

	const call_sites = collect_calls(cst, function_infos, graph)
	const violations: { lint_types.LintViolation } = {}

	for _, call_site in call_sites do
		if can_reach(graph, call_site.callee, call_site.caller) then
			table.insert(violations, {
				lintname = name,
				location = call_site.call.location,
				message = message,
				severity = severity,
				sourcepath = sourcepath,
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
