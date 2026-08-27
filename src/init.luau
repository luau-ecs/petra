--!native
--!optimize 2
type function no(ty: type): type
	return types.negationof(ty)
end
type function identity(ty: type): type
	return ty
end
export type This = no<"$ self $">

type Horror = "don't"
const horror: Horror = `don't`

type _field_ = "$ field $"
type _keyof<tbl> = keyof<tbl>
type _index<tbl, key> = index<tbl, key>
type _rawget<tbl, key> = rawget<tbl, key>
type _optional_ = "$ optional $"

type function str(ty: type)
	const stringified_default = tostring(ty)
	if string.match(stringified_default, `0x`, 1) then
		return `WTF tag={ty.tag} BUG REPORT https://github.com/luau-ecs/petra/issues/new NOW ASAP`
	end
	return stringified_default
end

type function extract_horror(t: type, position: unknown): type
	const newtable = types.newtable()
	if t == types.unknown or t == types.any then
		return types.newtable()
	end

	if not t:issubtypeof(newtable) then
		if position == types.unknown then
			(error)(
				`got a non table type for supertrait(s): {str(t)}`
			)
		else
			(error)(
				`got a non table type for supertrait {position}: {str(
					t
				)}`
			)
		end
	else
		return _index(t, types.singleton(`don't`))
	end

	return newtable
end

type function supertrait(name: type, data: type): type
	return types.newtable({
		[name] = data,
	})
end

type function iter(value: type): { type }
	if value.tag == `union` or value.tag == `intersection` then
		return value:components()
	end
	return { value }
end

type new_struct<implementation, props, instance> = (
	implementation
) -> (props) -> instance
type function substitute(ty: type, instance: type): type?
	local dirty

	if ty.tag == `function` then
		const parameters, returns = ty:parameters(), ty:returns()

		local params_head: { type }, params_tail: type? =
			parameters.head or {}, parameters.tail
		local returns_head: { type }, returns_tail: type? =
			returns.head or {}, returns.tail

		for index, type in params_head do
			if type == This then
				params_head[index] = instance
				dirty = true
			end
		end

		if params_tail == This then
			params_tail = instance
			dirty = true
		end

		for index, type in returns_head do
			if type == This then
				returns_head[index] = instance
				dirty = true
			end
		end

		if returns_tail == This then
			returns_tail = instance
			dirty = true
		end

		if not dirty then
			return nil
		end

		return (
			types.newfunction({
				head = params_head,
				tail = params_tail,
			}, {
				head = returns_head,
				tail = returns_tail,
			}, ty:generics())
		)
	elseif ty.tag == `union` or ty.tag == `intersection` then
		const components = ty:components()
		const output_components = table.create<<type>>(#components)

		for _, component in components do
			const substituted: type? = substitute(component, instance)

			if substituted then
				dirty = true
			end

			const output_component = substituted or component

			if
				not table.find(output_components, output_component)
			then
				table.insert(output_components, output_component)
			end
		end

		if not dirty then
			return nil
		end

		if dirty then
			return if ty.tag == `intersection`
				then types.intersectionof(
					table.unpack(output_components)
				)
				else types.unionof(
					table.unpack(output_components)
				)
		end
	else
		return nil
	end
	-- todo(luau bug report)
	return nil
end
type struct<fields, bound, reflection = false> = _struct<
	fields,
	bound,
	reflection
>
type function _struct(
	fields: type,
	bound: type,
	reflection: type
): type
	const should_reflect = reflection == types.singleton(true)

	local err = ``

	const props = types.newtable()
	const instance = types.newtable()
	const implementation = types.newtable()

	const methods: { [string]: type | true } = {}

	for _, field_name in iter(_keyof(fields)) do
		if field_name == types.never then
			continue
		end
		const text = field_name:value() :: string

		const data: type = _index(fields, field_name)

		const read, write =
			data:readproperty(_field_), data:writeproperty(_field_)
		if read == write then
			instance:setproperty(field_name, read)
			props:setproperty(field_name, read)
		else
			if read then
				instance:setreadproperty(field_name, read)
				props:setreadproperty(field_name, read)
			end
			if write then
				instance:setwriteproperty(field_name, write)
				props:setwriteproperty(field_name, write)
			end
		end
		methods[text] = true
	end

	const all_traits: { type } = bound:parameters().head or {}

	const horror_types: { type } = {}
	for item, trait in all_traits do
		table.insert(horror_types, (extract_horror(trait, item)))
	end

	if #horror_types == 0 then
		if err ~= `` then
			print(err)
		end

		return new_struct(implementation, props, instance)
	end

	local horror_type =
		types.intersectionof(table.unpack(horror_types))

	const newtable = types.newtable()

	if not horror_type:issubtypeof(newtable) then
		err ..= `class implementation was not a table: {horror_type}\n`
		horror_type = newtable
	end

	for _, trait_name: type in iter(_keyof(horror_type)) do
		if trait_name.tag ~= `singleton` then
			if trait_name ~= types.never then
				err ..= `invalid trait name: {trait_name}\n`
			end

			continue
		end

		const contract: type = _index(horror_type, trait_name)

		if not contract:issubtypeof(newtable) then
			if not types.unknown:issubtypeof(contract) then
				err ..= `trait {trait_name} was a non-table type: {contract}\n`
			end

			continue
		end

		const qualified = types.newtable()
		const implementation_methods: { [type]: type } = {}
		local any_required

		for _, fn_name: type in iter(_keyof(contract)) do
			if fn_name.tag ~= `singleton` then
				if fn_name ~= types.never then
					err ..= `invalid fn name {fn_name} in trait {trait_name}\n`
				end

				continue
			end

			const indexed: type = _index(contract, fn_name)

			local fun_type: type?
			local required: true?
			if indexed.tag == `intersection` then
				for _, value in indexed:components() do
					if not fun_type then
						fun_type = value
						continue
					end

					if
						value.tag == `negation`
						and value:inner() == _optional_
					then
						required = true
						any_required = true

						continue
					end

					if value ~= fun_type then
						fun_type =
							types.intersectionof(fun_type, value)
					end
				end
			elseif indexed.tag == `function` then
				fun_type = indexed
			end

			if not fun_type then
				err ..= `trait {trait_name} has invalid member {fn_name} because of type {indexed}\n\n`
				continue
			end

			local injected = substitute(fun_type, instance)
				or fun_type

			const text = fn_name:value() :: string
			methods[text] = if methods[text] then true else injected

			qualified:setreadproperty(fn_name, injected)

			if not required then
				injected = types.optional(injected)
			end

			implementation_methods[fn_name] = injected
		end

		const text = trait_name:value() :: string

		instance:setreadproperty(
			types.singleton(`As{text}`),
			qualified
		)

		local methods_tbl = types.newtable(implementation_methods)

		if not any_required then
			methods_tbl = types.optional(methods_tbl)
		end

		implementation:setreadproperty(trait_name, methods_tbl)
	end

	if not should_reflect then
		for name, value in methods do
			if value == true then
				continue
			end
			instance:setreadproperty(types.singleton(name), value)
		end
	end

	if err ~= `` then
		print(err)
	end

	if should_reflect then
		return instance
	end

	return new_struct(implementation, props, instance)
end

const petra = {}

function petra.trait<name, members, t>(
	name: name | "",
	decl: (members, t) -> ()
): {
	read super: (
		{ read [Horror]: supertrait<name, members> }
	) -> members,
	read is: <T>(
		T
	) -> T
		& (struct<
			{},
			({ read [Horror]: supertrait<name, members> }) -> (),
			true
		>?),
	read [Horror]: extract_horror<t, unknown>
		& supertrait<name, members>,
}
	const this_ptr = buffer.fromstring(name)

	const function super(metatable: any): any
		const existing = metatable[this_ptr]
		if existing then
			return existing
		end

		const members = {}
		metatable[this_ptr] = members
		decl(members, metatable)

		return members
	end

	const function is(object: unknown): any
		if type(object) ~= `table` then
			return nil
		end

		const metatable: any = getmetatable(object)
		if type(metatable) ~= `table` then
			return nil
		end

		const reflection = metatable[`__PETREFLECTION__`]
		return reflection and reflection[this_ptr] and object
	end

	return {
		super = super,
		is = is,
		[horror] = this_ptr :: any,
	}
end

function petra.struct<traits...>(...: traits...)
	const trait_list: { read [number]: any? } = { ... }

	return function<fields>(fields: fields): struct<fields, (traits...) -> ()>
		const field_names: { string } = {}
		for k in fields :: any do
			table.insert(field_names, k)
		end

		const function struct_implementor(impl_tables: {
			[string]: {
				[string]: (...any) -> ...any,
			},
		})
			local err = ``

			const reflect = {}
			const metatable: any = {
				__PETREFLECTION__ = reflect,
			}

			const prepared: { [any]: any } = {}
			for _, trait in trait_list do
				if prepared[trait[horror]] then
					continue
				end
				trait.super(prepared)
			end

			const implemented_traits: { [string]: true? } = {}
			for
				trait_ptr: buffer,
				qualified_methods: { [string]: buffer | (...any) -> ...any }
			in prepared do
				const trait_name = buffer.tostring(trait_ptr)
				reflect[trait_ptr] = qualified_methods
				if not implemented_traits[trait_name] then
					implemented_traits[trait_name] = true
				else
					err ..= `two or more traits named '{trait_name}' cannot be implemented for the same struct`
					continue
				end

				metatable[`As{trait_name}`] =
					qualified_methods :: unknown

				const impl_table = impl_tables[trait_name]
				if not impl_table then
					for method_name, impl_method in qualified_methods do
						metatable[method_name] = if metatable[method_name]
							then true
							else impl_method

						if typeof(impl_method) == `buffer` then
							err ..= `method '{method_name}' of trait '{trait_name}' is unimplemented;\n`
						end
					end

					continue
				end

				for method_name, default_method in qualified_methods do
					const overwrite_method = impl_table[method_name]
					if not overwrite_method then
						metatable[method_name] = if metatable[method_name]
							then true
							else default_method

						if typeof(default_method) == `buffer` then
							err ..= `method '{method_name}' of trait '{trait_name}' is unimplemented;\n`
						end

						continue
					end

					qualified_methods[method_name] = overwrite_method
					metatable[method_name] = if metatable[method_name]
						then true
						else overwrite_method
				end
			end

			const collisions = {}
			for name, value in metatable do
				if value == true then
					table.insert(collisions, name)
				end
			end

			for _, name in collisions do
				metatable[name] = nil
			end

			if err ~= `` then
				return (error)(err, 2)
			end

			metatable.__index = metatable

			const function struct_initializer(init: any): any
				const data: any = table.clone(fields)

				for _, name in field_names do
					data[name] = init[name]
				end

				return setmetatable(data, metatable)
			end

			return struct_initializer :: any
		end

		return struct_implementor :: any
	end
end

function petra.prop<t>(): { ["$ field $"]: t }
	return buffer.create(0) :: any
end
function petra.fn<t>(): t & no<_optional_>
	return buffer.create(0)
end
--[=[
	https://github.com/luau-lang/luau/issues/2710

	use this function when a trait declaration needs to call into its
	own methods
]=]
function petra.methods<object>(thing: object): identity<object>
	return thing
end

petra.Destructor = petra.trait(`petra.Destructor`, function(impl)
	impl.destroy = function(self: This): ()
		return
	end
end)

return table.freeze(petra)
