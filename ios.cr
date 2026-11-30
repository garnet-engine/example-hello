require "garnet-engine/ios"
require "./game"

world = Garnet::World.new
world.add_plugins(Garnet::DefaultPlugins.new(project_dir: __DIR__))
world.add_plugin(Hello.new)
world.run
