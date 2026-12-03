require "garnet-engine/android"
require "./game"

# The Android entry: the host extracts the APK's game files and exports
# their directory as GARNET_PROJECT, which DefaultPlugins resolves.
world = Garnet::World.new
world.add_plugins(Garnet::DefaultPlugins.new)
world.add_plugin(Hello.new)
world.run
