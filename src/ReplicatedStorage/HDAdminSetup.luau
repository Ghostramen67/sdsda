local module = {}

function module:GetClientFolder()
	return(game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient", 30))
end

function module:GetMain(skipCheck)
	local main = require(module:GetClientFolder():WaitForChild("SharedModules", 30).MainFramework)
	if skipCheck ~= true then
		main = main:CheckInitialized()
	end
	return main
end

return module