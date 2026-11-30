require "spec"
require "garnet-engine"
require "garnet-engine/default_plugins"
require "../game"

describe "Hello example" do
  it "moves the sprite with scripted input through the engine input path" do
    world = Garnet::World.new
    world.add_resource(Garnet::Scene::Screen.new(960, 540, 2))
    world.add_plugins(Garnet::DefaultPlugins.headless(project_dir: File.expand_path("..", __DIR__)))
    rendering = world.add_plugin(Garnet::App::Rendering.new)
    capture = world.add_plugin(Garnet::App::Capture.new(frames: 40,
      tape: Garnet::Input::Tape.build(&.press(:right).wait(30).release(:right).press(:s).wait(5).release(:s))))
    world.add_plugin(Hello.new)
    finished = false
    capture.on_finish { finished = true }
    world.driver = Garnet::HeadlessDriver.new(frames: 100)
    world.run
    finished.should be_true
    capture.count.should eq(40)
    transform : Garnet::Scene::Components::Transform? = nil
    world.query(Garnet::Scene::Components::Transform, Hello::Player) do |_, t, _|
      transform = t
    end
    t = transform.not_nil!
    t.x.should be_close(480 + 240 * 30 / 60, 0.01)
    t.y.should be_close(270 + 240 * 5 / 60, 0.01)
    frame = rendering.last_frame.not_nil!
    {frame.width, frame.height}.should eq({1920, 1080})
    frame.drawing.size.should be > 1
  end
end
