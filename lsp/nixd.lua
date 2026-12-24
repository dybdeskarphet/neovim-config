local nixd_opts = Config.opts.nixd
local options = {}

if nixd_opts.hostname and nixd_opts.hostname ~= "" then
	local host_options = nixd_opts.flake .. ".nixosConfigurations." .. nixd_opts.hostname .. ".options"
	options.nixos = { expr = host_options }
	if nixd_opts.home_manager then
		options["home-manager"] = {
			expr = host_options .. ".home-manager.users.type.getSubOptions []",
		}
	end
end

return {
	cmd = { "nixd" },
	filetypes = { "nix" },
	root_markers = { "flake.nix", ".git" },
	settings = {
		nixd = {
			nixpkgs = {
				expr = nixd_opts.flake .. ".inputs.nixpkgs.legacyPackages." .. nixd_opts.system,
			},
			formatting = {
				command = { "nixfmt" },
			},
			options = options,
		},
	},
}
