require "garnet-engine/desktop"
require "./game"
require "./load"

world = Garnet::World.new
# GARNET_PIPELINED=1 submits frames on a render thread (Metal and Vulkan,
# built with -Dpreview_mt -Dexecution_context); GARNET_GC_POLICY=1 collects
# at the frame boundary. Both are off by default. GARNET_HELLO_LOAD=N adds N
# animated sprites and reports frame times at exit, for benchmarks.
world.add_plugins(
  Garnet::DefaultPlugins.new(
    project_dir: __DIR__,
    title: "Hello, Garnet",
    width: 960,
    height: 540,
    pipelined: ENV["GARNET_PIPELINED"]? == "1",
    gc_policy: ENV["GARNET_GC_POLICY"]? == "1" ? Garnet::GCPolicy.new : nil,
  )
)
world.add_plugin(Hello.new)
if load = ENV["GARNET_HELLO_LOAD"]?.try(&.to_i?)
  world.add_plugin(HelloLoad.new(load))
end
world.run
