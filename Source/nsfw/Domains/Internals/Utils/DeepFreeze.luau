--!strict

-- Deep freeze tables stored in domains.
-- This is because mutating it won't trigger `__newindex` of that domain-
-- and will thus cause desync issues.

return function(t: {})
	const ToFreeze = { t } :: { { [any]: any } }
	const Seen = {} :: { [unknown]: boolean }
	
	while #ToFreeze > 0 do
		const i = table.remove(ToFreeze)
		if not i then break end
		
		if Seen[i] then
			continue
		end
		Seen[i] = true
		
		if not table.isfrozen(i) then
			table.freeze(i)
		end
		
		for _, value in i do
			if typeof(value) == "table" then
				table.insert(ToFreeze, value)
			end
		end
	end
end